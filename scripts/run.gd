extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Route = preload("res://scripts/route.gd")
const Tile = Rules.Tile
const Item = Rules.Item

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
var embers := 0
var charge := 0
var jumps := 0
var boost := 0.0
var eruption := false
var shield := false
var magnet := 0.0
var flame := 0.0
var slide := 0.0
var squash := 0.0
var dead := false
var cause := ""

func _init(seed_value: int, viewport_height: float):
	height = viewport_height
	camera = -height * 0.19
	route = Route.new(seed_value)
	route.populate(camera, camera + height)

func ignite() -> bool:
	if dead or charge < Rules.CHARGE or boost > 0:
		return false
	charge = 0
	eruption = true
	boost = 2.35
	effect.emit("eruption", pos, 0)
	return true

func take(item: int):
	match item:
		Item.EMBER:
			embers += 1
			# A flight can cross more than eight pickups. Count them for the
			# profile, but only refill the meter outside the active eruption.
			if not eruption and charge < Rules.CHARGE:
				charge += 1
				if charge == Rules.CHARGE:
					effect.emit("ready", pos, 0)
		Item.FLAME:
			flame = 6.0
		Item.ROCKET:
			boost = maxf(boost, 1.65)
		Item.SHIELD:
			shield = true
		Item.MAGNET:
			magnet = 8.0
	effect.emit("pickup", pos, item)

func _pickups(dt: float):
	var center := pos + Vector2(0, 34.0)
	for p in route.platforms:
		if p.item == Item.EMPTY:
			continue
		var d := Vector2(Rules.dx(p.item_pos.x, center.x), center.y - p.item_pos.y)
		var length := d.length()
		if boost > 0.0 and p.item == Item.ROCKET:
			continue
		if length < 47.0 or (boost > 0 and length < 74.0):
			var item := p.item
			p.item = Item.EMPTY
			take(item)
		elif magnet > 0 and length < 258.0:
			p.item_pos += d.normalized() * minf(length, 1160.0 * dt)
			p.item_pos.x = wrapf(p.item_pos.x, 0.0, Rules.WIDTH)

func _die(reason: String):
	dead = true
	cause = reason
	effect.emit("lost", pos, 0)

func _land(p: Route.Platform):
	pos.y = p.y
	p.bounce = 1.0
	if p.kind == Tile.MAGMA:
		if not shield:
			_die("Du magma sous les pieds !")
			return
		shield = false
		effect.emit("block", pos, 0)
	jumps += 1
	squash = 0.095
	slide = 0.38 if p.kind == Tile.ICE else 0.0
	velocity.y = Rules.TAKEOFF * (1.31 if flame > 0.0 else 1.0)
	if p.kind in [Tile.CRACKED, Tile.CLOUD]:
		p.broken = true
	elif p.kind == Tile.VOLCANO:
		velocity.y = 1550.0
	effect.emit("land", pos, p.kind)

func _step(dt: float, steer: float):
	time += dt
	magnet = maxf(0, magnet - dt)
	flame = maxf(0, flame - dt)
	slide = maxf(0, slide - dt)
	squash = maxf(0, squash - dt)
	var accel := Rules.ACCEL if slide <= 0.0 else (640.0 if absf(steer) < 0.1 else 1850.0)
	velocity.x = move_toward(velocity.x, Rules.SPEED * clampf(steer, -1.0, 1.0), dt * accel)
	if absf(velocity.x) > 30.0:
		facing = 1 if velocity.x > 0 else -1
	var old_y := pos.y
	pos.x = wrapf(pos.x + velocity.x * dt, 0, Rules.WIDTH)
	for p in route.platforms:
		p.advance(dt, time)
	if boost > 0:
		velocity.y = 1480.0 if eruption else 1080.0
		pos.y += velocity.y * dt
		boost = maxf(0, boost - dt)
		if boost == 0:
			eruption = false
			velocity.y = Rules.TAKEOFF * 0.78
	else:
		pos.y += (velocity.y - Rules.GRAVITY * dt * 0.5) * dt
		velocity.y -= Rules.GRAVITY * dt
	_pickups(dt)
	if velocity.y < 0 and boost <= 0:
		for p in route.platforms:
			if p.broken or old_y < p.y or pos.y > p.y:
				continue
			if absf(Rules.dx(pos.x, p.x)) <= p.width * 0.5 + Rules.FOOT:
				_land(p)
				break
	peak = maxf(peak, pos.y)
	camera = maxf(camera, peak - height * 0.52)
	route.populate(camera, camera + height)
	score = int(peak / Rules.UNIT)
	var current := Rules.biome(score)
	if current != biome:
		biome = current
		effect.emit("biome", pos, biome)
	if not dead and pos.y < camera - 70.0:
		_die("Chute libre !")

# Fixed physics tick. Extra calls after death never modify the score or stats.
func step(steer: float):
	if not dead:
		_step(Rules.STEP, steer)
