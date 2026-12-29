extends "res://scripts/art.gd"

const Route = preload("res://scripts/route.gd")
var particles: Array[Dictionary] = []
var last_trail := 0.0

func reset():
	particles.clear()
	last_trail = 0

func burst(origin: Vector2, color: Color, count: int, smoke := false):
	var budget: int = [38,72,100][game.profile.data.quality]
	for i in count:
		if particles.size() >= budget:
			break
		particles.append({
			"pos": origin,
			"vel": Vector2(randf_range(-150.0,150.0),randf_range(42.0,224.0)),
			"life": randf_range(0.18,0.44), "color": color, "size": randf_range(4.0,10.0),
			"smoke": smoke, "round": i%2==0
		})

func advance(dt: float):
	var run: Run = game.run
	if (run.boost > 0 or run.flame > 0) and run.time > last_trail:
		last_trail = run.time + 0.035
		burst(run.pos, Color("ffb420"), 3)
		if run.boost > 0:
			burst(run.pos-Vector2(29*run.facing,5),Color("fff0d6"),2,true)
	for i in range(particles.size() - 1, -1, -1):
		var part := particles[i]
		part.life -= dt
		if part.life < 0:
			particles.remove_at(i)
			continue
		part.pos += part.vel * dt
		part.vel.y -= dt * 600

func _trails(t: float):
	# A shower crosses the upper sky, behind every interactive sprite.
	for i in 3:
		var u := fposmod(t*0.3 + i*0.35,1.0)
		if u > .3:
			continue
		var point := Vector2(561-i*96-u*1990,95+i*81+u*1000)
		var tail := point + Vector2(113,-57)
		var normal := Vector2(1.7,3)
		draw_polygon(PackedVector2Array([point-normal,tail,point+normal]),PackedColorArray([Color("9ceeffed"),Color("c5eeff00"),WHITE]))
		star(point,6)

func _prize(at: Vector2, item: int, phase: float):
	var pulse := sin(phase*1.41)
	var color := Color(Rules.PALETTE[item])
	if item == Item.EMBER:
		halo(at,79+7*pulse,79+7*pulse,Color("ffcd248e"))
		halo(at,52,52,Color("fff997d8"))
		draw_set_transform(at,0.092*sin(phase),Vector2(.97-.027*pulse,1.0+.066*pulse))
		stamp(FIRE,Vector2.ZERO,39)
		draw_set_transform(Vector2.ZERO)
		star(at+Vector2(15,-13+3*pulse),4.4+pulse)
		draw_circle(at+Vector2(-14+2*sin(phase),-15),2.1,Color("ffea51"),true,-1,true)
	else:
		var size := 1.0+.04*pulse
		halo(at,98,98,Color(color,.69))
		draw_circle(at,28*size,INK,true,-1,true)
		draw_circle(at,25*size,color,true,-1,true)
		draw_circle(at,21*size,Color("fffced"),true,-1,true)
		draw_arc(at,23*size,3.54,5.25,28,Color("ffffffbf"),2.6,true)
		draw_set_transform(at,.12*sin(phase),Vector2.ONE*size)
		stamp(ITEMS[item],Vector2.ZERO,38)
		draw_set_transform(Vector2.ZERO)
		var sparkle := at+Vector2(24,0).rotated(phase*0.38)
		star(sparkle,5.5+pulse)

func _shadow(run: Run, plane: float):
	var support: Route.Platform
	var gap := 305.0
	for p in run.route.platforms:
		if p.broken or p.y > run.pos.y or run.pos.y-p.y > gap:
			continue
		if absf(Rules.dx(p.x,run.pos.x)) > p.width*.5:
			continue
		support = p
		gap = run.pos.y-p.y
	if support:
		var f := 1.0-gap/305.0
		var offset := clampf(Rules.dx(support.x,run.pos.x),-support.width*.34,support.width*.34)
		halo(Vector2(support.x+offset,plane-support.y+2),34+51*f,10+10*f,Color(.11,.11,.21,.56*f))

func _draw():
	var run: Run = game.run
	if not run:
		return
	var plane: float = game.h + run.camera
	if run.biome == 5:
		_trails(run.time)
	_shadow(run,plane)
	for p in run.route.platforms:
		if p.fade <= 0.0 or p.item == Item.EMPTY:
			continue
		var phase := run.time*3.8+p.phase
		var center := Vector2(p.item_pos.x,plane-p.item_pos.y+4*sin(phase))
		if center.y>-50 and center.y<game.h+60:
			_prize(center,p.item,phase)
	for part in particles:
		var at := Vector2(part.pos.x,plane - part.pos.y)
		var color: Color = part.color
		color.a = minf(1, part.life * 5.0)
		var radius: float = part.size * color.a
		if part.smoke:
			draw_circle(at,17.0-part.life*23,Color(color,.36*color.a),true,-1,true)
		elif part.round:
			draw_circle(at,radius*.46,color,true,-1,true)
		else:
			star(at,radius,color)
	var foot := Vector2(run.pos.x, plane - run.pos.y)
	_player(run, foot)
	if foot.x < 59:
		_player(run,foot + Vector2(540,0))
	elif foot.x > 481:
		_player(run,foot - Vector2(540,0))
	var margin: float = game.position.x / game.scale.x
	if margin > 0:
		for x in [-margin,540.0]:
			draw_rect(Rect2(x,0,margin,game.h),Color("18244d87"))

func _exhaust(feet: Vector2, t: float):
	halo(feet+Vector2(0,44),192,243,Color("ff7f2ab2"))
	for i in [-1,0,1]:
		var root := feet+Vector2(i*17,-14)
		var length := (116-absf(i)*39)+17*sin(t*24+i*2.7)
		var d := Vector2(9*i+sin(t*16)*8,length)
		for j in 3:
			var size := 1.0-j*0.28
			var color: Color = [Color("ff491e"),Color("ffb10c"),Color("fff9a1")][j]
			var v := Vector2(17*size,0)
			var points := PackedVector2Array([root-v,root+v,root+v+d*.35*size,root+d*size,root-v+d*.42*size])
			draw_colored_polygon(points,color)

func _player(run: Run, feet: Vector2):
	var frame := 6
	if run.dead:
		frame = 8
	elif run.boost > 0:
		frame = 7
	elif run.squash > 0.03:
		frame = 1
	elif run.velocity.y > 690:
		frame = 2
	elif run.velocity.y > 155:
		frame = 3
	elif run.velocity.y > -145:
		frame = 4
	elif run.velocity.y > -510:
		frame = 5
	var center := feet - Vector2(0,38)
	var t := run.time
	if run.magnet > 0.0:
		for i in 3:
			var phase := fposmod(t*1.5+i/3.0,1.0)
			var r := 99-60*phase
			draw_arc(center,r,0,TAU,64,Color(1.0,.22,.46,.49*sin(phase*PI)),2.6,true)
	if run.eruption:
		_exhaust(feet,t)
	elif run.flame > 0:
		halo(center,154,149,Color("ff8d24cf"))
	if run.shield or run.boost > 0:
		var color := Color("58f4ff") if run.boost <= 0 else Color("ffb627")
		var r := 54+sin(t*5.2)*1.5
		draw_circle(center,r,Color(color,0.24),true,-1,true)
		draw_arc(center,r,0,TAU,72,Color("2175d388") if run.boost<=0 else Color("ffae3399"),6.0,true)
		draw_arc(center,r,0,TAU,72,color,3.4,true)
		draw_arc(center,r-5,PI*1.12,PI*1.36,20,WHITE,4.0,true)
		draw_arc(center,r-5,PI*.13,PI*.29,17,Color("ffffff90"),2.5,true)
		star(center+Vector2.from_angle(t*1.75)*r,5.2)
	var stretch := 1.0-0.058*run.squash/.095 if frame==1 else 1.0+minf(.042,absf(run.velocity.y)*.00005)
	hero(feet,frame,85,run.facing,run.velocity.x*.00028,WHITE,stretch)
