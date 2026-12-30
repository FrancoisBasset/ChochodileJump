extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Route = preload("res://scripts/route.gd")
const Tile = Rules.Tile

signal effect(name: String, where: Vector2, value: int)
var route: Route
var height: float
var camera: float
var pos := Vector2(Rules.WIDTH / 2.0, 0)
var velocity := Vector2(0, Rules.TAKEOFF)
var peak := 0.0
var time := 0.0
var score := 0
var biome := 0
var facing := 1
var jumps := 0
var slide := 0.0
var squash := 0.0
var dead := false
var last_landing: Route.Platform

func _init(seed_value: int, viewport_height: float):
	height = viewport_height
	camera = -height * 0.19
	route = Route.new(seed_value)
	route.populate(camera, camera + height)

func _land(p: Route.Platform):
	pos.y = p.y
	p.bounce = 1.0
	jumps += 1
	last_landing = p
	squash = 0.095
	slide = 0.38 if p.kind==Tile.ICE else 0.0
	velocity.y = Rules.TAKEOFF
	if p.kind == Tile.CRACKED:
		# A broken step cannot be climbed a second time. Retire the now
		# disconnected lower steps visibly, so a miss never traps the player.
		for lower in route.platforms:
			if lower.y > p.y:
				break
			lower.broken = true
	# A missed cloud can form again if a lower ledge catches the fall.
	for upper in route.platforms:
		if upper.kind == Tile.CLOUD and upper.y > p.y:
			upper.remaining = -1.0
			upper.broken = false
			upper.fade = 1.0
	effect.emit("land",pos,p.kind)

# Fixed physics tick. The jump and steering stay constant at every altitude.
func step(steer: float):
	if dead:
		return
	var dt := Rules.STEP
	time += dt
	slide = maxf(0,slide-dt)
	squash = maxf(0,squash-dt)
	var accel := Rules.ACCEL if slide<=0.0 else (640.0 if absf(steer)<0.1 else 1850.0)
	velocity.x = move_toward(velocity.x,Rules.SPEED*clampf(steer,-1.0,1.0),dt*accel)
	if absf(velocity.x)>30.0:
		facing = 1 if velocity.x>0 else -1
	var old_y := pos.y
	pos.x = wrapf(pos.x+velocity.x*dt,0,Rules.WIDTH)
	pos.y += (velocity.y - Rules.GRAVITY*dt*.5)*dt
	velocity.y -= Rules.GRAVITY*dt
	for p in route.platforms:
		p.advance(dt,time)
		if p.kind == Tile.CLOUD and not p.broken and old_y < p.y and pos.y >= p.y:
			p.remaining = Route.Platform.LIFETIME
	if velocity.y < 0:
		for i in range(route.platforms.size()-1,-1,-1):
			var p := route.platforms[i]
			if p.broken or p.y < camera or old_y < p.y or pos.y > p.y:
				continue
			if absf(Rules.dx(pos.x,p.x)) <= p.width*0.5+Rules.FOOT:
				_land(p)
				break
	peak = maxf(peak,pos.y)
	# Measure ascent above the free starting bounce. Round off the
	# subpixel error from sampling the apex at 60 Hz.
	score = maxi(0,floori((peak-Rules.APEX+0.05)/Rules.UNIT))
	biome = Rules.biome(score)
	var focus := Rules.difficulty(peak/Rules.UNIT)
	camera = maxf(camera,peak-height*lerpf(0.54,0.36,focus))
	route.populate(camera,camera+height)
	if pos.y < camera-70.0:
		dead = true
		effect.emit("lost",pos,0)
