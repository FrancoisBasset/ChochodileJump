extends Node2D

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Tile = Rules.Tile
const LABEL := preload("res://assets/fonts/lilitaone.ttf")
const TEXT := preload("res://assets/fonts/nunito.ttf")
const ACTOR := preload("res://assets/sprites/atlas.png")
const CUP := preload("res://assets/ui/cup.svg")
# Tight rects avoid surrounding marks. Feet stay on one baseline in every pose.
const FRAMES := [
	Rect2(102,57,249,305), Rect2(491,90,267,269), Rect2(930,40,246,302),
	Rect2(97,422,251,319), Rect2(501,424,262,308), Rect2(917,421,250,333),
	Rect2(88,842,263,320), Rect2(875,850,312,314)
]
# Hand-traced contours in the coordinate system of the original atlas.
# Two cubic curves meet at the rounded tip. The last two controls trace
# the *inside* of the lower lip in reverse so it hides the tooth's root.
# In the resting pose the far incisor is occluded by the closed snout.
const JAW := [
	[],
	[Vector2(689,294.5),Vector2(689,289),Vector2(690,282),Vector2(692,282),
	 Vector2(695,281),Vector2(700,286),Vector2(702,288),Vector2(699,292),Vector2(693,294)],
	[Vector2(1106,235.6),Vector2(1105,231),Vector2(1106,222),Vector2(1108,222),
	 Vector2(1111,221),Vector2(1117,226),Vector2(1120,229),Vector2(1117,232),Vector2(1111,235)],
	[Vector2(274,614.5),Vector2(273,611),Vector2(274,601),Vector2(277,601),
	 Vector2(280,600),Vector2(285,605),Vector2(288,607.5),Vector2(285,611),Vector2(280,614)],
	[Vector2(676,616.4),Vector2(675.5,612),Vector2(676.5,603.5),Vector2(679,603),
	 Vector2(681.5,602.4),Vector2(687,607.5),Vector2(690,610),Vector2(686,614),Vector2(681,616)],
	[Vector2(1099,623),Vector2(1099,618),Vector2(1098,611),Vector2(1101,610),
	 Vector2(1103,609),Vector2(1110,613),Vector2(1112,616),Vector2(1108,620),Vector2(1104,622)],
	[Vector2(275,1044.7),Vector2(274,1039),Vector2(275,1031),Vector2(278,1031),
	 Vector2(281,1030),Vector2(287,1035),Vector2(289,1037),Vector2(286,1041),Vector2(281,1043)],
	[Vector2(1051,1000),Vector2(1054,1002),Vector2(1060,1008),Vector2(1062,1006.5),
	 Vector2(1064,1005),Vector2(1064,999),Vector2(1063,995),Vector2(1059,996),Vector2(1055,998)]
]
const INK := Color("23294f")
const PAPER := Color("fff7dc")
const GOLD := Color("ffdd46")
const WHITE := Color("ffffff")
const BLUE := Color("3262a9")

var game
var incisors: Array[PackedVector2Array] = []
var body_font := FontVariation.new()
var panels := {}
var glow_texture := GradientTexture2D.new()

func _init():
	for contour in JAW:
		var shape := PackedVector2Array()
		for i in range(0,contour.size(),3):
			var start: Vector2 = contour[i]
			for j in 8:
				shape.append(start.bezier_interpolate(contour[i+1],contour[i+2],contour[(i+3)%9],j/8.0))
		incisors.append(shape)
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
	var scale_factor := size / 310.0
	draw_set_transform(feet,angle,Vector2(face/stretch,stretch)*scale_factor)
	draw_texture_rect_region(ACTOR,Rect2(offset,src.size),src,tint)
	if not incisors[frame].is_empty():
		var contour := Transform2D(0.0,offset-src.position)*incisors[frame]
		draw_colored_polygon(contour,Color("fff7e2")*tint)
		# The original jaw line remains visible below this shorter inner edge.
		draw_polyline(contour.slice(0,17),Color("55291d")*tint,2.4,true)
		draw_polyline(contour.slice(16)+PackedVector2Array([contour[0]]),Color("57261b")*tint,2.25,true)
	draw_set_transform(Vector2.ZERO)

func ledge(p: Vector2, w: float, kind: int):
	# Pocket versions of the five surfaces for the guide.
	var top: Color = [Color("65d63a"),Color("64dcfe"),Color("b8a398"),WHITE,Color("ec9646")][kind]
	var base: Color = [Color("a35338"),Color("2870b7"),Color("695a78"),Color("7d46c5"),Color("823e33")][kind]
	var corner := 12 if kind == Tile.CLOUD else 7
	box(Rect2(p.x-w*0.5,p.y-11,w,25),base,corner,2)
	box(Rect2(p.x-w*0.5+2,p.y-9,w-4,14),top,corner)
	box(Rect2(p.x-w*0.5+6,p.y-8,w-12,5),top.lightened(0.45),4)
	match kind:
		Tile.CLOUD:
			for i in [-1,0,1]:
				draw_circle(p+Vector2(i*19,-6),11 if i else 16,Color("b78cfb"),true,-1,true)
				draw_circle(p+Vector2(i*19,-4),11 if i else 16,WHITE,true,-1,true)
		Tile.ICE:
			for i in range(-2,3):
				var start := p + Vector2(12*i,6)
				draw_colored_polygon(PackedVector2Array([start+Vector2(-6,0),start+Vector2(0,14-abs(i)*2),start+Vector2(6,0)]),top)
		Tile.CRACKED:
			for i in [-1,1]:
				var a := p+Vector2(13*i,-9)
				draw_polyline(PackedVector2Array([a,a+Vector2(-5,7),a+Vector2(3,10),a+Vector2(-3,19)]),INK,3,true)
		Tile.WOOD:
			for side in [-1,1]:
				box(Rect2(p.x+side*24-3,p.y-10,6,23),base,2)
				var tip := p+Vector2(side*(w*0.5+10),0)
				draw_polyline(PackedVector2Array([tip+Vector2(-side*5,-5),tip,tip+Vector2(-side*5,5)]),INK,4,true)
