extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Route = preload("res://scripts/route.gd")
const Tile = Rules.Tile
const Item = Rules.Item

signal effect(name: String, where: Vector2, value: int)
var route: Route
var height: float
var top_inset := 0.0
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

var mission := 0
var progress := 0
var completed := false
var unlock := -1
var centers := 0
var combo := 0
var best_combo := 0
var detours := 0
var active_fork := 0
var last_leg := 0
var local_embers := 0
var shot_age := Rules.SHOT_TIME
var shot_face := 1
var target: Route.Platform
var shot_pos := Vector2.ZERO
var shot_from := Vector2.ZERO
var shot_angle := 0.0
var shots := 0
var land_here: Route.Platform
var cooldown := 0
var last_landing: Route.Platform

func _init(seed_value: int, viewport_height: float, goal := 0):
	height = viewport_height
	camera = -height * 0.19
	mission = goal
	route = Route.new(seed_value)
	route.populate(camera, camera + height)

func ignite() -> bool:
	if dead or charge < Rules.CHARGE or cooldown or target:
		return false
	charge = 0
	eruption = true
	boost = Rules.ERUPTION_TIME
	cooldown = 3
	effect.emit("eruption",pos,0)
	return true

# Aim only at a visible, unopened capsule above the player's mouth.
# The same query drives the button, highlight and actual shot.
func aim() -> Route.Platform:
	if boost>0 or dead or shot_age < Rules.SHOT_TIME:
		return null
	for p in route.platforms:
		if p.locked and not p.broken and p.item_pos.y > pos.y+62 and p.item_pos.y < camera+height-top_inset-152:
			return p
	return null

func shoot() -> bool:
	if charge<=0:
		return false
	var candidate := aim()
	if not candidate:
		return false
	target = candidate
	charge -= 1
	shots += 1
	shot_age = 0
	shot_face = 1 if target.item_pos.x >= pos.x else -1
	shot_from = pos+Vector2(23*shot_face,54)
	shot_pos = shot_from
	effect.emit("shoot",shot_pos,0)
	return true

func _shot(dt: float):
	shot_age = minf(Rules.SHOT_TIME,shot_age+dt)
	if not target:
		return
	if shot_age<Rules.SHOT_WINDUP:
		shot_from = pos+Vector2(24*shot_face,54)
		shot_pos = shot_from
		return
	var t := minf(1.0,(shot_age-Rules.SHOT_WINDUP)/.20)
	var end := target.item_pos
	shot_angle = (end-shot_from).angle()
	shot_pos = shot_from.lerp(end,t)+Vector2(0,84*t*(1-t))
	if t>=1.0:
		target.locked = false
		effect.emit("hit",end,target.item)
		target = null

func _challenge():
	if completed:
		return
	progress = [centers,detours,local_embers][mission]
	if progress>=Rules.COUNTS[mission]:
		progress = Rules.COUNTS[mission]
		completed = true
		effect.emit("complete",pos,mission)

func take(item: int, amount := 1):
	match item:
		Item.EMBER:
			embers += amount
			local_embers += amount
			if boost<=0 and charge<Rules.CHARGE:
				charge = mini(Rules.CHARGE,charge+amount)
				if charge == Rules.CHARGE:
					effect.emit("ready",pos,0)
			_challenge()
		Item.FLAME:
			flame = 5.0
		Item.ROCKET:
			if cooldown or target:
				return
			boost = Rules.ROCKET_TIME
			cooldown = 3
		Item.SHIELD:
			shield = true
		Item.MAGNET:
			magnet = 7.0
	effect.emit("pickup",pos,item)

func _pickups(dt: float):
	var center := pos + Vector2(0,34)
	for p in route.platforms:
		if p.item == Item.EMPTY or p.locked or p.broken:
			continue
		if p.item==Item.ROCKET and (cooldown or target):
			continue
		var d := Vector2(Rules.dx(p.item_pos.x,center.x),center.y-p.item_pos.y)
		var length := d.length()
		if length<47.0:
			var item := p.item
			p.item = Item.EMPTY
			take(item,p.amount)
		elif magnet>0 and length<238.0 and p.item==Item.EMBER:
			p.attracted = true
			p.item_pos += d.normalized()*minf(length,1160.0*dt)
			p.item_pos.x = wrapf(p.item_pos.x,0.0,Rules.WIDTH)

func _die(reason: String):
	dead = true
	cause = reason
	effect.emit("lost",pos,0)

func _precision(p: Route.Platform):
	if not p.visited and p.kind!=Tile.MAGMA and absf(Rules.dx(pos.x,p.x))<=p.width*.21:
		centers += 1
		combo += 1
		best_combo = maxi(best_combo,combo)
		if combo%3==0:
			take(Item.EMBER)
		effect.emit("center",pos,combo)
	else:
		combo = 0
	if not p.visited and p.leg==1:
		active_fork = p.fork
		last_leg = 1
	elif not p.visited and p.fork==active_fork and p.leg==last_leg+1:
		last_leg = p.leg
	else:
		if not p.visited and p.join==active_fork and active_fork>0 and last_leg==p.required_legs:
			detours += 1
			effect.emit("detour",pos,detours)
		active_fork = 0
		last_leg = 0
	p.visited = true
	_challenge()

func _land(p: Route.Platform):
	pos.y = p.y
	p.bounce = 1.0
	if p.kind==Tile.MAGMA:
		if not shield:
			_die("Du magma sous les pieds !")
			return
		shield = false
		effect.emit("block",pos,0)
	jumps += 1
	last_landing = p
	land_here = null
	cooldown = maxi(0,cooldown-1)
	squash = 0.095
	slide = 0.38 if p.kind==Tile.ICE else 0.0
	velocity.y = Rules.TAKEOFF*(1.17 if flame>0.0 else 1.0)
	if p.kind in [Tile.CRACKED,Tile.CLOUD]:
		p.broken = true
	elif p.kind==Tile.VOLCANO:
		velocity.y = p.launch
	_precision(p)
	effect.emit("land",pos,p.kind)

# Highlight a real platform during the unguided arc. Leave time to reverse
# horizontal motion even if the player starts on the opposite side.
func _coast():
	var best := INF
	var rise := 180.0
	for p in route.platforms:
		var gap := p.y-pos.y
		if gap<46 or gap>367 or p.kind in [Tile.MAGMA,Tile.VOLCANO] or p.broken:
			continue
		# Aim between tiers. The other bank of a fork stays solid, but the
		# next tier cannot intercept the descent towards the highlighted pad.
		var overhead := 105.0
		for upper in route.platforms:
			if upper.y>p.y+40:
				overhead = minf(overhead,upper.y-p.y-6)
				break
		var duration := sqrt(2*(gap+overhead)/Rules.GRAVITY)+sqrt(2*overhead/Rules.GRAVITY)
		var d := Rules.dx(pos.x,p.x)
		var turn := (Rules.SPEED-velocity.x*signf(d))/Rules.ACCEL
		var room := Rules.SPEED*(duration-turn-.09)-absf(d)
		var cost := gap*.6+absf(d)+maxf(0,40-room)*4
		if p.kind==Tile.WOOD:
			cost += 53
		if cost<best:
			best = cost
			land_here = p
			rise = gap+overhead
	velocity.y = sqrt(2.0*Rules.GRAVITY*rise)

func _step(dt: float, steer: float):
	time += dt
	magnet = maxf(0,magnet-dt)
	flame = maxf(0,flame-dt)
	slide = maxf(0,slide-dt)
	squash = maxf(0,squash-dt)
	var accel := Rules.ACCEL if slide<=0.0 else (640.0 if absf(steer)<0.1 else 1850.0)
	velocity.x = move_toward(velocity.x,Rules.SPEED*clampf(steer,-1.0,1.0),dt*accel)
	if absf(velocity.x)>30.0:
		facing = 1 if velocity.x>0 else -1
	var old_y := pos.y
	pos.x = wrapf(pos.x+velocity.x*dt,0,Rules.WIDTH)
	for p in route.platforms:
		p.advance(dt,time)
	if boost>0:
		velocity.y = Rules.ERUPTION_SPEED if eruption else Rules.ROCKET_SPEED
		pos.y += velocity.y*minf(dt,boost)
		boost = maxf(0,boost-dt)
		if boost<.00001:
			boost = 0
			eruption = false
			_coast()
	else:
		pos.y += (velocity.y - Rules.GRAVITY*dt*.5)*dt
		velocity.y -= Rules.GRAVITY*dt
	if shot_age<Rules.SHOT_TIME:
		_shot(dt)
	_pickups(dt)
	if velocity.y<0 and boost<=0:
		for i in range(route.platforms.size()-1,-1,-1):
			var p := route.platforms[i]
			if p.broken or old_y<p.y or pos.y>p.y:
				continue
			if absf(Rules.dx(pos.x,p.x))<=p.width*.5+Rules.FOOT:
				_land(p)
				break
	peak = maxf(peak,pos.y)
	# Show more of the next sequence as the player climbs, leaving fewer
	# old platforms below them to catch a miss. No gravity or input changes.
	var focus := clampf((peak/Rules.UNIT-150.0)/15000.0,0.0,1.0)
	camera = maxf(camera,peak-height*lerpf(.52,.338,sqrt(focus)))
	route.populate(camera,camera+height)
	score = int(peak/Rules.UNIT)
	var current := Rules.biome(score)
	if current!=biome:
		biome = current
		local_embers = 0
		_challenge()
		effect.emit("biome",pos,biome)
	if not dead and pos.y<camera-70.0:
		_die("Chute libre !")

# Fixed physics tick. Extra calls after death never modify the score or stats.
func step(steer: float):
	if not dead:
		_step(Rules.STEP,steer)
