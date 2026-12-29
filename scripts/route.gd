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
	var amplitude: float
	var rate: float
	var kind: int
	var item: int
	var item_pos: Vector2
	var amount: int
	var locked: bool
	var attracted: bool
	var on_route: bool
	var fork: int
	var leg: int
	var join: int
	var required_legs: int
	var launch: float
	var visited: bool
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
		amount = 1
		locked = false
		attracted = false
		on_route = main
		fork = 0
		leg = 0
		join = 0
		required_legs = 0
		launch = 1050.0
		visited = false
		fade = 1.0
		bounce = 0.0
		broken = false
		amplitude = 14.0
		rate = 1.3

	func advance(dt: float, t: float):
		if kind == Tile.WOOD:
			x = origin + sin(t * rate + phase) * amplitude
			if not attracted:
				item_pos.x = x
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
var next_fork := 6
var forks := 0
var credit := 0.0
var streak := 0
var previous_kind := Tile.GRASS
var zone := 0
var fraction := 0.0
var difficulty := 0.0
var motif := 0
var heading := 1
var next_gift := 16

func _init(seed_value: int):
	rng.seed = seed_value
	credit = rng.randf()
	add_platform(last_x,0.0,188.0,Tile.GRASS,Item.EMPTY,true).visited = true

func add_platform(x: float, y: float, w: float, kind: int, item: int, main: bool) -> Platform:
	var p: Platform
	if pool.is_empty():
		p = Platform.new()
		created += 1
	else:
		p = pool.pop_back()
	p.reset(x,y,w,kind,item,main)
	p.phase = rng.randf_range(0.0,TAU)
	if kind == Tile.WOOD:
		p.amplitude = minf(13.0 + difficulty*15.0, minf(x,Rules.WIDTH-x) - w*.5 - 2.0)
		p.amplitude = maxf(5.0,p.amplitude)
		p.rate = 1.24 + 1.08*difficulty
		p.advance(0.0,0.0)
	platforms.append(p)
	return p

func _start_row():
	row += 1
	var gap := rng.randf_range(118.0+12.0*difficulty,132.0+30.0*difficulty)
	if row <= 5:
		gap = 128.0
	elif zone == 6 and motif % 3 == 1:
		gap = (132.0 if row % 2 else 158.0) + rng.randf_range(-4,4)
	last_y += roundf(gap)
	var altitude := floori(last_y / Rules.UNIT)
	zone = Rules.band(altitude)
	fraction = Rules.progress(altitude,zone)
	difficulty = (zone+fraction)/7.0
	# Vary the dominant obstacle, run length and cadence each kilometre in space.
	motif = maxi(0,floori((altitude-10000)/1000.0))
	credit += Rules.TECHNICAL[zone] + (0.05*fraction if zone == 6 else 0.0)

func _terrain(recovery: bool) -> int:
	# Keep fractional credit over a forced rest. The proportions include the
	# stable reunions, but independent bonus lanes never consume this budget.
	var limit := 2 if zone < 5 else (3 if zone < 6 or motif < 2 else 4)
	var start := 1.0 if zone < 4 else (1.32 if zone==4 else 1.46)
	if zone==6:
		start += .22 * (motif%3)
	if recovery or streak >= limit or credit < (0.78 if streak else start):
		streak = 0
		return Tile.GRASS
	streak += 1
	credit -= 1.0
	var choices := [Tile.WOOD]
	if zone >= 2:
		choices.append(Tile.CRACKED)
	if zone >= 3:
		choices.append(Tile.ICE)
	if zone >= 5:
		choices.append(Tile.CLOUD)
	if zone == 6:
		choices.append(choices[motif%4])
		choices.append(Tile.WOOD)
	var kind: int = choices[rng.randi_range(0,choices.size()-1)]
	if kind == previous_kind and choices.size()>1:
		kind = choices[(choices.find(kind)+1)%choices.size()]
	if zone >= 2 and last_y < (Rules.BANDS[zone]+100)*Rules.UNIT:
		kind = [0,0,Tile.CRACKED,Tile.ICE,Tile.WOOD,Tile.CLOUD,Tile.WOOD][zone]
	previous_kind = kind
	return kind

func _main(x: float, gift: int, rest := false) -> Platform:
	var upper: float = Rules.WIDTHS[zone]
	var lower: float = [134,122,110,100,92,84,78][zone]
	var width := clampf(lerpf(upper,lower,fraction)+rng.randf_range(-4,4),lower,upper)
	var kind := _terrain(rest)
	if rest or last_y < (Rules.BANDS[zone]+90)*Rules.UNIT:
		width = upper
	var edge := width*.5 + (14+15*difficulty if kind == Tile.WOOD else 3.0)
	last_x = clampf(x,edge,Rules.WIDTH-edge)
	return add_platform(last_x,last_y,width,kind,gift,true)

func _single():
	_start_row()
	var x := last_x
	var gift := Item.EMPTY
	if row <= 5:
		x = [270.0,389.0,258.0,130.0,219.0,314.0][row]
		if row % 2:
			gift = Item.EMBER
	else:
		if row+1 == next_fork:
			# Leave room for both landings on either side of the fork.
			x = clampf(last_x + (1 if last_x < 270 else -1)*rng.randf_range(94,147),193,347)
		else:
			if rng.randf()<.54 or (zone==6 and motif%3==2):
				heading *= -1
			var stride := rng.randf_range(87+28*difficulty,125+32*difficulty)
			x += heading*stride
			if x<60 or x>480:
				var other := wrapf(x,0,Rules.WIDTH)
				if other>65 and other<475 and rng.randf()<.68:
					x = other
				else:
					heading *= -1
					x = last_x + heading*stride
		if row >= next_gift:
			next_gift = row+rng.randi_range(14,20)
			gift = Item.SHIELD if rng.randf() < .5 else Item.MAGNET
		elif rng.randf()<.42:
			gift = Item.EMBER
	_main(x,gift)
	if zone >= 4 and rng.randf() < .24+.36*difficulty:
		# Lava is always separated from the valid landing on the same row.
		var side := clampf(wrapf(last_x+270.0,0,540),54,486)
		add_platform(side,last_y,86,Tile.MAGMA,Item.EMPTY,false)

func _fork():
	forks += 1
	var shortcut := forks==1 or (forks%3==0 and rng.randf()<.83)
	var length := 3 if shortcut or rng.randf()<.33+.31*difficulty else 2
	var paired := length-1 if shortcut else length
	var sign_x := 1 if forks==1 or rng.randf()<.5 else -1
	var pivot := last_x
	var second := -1 if pivot>=270 else 1
	var launch_pad: Platform
	var capsule := forks%2==0 or (forks>2 and rng.randf()<.29)
	for i in paired:
		_start_row()
		if i>0:
			if i==2 and (pivot<242 or pivot>298 or rng.randf()<.48):
				second = -1 if pivot>270 else 1
			pivot = clampf(pivot+second*rng.randf_range(69,97+19*difficulty),181,359)
		var left := rng.randf_range(97,116+10*difficulty)
		var right := rng.randf_range(101,121)
		var wide := _main(pivot-sign_x*left,Item.EMPTY,forks==1 or (i==0 and zone<2))
		wide.fork = forks
		var kind := Tile.WOOD
		if shortcut and i==paired-1:
			kind = Tile.VOLCANO
		elif i>0:
			kind = Tile.CRACKED if zone>=2 else Tile.GRASS
			if zone>=3 and rng.randf()<.5:
				kind = Tile.ICE
			if zone>=5 and rng.randf()<.5:
				kind = Tile.CLOUD
		elif zone>=2 and rng.randf()<.38:
			kind = Tile.CRACKED
		var reward := Item.EMBER
		if i==0 and capsule:
			reward = Item.MAGNET if forks==2 else rng.randi_range(Item.FLAME,Item.MAGNET)
		var width := maxf(66.0,wide.width-rng.randf_range(18,30))
		var edge := width*.5+ (15+15*difficulty if kind==Tile.WOOD else 4.0)
		var x := clampf(pivot+sign_x*right,edge,Rules.WIDTH-edge)
		var p := add_platform(x,last_y+rng.randi_range(17,29),width,kind,reward,false)
		p.fork = forks
		p.leg = i+1
		p.locked = reward != Item.EMBER
		p.amount = 2 if reward==Item.EMBER and (i==0 or i==paired-1 and capsule) else 1
		if kind==Tile.VOLCANO:
			launch_pad = p
	if shortcut:
		_start_row()
		_main(last_x+sign_x*52,Item.EMPTY,forks==1).fork = forks
		pivot += sign_x*18
	_start_row()
	var reunion := _main(pivot,Item.EMBER if rng.randf()<.24 else Item.EMPTY,true)
	reunion.join = forks
	reunion.required_legs = paired
	if launch_pad:
		# Clear one extra row, then descend on the stable island. Varying
		# gaps can't accidentally fling the player through the next decision.
		launch_pad.launch = sqrt(2.0*Rules.GRAVITY*(reunion.y-launch_pad.y+56))
	next_fork = row + rng.randi_range(2,7-length)

func populate(bottom: float, top: float):
	while not platforms.is_empty() and platforms[0].y < bottom-140.0:
		pool.append(platforms.pop_front())
	while last_y < top+195.0:
		if row+1==next_fork:
			_fork()
		else:
			_single()
