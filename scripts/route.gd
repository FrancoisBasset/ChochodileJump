extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Tile = Rules.Tile
const INTRO := [85, 210, 385, 660]
const TYPES := [Tile.WOOD, Tile.CRACKED, Tile.ICE, Tile.CLOUD]

class Platform:
	# Vapour starts thinning when the player passes it on the way up.
	# Even the lowest eligible cloud survives the complete downward crossing.
	const LIFETIME := 0.76
	var x: float
	var y: float
	var origin: float
	var width: float
	var phase: float
	var amplitude: float
	var rate: float
	var kind: int
	var fade: float
	var bounce: float
	var broken: bool
	var remaining: float

	func reset(px: float, py: float, w: float, type: int):
		x = px
		origin = px
		y = py
		width = w
		kind = type
		fade = 1.0
		bounce = 0.0
		broken = false
		remaining = -1.0
		phase = 0.0
		amplitude = 0.0
		rate = 0.0

	func advance(dt: float, t: float):
		if kind == Tile.WOOD:
			x = origin + sin(t * rate + phase) * amplitude
		if remaining > 0.0:
			remaining = maxf(0.0, remaining-dt)
			if remaining == 0.0:
				broken = true
		if broken:
			fade = maxf(0.0, fade-dt*6.0)
		bounce = maxf(0.0, bounce-dt*5.0)

var platforms: Array[Platform] = []
var pool: Array[Platform] = []
var rng := RandomNumberGenerator.new()
var last_y := 0.0
var row := 0
var created := 0
var unlocked := 0
var heading := 1
var rhythm_left := 0
var turn_chance := 0.0

func _init(seed_value: int):
	rng.seed = seed_value
	add_platform(Rules.WIDTH*0.5, 0.0, 188.0, Tile.GRASS)

func add_platform(x: float, y: float, w: float, kind: int) -> Platform:
	var p: Platform
	if pool.is_empty():
		p = Platform.new()
		created += 1
	else:
		p = pool.pop_back()
	p.reset(x,y,w,kind)
	platforms.append(p)
	return p

func _terrain(m: float, d: float, previous: int) -> int:
	if unlocked < INTRO.size() and m >= INTRO[unlocked]:
		unlocked += 1
		return TYPES[unlocked-1]
	if unlocked == 0 or rng.randf() >= 0.93*d:
		return Tile.GRASS
	# No two rafts in succession. Combining different surfaces makes
	# the input required after landing as important as the approach.
	var pick := rng.randi_range(0,unlocked-1)
	if TYPES[pick] == previous:
		if unlocked == 1:
			return Tile.GRASS
		pick = (pick + rng.randi_range(1,unlocked-1)) % unlocked
	return TYPES[pick]

func _position(from: float, stride: float, edge: float, limit: float) -> float:
	# Vary the rhythm between staircases, reversals and irregular sequences.
	if rhythm_left == 0:
		turn_chance = rng.randf_range(0.14,0.90)
		rhythm_left = rng.randi_range(3,7)
	rhythm_left -= 1
	if rng.randf() < turn_chance:
		heading *= -1
	for attempt in 2:
		var x := clampf(wrapf(from+heading*stride,0,Rules.WIDTH),edge,Rules.WIDTH-edge)
		var distance := absf(Rules.dx(from,x))
		if distance <= limit and distance >= stride*0.78:
			return x
		heading *= -1
	# Near the edge of a wide island, move inwards within the same bound.
	heading = 1 if from < Rules.WIDTH*0.5 else -1
	return clampf(from+heading*stride,edge,Rules.WIDTH-edge)

func _extra(previous: Platform, x: float, motion: float, incoming: float, m: float):
	# A second landing is occasionally possible on early turns. Test both
	# legs against the same physical bounds. No separate route is maintained.
	var n := platforms.size()
	if n < 3 or previous.kind != Tile.GRASS or rng.randf() > 0.9*pow(195.0/(195.0+m),1.6):
		return
	var before := platforms[n-2]
	if platforms[n-3].y == before.y:
		return
	var back := Rules.dx(before.origin, x)
	if absf(back) > 85.0:
		return
	var side := -signf(Rules.dx(before.origin, previous.origin))
	var w := previous.width * rng.randf_range(0.86,1.04)
	var extra := wrapf(before.origin+0.5*back+side*rng.randf_range(95.0,141.0),0,Rules.WIDTH)
	if minf(extra,Rules.WIDTH-extra) < 0.5*w+5.0:
		return
	if absf(Rules.dx(extra,previous.origin)) < (w+previous.width)*0.5+50.0:
		return
	if absf(Rules.dx(before.origin,extra))+before.amplitude > Rules.reach(previous.y-before.y,w,before.kind==Tile.ICE):
		return
	if absf(Rules.dx(extra,x))+motion > incoming:
		return
	add_platform(extra,previous.y,w,Tile.GRASS)

func _row():
	row += 1
	var prev := platforms[-1]
	var d := Rules.difficulty(last_y/Rules.UNIT)
	# Two gaps always exceed the jump apex. One gap never does.
	var gap := roundf(119.0+63.0*d+rng.randf_range(-11,11))
	last_y += gap
	var m := last_y/Rules.UNIT
	d = Rules.difficulty(m)
	var width := 150.0-103.0*pow(d,0.86)+rng.randf_range(-6,6)
	var kind := _terrain(m,d,prev.kind)
	var motion := 0.0
	if kind == Tile.WOOD:
		motion = (16.0+23.0*d)*rng.randf_range(0.72,1.0)
	var reach := Rules.reach(gap,width,prev.kind==Tile.ICE)
	if kind == Tile.ICE:
		# Reserve braking distance *before* a slippery landing.
		reach = minf(reach,Rules.SPEED*(Rules.airtime(gap)-0.29)+6.0)
	var limit := reach-prev.amplitude-motion
	# Leave some lateral reach in reserve as gaps approach the apex.
	# Spend it gradually in the long tail, even far beyond the last biome.
	var late := 18.0*pow(d,12)
	var stride := minf(limit-0.1,rng.randf_range(89.0+44.0*d,132.0+36.0*d)+late)
	var edge := width*0.5+motion+5.0
	var x := _position(prev.origin,stride,edge,limit)
	# The first input is always a comfortable move to the right.
	if row == 1:
		x = 387.0
	elif row == 2:
		x = rng.randf_range(246,279)
	elif row > 3:
		_extra(prev,x,motion,reach,m)
	var p := add_platform(x,last_y,width,kind)
	if kind == Tile.WOOD:
		p.amplitude = motion
		p.rate = (1.42+2.35*d)*rng.randf_range(0.84,1.08)
		p.phase = rng.randf_range(0.0,TAU)
		p.advance(0.0,0.0)

func populate(bottom: float, top: float):
	# Keep an extra row above the viewport so alternatives never pop in.
	while last_y < top+206.0:
		_row()
	while not platforms.is_empty() and platforms[0].y < bottom-140.0:
		pool.append(platforms.pop_front())
