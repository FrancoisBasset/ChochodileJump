extends Node2D

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Tile = Rules.Tile
const Item = Rules.Item
const LABEL := preload("res://assets/fonts/lilitaone.ttf")
const TEXT := preload("res://assets/fonts/nunito.ttf")
const ACTOR := preload("res://assets/sprites/atlas.png")
const CUP := preload("res://assets/ui/cup.svg")
const FIRE := preload("res://assets/ui/fire.svg")
const ITEMS := [null,FIRE,preload("res://assets/ui/flame.svg"),
	preload("res://assets/ui/rocket.svg"),preload("res://assets/ui/shield.svg"),
	preload("res://assets/ui/magnet.svg")]
# Tight rects avoid surrounding marks. Feet stay on one baseline in every pose.
const FRAMES := [
	Rect2(102,57,249,305), Rect2(491,90,267,269), Rect2(930,40,246,302),
	Rect2(97,422,251,319), Rect2(501,424,262,308), Rect2(917,421,250,333),
	Rect2(88,842,263,320), Rect2(451,827,305,348), Rect2(875,850,312,314)
]
# Visible lower jaw anchors on the supplied atlas. Coordinates are kept in
# atlas space, so the second fang follows a flip, rotation or squash exactly.
# Each triplet is base left, tip, base right. Pose 8 is upside down.
const FANG := [
	[Vector2(280,230),Vector2(293,218),Vector2(300,235)],
	[Vector2(677,295),Vector2(686,276),Vector2(698,293)],
	[Vector2(1091,237),Vector2(1100,218),Vector2(1112,234)],
	[Vector2(258,616),Vector2(267,597),Vector2(279,614)],
	[Vector2(656,617),Vector2(666,598),Vector2(677,616)],
	[Vector2(1086,626),Vector2(1095,606),Vector2(1107,622)],
	[Vector2(258,1047),Vector2(267,1027),Vector2(279,1044)],
	[Vector2(684,1026),Vector2(692,1008),Vector2(704,1022)],
	[Vector2(1048,1003),Vector2(1066,1017),Vector2(1068,994)]
]
const INK := Color("23294f")
const PAPER := Color("fff7dc")
const GOLD := Color("ffdd46")
const WHITE := Color("ffffff")
const BLUE := Color("3262a9")

var game
var body_font := FontVariation.new()
var panels := {}
var glow_texture := GradientTexture2D.new()

func _init():
	body_font.base_font = TEXT
	body_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 820}
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	glow_texture.fill = GradientTexture2D.FILL_RADIAL
	glow_texture.fill_from = Vector2(.5,.5)
	glow_texture.fill_to = Vector2(1,.5)
	glow_texture.width = 160
	glow_texture.height = 160
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0,0.44,1.0])
	gradient.colors = PackedColorArray([Color.WHITE,Color(1,1,1,.48),Color(1,1,1,0)])
	glow_texture.gradient = gradient

func words(s: String, x: float, y: float, size: int, color := WHITE, stroke := 0, border := INK, body := false, align := 0):
	var font: Font = body_font if body else LABEL
	var width := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var center := (font.get_ascent(size) - font.get_descent(size)) * 0.5
	var p := Vector2(roundf(x - width * (1.0 - align) * 0.5), roundf(y + center))
	if stroke > 0:
		draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, stroke, border)
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

func box(area: Rect2, color: Color, radius: int, edge := 0, edge_color := INK):
	var key := [color, radius, edge, edge_color]
	if not panels.has(key):
		var style := StyleBoxFlat.new()
		style.bg_color = color
		style.set_corner_radius_all(radius)
		style.set_border_width_all(edge)
		style.border_color = edge_color
		style.corner_detail = 18
		panels[key] = style
	draw_style_box(panels[key], area)

func gradient_box(rect: Rect2, top: Color, bottom: Color, corner: float):
	var vertices := PackedVector2Array()
	var colors := PackedColorArray()
	var radius := minf(corner,minf(rect.size.x,rect.size.y)*0.5)
	var ctr := rect.get_center()
	var half := rect.size*0.5-Vector2.ONE*radius
	for i in 4:
		var d := Vector2.from_angle(PI*0.5*(i+.5)).sign()
		for j in 11:
			var p := ctr + d*half + Vector2.from_angle(PI*0.5*(i+j*.1))*radius
			vertices.append(p)
			colors.append(top.lerp(bottom,(p.y-rect.position.y)/rect.size.y))
	draw_polygon(vertices,colors)

func stamp(t: Texture2D, center: Vector2, width: float, color := WHITE):
	var size := t.get_size() * width / t.get_width()
	draw_texture_rect(t, Rect2((center - size / 2.0).round(), size.round()), false, color)

func star(p: Vector2, r: float, color := WHITE):
	if r < 0.8:
		return
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.UP.rotated(i * PI / 4.0) * r * (1.0 if i % 2 == 0 else 0.34))
	draw_colored_polygon(points, color)

func halo(center: Vector2, width: float, height: float, color: Color):
	var sz := Vector2(width,height)
	draw_texture_rect(glow_texture,Rect2(center-sz*0.5,sz),false,color)

func hero(feet: Vector2, frame: int, size: float, face := 1, angle := 0.0, tint := WHITE, stretch := 1.0):
	var src: Rect2 = FRAMES[frame]
	var offset := Vector2(-src.size.x * 0.5, -src.size.y)
	if frame == 7:
		offset += Vector2(-20,32)
	var scale_factor := size / 310.0
	draw_set_transform(feet,angle,Vector2(face/stretch,stretch)*scale_factor)
	draw_texture_rect_region(ACTOR,Rect2(offset,src.size),src,tint)
	var points: Array = FANG[frame]
	var origin := offset - src.position
	var left: Vector2 = origin + points[0]
	var tip: Vector2 = origin + points[1]
	var right: Vector2 = origin + points[2]
	var shoulder := (left+right)*0.5
	var tooth := PackedVector2Array([left])
	for i in 9:
		var u := i/8.0
		tooth.append(left.lerp(tip,.64).lerp(tip,u).lerp(tip.lerp(right.lerp(tip,.64),u),u))
	tooth.append_array(PackedVector2Array([right,shoulder.lerp(tip,-.04),left]))
	draw_colored_polygon(tooth,Color("fff9e6")*tint)
	draw_polyline(tooth,Color("522618")*tint,2.8,true)
	draw_set_transform(Vector2.ZERO)

func ledge(p: Vector2, w: float, kind: int):
	# A compact diagram for the help card.
	var ice := kind == Tile.ICE
	var danger := kind == Tile.MAGMA
	var tint := Color("24baf2") if ice else (Color("fa4538") if danger else Color("fe9225"))
	var underside := Color("2367b3") if ice else Color("683450")
	var edge := Rect2(p - Vector2(w*.5,0), Vector2(w,23))
	box(edge,underside,11)
	box(Rect2(edge.position,Vector2(w,16)),tint,9)
	box(Rect2(edge.position+Vector2(5,2),Vector2(w-10,6)),tint.lightened(.56),5)
	if danger or ice:
		for i in 5:
			var start := p + Vector2(15*(i-2),-1 if danger else 18)
			draw_colored_polygon(PackedVector2Array([start+Vector2(-7,1),start+Vector2(0,-12 if danger else 11),start+Vector2(7,1)]),tint)
	else:
		draw_polyline(PackedVector2Array([p+Vector2(-11,14),p+Vector2(0,6),p+Vector2(11,14)]),WHITE,5,true)
