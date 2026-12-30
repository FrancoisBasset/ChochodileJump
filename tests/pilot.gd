extends RefCounted

# A test player. Aim only at a visible surface, with no access to the
# random generator, motion parameters or future positions.
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Route = preload("res://scripts/route.gd")
const Tilt = preload("res://scripts/tilt.gd")
const SETTINGS := {"neutral":0.0,"sensitivity":0.5,"tilt":true,"inverted":false}
var prefer_right := false
var tilt := false
var motion := Tilt.new()
var target: Route.Platform
var previous := -1
var bias := 0.0
var lag := 0
var latency := 9
var noise := RandomNumberGenerator.new()
var fallible := false

func _choose(r: Run):
	target = null
	for p in r.route.platforms:
		if p.y <= r.pos.y or p.broken:
			continue
		if p.y > r.camera+r.height or (target and p.y > target.y):
			break
		if not target or (p.x > target.x) == prefer_right:
			target = p
	lag = latency
	if fallible:
		bias = clampf(noise.randfn(0,27),-90,90)
		lag = noise.randi_range(7,14)

func steer(r: Run) -> float:
	if r.jumps != previous:
		_choose(r)
		previous = r.jumps
	var held := 0.0
	if lag > 0:
		lag -= 1
	elif target:
		var dx := Rules.dx(r.pos.x,target.x+bias)
		var vx := r.velocity.x
		var braking := vx*absf(vx)/(2.0*Rules.ACCEL)
		var err := dx-braking
		if tilt:
			held = clampf((err-0.04*vx)*0.046,-1,1)
		else:
			held = signf(err) if absf(err)>4.0 else 0.0
	if not tilt:
		return held
	# Pass raw samples through the production deadzone and filter.
	return motion.sample(Vector3(4.1*held,-8.6,0),SETTINGS,Rules.STEP)

# For independent trials at a specific altitude. Locate a real ledge,
# then launch with the same physics as an ordinary landing.
static func enter(r: Run, metres: int):
	if metres == 0:
		return
	var z := metres*Rules.UNIT
	var bottom := 0.0
	while bottom < z-r.height*0.52:
		bottom = minf(bottom+500,z-r.height*0.52)
		r.route.populate(bottom,bottom+r.height)
	var start: Route.Platform
	for p in r.route.platforms:
		if not start or absf(p.y-z) < absf(start.y-z):
			start = p
	r.pos = Vector2(start.x,start.y)
	r.peak = r.pos.y+Rules.APEX
	r.score = floori(r.pos.y/Rules.UNIT)
	r.biome = Rules.biome(r.score)
	r.camera = r.peak-r.height*lerpf(0.54,0.36,Rules.difficulty(r.peak/Rules.UNIT))
	r.route.populate(r.camera,r.camera+r.height)
	if start.kind == Rules.Tile.CLOUD:
		start.remaining = 0.30
	r._land(start)
