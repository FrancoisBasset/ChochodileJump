extends Node2D

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Tile = Rules.Tile
const Item = Rules.Item
const LABEL := preload("res://assets/fonts/lilitaone.ttf")
const TEXT := preload("res://assets/fonts/nunito.ttf")
const ACTOR := preload("res://assets/sprites/atlas.png")
const SKY := preload("res://assets/backgrounds/ciel.png")
const CUP := preload("res://assets/ui/cup.png")
const FIRE := preload("res://assets/ui/fire.png")
const ITEMS := [null, FIRE, FIRE, preload("res://assets/ui/rocket.png"),
	preload("res://assets/ui/shield.png"), preload("res://assets/ui/magnet.png")]
const TILES := [
	preload("res://assets/platforms/grass.png"), preload("res://assets/platforms/ice.png"),
	preload("res://assets/platforms/stone.png"), preload("res://assets/platforms/cloud.png"),
	preload("res://assets/platforms/wood.png"), preload("res://assets/platforms/volcano.png"),
	preload("res://assets/platforms/magma.png")
]
# Tight rects avoid surrounding marks. Feet stay on one baseline in every pose.
const FRAMES := [
	Rect2(102,57,249,305), Rect2(491,90,267,269), Rect2(930,40,246,302),
	Rect2(97,422,251,319), Rect2(501,424,262,308), Rect2(917,421,250,333),
	Rect2(88,842,263,320), Rect2(451,827,305,348), Rect2(875,850,312,314)
]
const INK := Color("29234a")
const PAPER := Color("fff7dc")
const GOLD := Color("ffdd46")
const WHITE := Color("ffffff")
const BLUE := Color("3262a9")

var game
var body_font := FontVariation.new()
var panels := {}

func _init():
	body_font.base_font = TEXT
	body_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 820}
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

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
		style.corner_detail = 10
		panels[key] = style
	draw_style_box(panels[key], area)

func stamp(t: Texture2D, center: Vector2, width: float, color := WHITE):
	var size := t.get_size() * width / t.get_width()
	draw_texture_rect(t, Rect2((center - size / 2.0).round(), size.round()), false, color)

func star(p: Vector2, r: float, color := WHITE):
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.UP.rotated(i * PI / 4.0) * r * (1.0 if i % 2 == 0 else 0.34))
	draw_colored_polygon(points, color)

func hero(feet: Vector2, frame: int, size: float, face := 1, angle := 0.0, tint := WHITE):
	var src: Rect2 = FRAMES[frame]
	var dims := src.size * (size / 310.0)
	var offset := Vector2(-dims.x * 0.5, -dims.y)
	if frame == 7:
		offset += Vector2(-20,32) * size / 310.0
	draw_set_transform(feet.round(), angle, Vector2(face, 1))
	draw_texture_rect_region(ACTOR, Rect2(offset, dims), src, tint)
	draw_set_transform(Vector2.ZERO)

func ledge(p: Vector2, w: float, kind: int, alpha := 1.0, squash := 0.0):
	var tex: Texture2D = TILES[kind]
	var size := tex.get_size() * w / tex.get_width()
	size.y *= 1.0 - 0.2 * squash
	var top := p.round() + Vector2(0, roundf(4 * squash))
	draw_texture_rect(tex, Rect2((top - Vector2(w / 2.0, 0)).round(), size.round()), false, Color(1,1,1,alpha))
	if kind == Tile.WOOD:
		for sign_x in [-1, 1]:
			var center := top + Vector2(sign_x * 13, size.y * 0.5)
			draw_colored_polygon(PackedVector2Array([center + Vector2(-sign_x * 5, -6), center + Vector2(sign_x * 4,0), center + Vector2(-sign_x * 5,6)]), PAPER)
	if kind == Tile.VOLCANO:
		var v := top + Vector2(0, 8)
		for y in [0, 9]:
			draw_polyline(PackedVector2Array([v+Vector2(-10,y+6),v+Vector2(0,y),v+Vector2(10,y+6)]), WHITE, 4)
