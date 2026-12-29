extends RefCounted

# Shared by the 1.1 / 1.2 comparison, the reachability test and movie.
# Only read visible geometry, collectables and the player's own motion.
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Route = preload("res://scripts/route.gd")
const Tilt = preload("res://scripts/tilt.gd")
const SETTINGS := {"neutral":0.0,"sensitivity":.5,"tilt":true,"inverted":false}
var prefer_narrow := false
var tilt := false
var motion := Tilt.new()
var target: Route.Platform
var previous := -1
var powered := false
var two_options := false
var choices := 0
var rewarding := 0
var bias := 0.0
var lag := 0
var latency := 0
var held := 0.0
var noise := RandomNumberGenerator.new()
var fallible := false

func _choose(r: Run):
	var apex := r.pos.y+maxf(r.velocity.y,0)**2/(2*Rules.GRAVITY)
	var long_jump := r.velocity.y>Rules.TAKEOFF+5 or powered
	var row: Array[Route.Platform] = []
	var y := 0.0
	for p in r.route.platforms:
		if p.y<r.camera or p.y>r.camera+r.height or p.broken or p.kind==Rules.Tile.MAGMA:
			continue
		if p.y>apex-5.0 or p.y<=r.pos.y+40:
			continue
		if row.is_empty() or (long_jump and p.y>y+40):
			row.clear()
			y = p.y
		if p.y<=y+40:
			row.append(p)
	if row.is_empty():
		for p in r.route.platforms:
			if p.y<r.camera or p.y>r.camera+r.height or p.broken or p.kind==Rules.Tile.MAGMA:
				continue
			if p.y<apex-5.0 and (row.is_empty() or p.y>row[0].y):
				row.assign([p])
	target = null
	var narrow: Route.Platform
	var wide: Route.Platform
	for p in row:
		if not wide or p.width>wide.width:
			wide = p
		if not narrow or p.width<narrow.width:
			narrow = p
	if wide:
		target = narrow if prefer_narrow else wide
	var dual := wide!=null and wide!=narrow and absf(Rules.dx(wide.x,narrow.x))>=135
	if dual and not two_options:
		choices += 1
		if narrow.item!=Rules.Item.EMPTY or narrow.kind==Rules.Tile.VOLCANO:
			rewarding += 1
	two_options = dual
	lag = latency
	if fallible:
		bias = clampf(noise.randfn(0,27),-90,90)
		lag = noise.randi_range(7,14)

func steer(r: Run) -> float:
	if r.boost>0:
		powered = true
		return 0
	if r.jumps!=previous or powered:
		_choose(r)
		previous = r.jumps
		powered = false
	if not target:
		return 0
	if lag>0:
		lag -= 1
		held = 0.0
	else:
		var dx := Rules.dx(r.pos.x,target.x+bias)
		var vx := r.velocity.x
		var braking := vx*absf(vx)/(2.0*Rules.ACCEL)
		var err := dx-braking
		if tilt:
			held = clampf((err-.04*vx)*.046,-1,1)
		else:
			held = signf(err) if absf(err)>4.0 else 0.0
		if fallible:
			lag = noise.randi_range(3,6)
			if not is_zero_approx(held):
				lag = 0
	if not tilt:
		return held
	# Send raw sensor samples through the production deadzone and filter.
	return motion.sample(Vector3(4.1*held,-8.6,0),SETTINGS,Rules.STEP)

# For the benchmark only. Scroll the seeded generator to a visible, stable
# launch pad instead of dropping a player at an arbitrary point in mid-air.
static func enter(r: Run, metres: int):
	if metres==0:
		return
	var z := metres*Rules.UNIT
	var bottom := 0.0
	while bottom<z-r.height*.52:
		bottom = minf(bottom+500,z-r.height*.52)
		r.route.populate(bottom,bottom+r.height)
	r.camera = bottom
	var start: Route.Platform
	for p in r.route.platforms:
		if p.y<bottom or p.y>bottom+r.height or p.kind!=Rules.Tile.GRASS:
			continue
		if not start or absf(p.y-z)<absf(start.y-z):
			start = p
	if not start:
		for p in r.route.platforms:
			if p.y>=bottom and p.y<=bottom+r.height and p.kind!=Rules.Tile.MAGMA:
				start = p
				break
	r.pos = Vector2(start.x,start.y)
	r.peak = r.pos.y
	r.score = floori(r.pos.y/Rules.UNIT)
	r.biome = Rules.biome(r.score)
	r.camera = r.peak-r.height*.52
	r.route.populate(r.camera,r.camera+r.height)
