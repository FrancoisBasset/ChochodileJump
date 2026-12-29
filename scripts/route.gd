extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Tile = Rules.Tile
const Item = Rules.Item

class Platform:
	var x: float
	var y: float
	var origin: float
	var width: float
	var phase: float
	var kind: int
	var item: int
	var item_pos: Vector2
	var on_route: bool
	var fade: float
	var bounce: float
	var broken: bool

	func reset(px: float, py: float, w: float, type: int, prize: int, main: bool):
		x = px
		origin = px
		y = py
		width = w
		kind = type
		item = prize
		item_pos = Vector2(x, y + 52.0)
		on_route = main
		fade = 1.0
		bounce = 0.0
		broken = false

	func advance(dt: float, t: float):
		if kind == Tile.WOOD:
			x = origin + sin(t * 1.8 + phase) * 34.0
		if broken:
			fade = maxf(0.0, fade - dt * (2.4 if kind == Tile.CLOUD else 8.0))
		bounce = maxf(0.0, bounce - dt * 5.0)

var platforms: Array[Platform] = []
var pool: Array[Platform] = []
var rng := RandomNumberGenerator.new()
var last_x := Rules.WIDTH * 0.5
var last_y := 0.0
var row := 0
var created := 0
var next_bonus := 7

func _init(seed_value: int):
	rng.seed = seed_value
	add_platform(last_x, 0.0, 188.0, Tile.GRASS, Item.EMPTY, true)

func add_platform(x: float, y: float, w: float, kind: int, item: int, main: bool) -> Platform:
	var p: Platform
	if pool.is_empty():
		p = Platform.new()
		created += 1
	else:
		p = pool.pop_back()
	p.reset(x, y, w, kind, item, main)
	p.phase = rng.randf_range(0.0, TAU)
	platforms.append(p)
	return p

func _prize() -> int:
	if row == next_bonus:
		next_bonus += rng.randi_range(7, 12)
		return rng.randi_range(Item.FLAME, Item.MAGNET)
	if row == 1 or row == 3 or row == 5 or (row > 5 and rng.randf() < 0.55):
		return Item.EMBER
	return Item.EMPTY

func _next_row():
	row += 1
	var difficulty := minf(1.0, last_y / (Rules.UNIT * 5000.0))
	# Keep one reliable landing per row. From rest, even the shortest flight
	# (gap 160) allows over 190 px of travel with time to brake.
	var distance := rng.randf_range(90.0, 138.0 + 34.0 * difficulty)
	var heading := 1.0 if rng.randf() > 0.5 else -1.0
	if last_x + heading * distance < 71.0 or last_x + heading * distance > Rules.WIDTH - 71.0:
		heading *= -1.0
	last_x = clampf(last_x + heading * distance, 71.0, Rules.WIDTH - 71.0)
	last_y += roundf(rng.randf_range(113.0 + 20.0 * difficulty, 133.0 + 27.0 * difficulty))
	if row <= 5:
		last_x = [270.0, 392.0, 267.0, 137.0, 231.0, 362.0][row]
		last_y = row * 123.0
	var width := rng.randf_range(124.0, 142.0) - 38.0 * difficulty
	var kind := Tile.GRASS
	if row > 8 and rng.randf() < 0.12 + 0.14 * difficulty:
		kind = Tile.ICE
	add_platform(last_x, last_y, width, kind, _prize(), true)

	# Optional shortcuts are deliberately at the same elevation. They can
	# never intercept a player above the guaranteed landing on the way down.
	if row == 2 or row == 4 or (row > 5 and rng.randf() < 0.63):
		var side := last_x - 254.0 if last_x > 270.0 else last_x + 254.0
		side = clampf(side, 94.0, Rules.WIDTH - 94.0)
		if absf(side - last_x) < 194.0:
			return
		var types := [Tile.WOOD, Tile.CLOUD, Tile.CRACKED, Tile.VOLCANO, Tile.WOOD]
		if row > 10:
			types.append(Tile.MAGMA)
		if row > 35:
			types.append(Tile.MAGMA)
		var extra: int = types[rng.randi_range(0, types.size() - 1)]
		if row == 2:
			extra = Tile.CLOUD
		elif row == 4:
			extra = Tile.WOOD
		add_platform(side, last_y, 109.0, extra, Item.EMPTY, false)

func populate(bottom: float, top: float):
	while not platforms.is_empty() and platforms[0].y < bottom - 140.0:
		pool.append(platforms.pop_front())
	while last_y < top + 195.0:
		_next_row()
