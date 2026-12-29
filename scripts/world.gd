extends "res://scripts/art.gd"

var particles: Array[Dictionary] = []
var last_trail := 0.0

func reset():
	particles.clear()
	last_trail = 0

func burst(origin: Vector2, color: Color, count: int):
	for i in count:
		if particles.size() >= 90:
			break
		particles.append({
			"pos": origin,
			"vel": Vector2(randf_range(-150.0,150.0),randf_range(42.0,224.0)),
			"life": randf_range(0.18,0.44), "color": color, "size": randf_range(4.0,10.0)
		})

func advance(dt: float):
	var run: Run = game.run
	if (run.boost > 0 or run.flame > 0) and run.time > last_trail:
		last_trail = run.time + 0.035
		burst(run.pos, Color("ffb420"), 3)
	for i in range(particles.size() - 1, -1, -1):
		var part := particles[i]
		part.life -= dt
		if part.life < 0:
			particles.remove_at(i)
			continue
		part.pos += part.vel * dt
		part.vel.y -= dt * 600

func _sky(index: int, opacity: float, drift: float, y: float):
	var source := Rect2((index % 3) * 391 + 2, floori(index / 3.0) * 670 + 2, 387, 666)
	var margin: float = game.position.x / game.scale.x
	var full := Rect2(-margin - 32 + drift, -46 + y, Rules.WIDTH + 64 + 2 * margin, game.h + 66)
	draw_texture_rect_region(SKY, full, source, Color(1,1,1,opacity))

func _background(run: Run):
	var altitude := run.score if run else 0
	var zone := Rules.biome(altitude)
	var cam := run.peak if run else 0.0
	var drift := (run.pos.x - 270) * -0.035 if run else 6.0 * sin(game.clock * 0.3)
	var offset := 19.0 * sin(cam / 2400.0)
	if zone > 0 and altitude - Rules.LEVELS[zone] < 85:
		var blend := smoothstep(0,85,altitude - Rules.LEVELS[zone])
		_sky(zone - 1, 1.0, drift, offset)
		_sky(zone, blend, drift, offset)
	else:
		_sky(zone, 1.0, drift, offset)
	var t: float = run.time if run else game.clock
	var height: float = game.h
	if run:
		draw_rect(Rect2(0,0,540,height), Color("251e4218") if zone >= 3 else Color("def8ff27"))
	# Near motes scroll faster than distant streaks and distant peaks.
	for i in 24:
		var speed := 0.08 + 0.055 * (i % 5)
		var x := fposmod(13 + i * 173 + t * (8.0 + i % 7) + drift * 2.0, 630.0) - 45
		var y := fposmod(514 + i * 131 + cam * speed - t * (9 + i % 12), height + 60) - 30
		var point := Vector2(x,y)
		if i % 4 == 0 and zone < 3:
			draw_rect(Rect2(point,Vector2(60 + i * 2, 4)),Color(1,1,1,0.26))
			draw_rect(Rect2(point + Vector2(18,-5),Vector2(32,5)),Color(1,1,1,0.22))
		else:
			var size := 1.4 + (i % 4) + sin(i + t * 2)
			star(point, size, Color("ffbc61") if zone == 3 else Color(1,1,1,0.67))

func _draw():
	var run: Run = game.run
	_background(run)
	if not run:
		return
	var plane: float = game.h + run.camera
	for p in run.route.platforms:
		if p.fade <= 0.0:
			continue
		var where := Vector2(p.x,plane - p.y)
		ledge(where, p.width, p.kind, p.fade, p.bounce)
		if p.item != Item.EMPTY:
			var center := Vector2(p.item_pos.x,plane - p.item_pos.y + 4.0 * sin(run.time * 4.0 + p.phase))
			if p.item == Item.EMBER:
				draw_circle(center,22,Color("fff78847"))
				stamp(FIRE,center,31)
				star(center + Vector2(17, -11), 4, WHITE)
			else:
				draw_circle(center,28,INK)
				draw_circle(center,25,Color(Rules.PALETTE[p.item]))
				draw_circle(center,21,PAPER)
				stamp(ITEMS[p.item],center,32)
				star(center + Vector2(17,-17),6)
	for part in particles:
		var at := Vector2(part.pos.x,plane - part.pos.y)
		var color: Color = part.color
		color.a = minf(1, part.life * 5.0)
		draw_rect(Rect2(at,Vector2.ONE * part.size * color.a),color)
	var foot := Vector2(run.pos.x, plane - run.pos.y)
	_player(run, foot)
	if foot.x < 52:
		_player(run,foot + Vector2(540,0))
	elif foot.x > 488:
		_player(run,foot - Vector2(540,0))
	var margin: float = game.position.x / game.scale.x
	if margin > 0:
		for x in [-margin,540.0]:
			draw_rect(Rect2(x,0,margin,game.h),Color("29234aaa"))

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
	var center := feet - Vector2(0,36)
	if run.magnet > 0.0:
		draw_arc(center, 61 + 5 * sin(run.time * 5), 0, TAU, 48, Color("ff729889"), 3.0, true)
	if run.shield or run.boost > 0:
		var color := Color("5eeaff") if run.boost <= 0 else Color("ffb627")
		draw_circle(center, 52, Color(color, 0.29))
		draw_arc(center, 52, 0, TAU, 48, color, 3.0,true)
		draw_arc(center, 47, PI * 1.1, PI * 1.37, 14, WHITE, 3.0,true)
	if run.eruption:
		for i in [-1,0,1]:
			stamp(FIRE,feet + Vector2(21*i,28 + sin(20 * run.time + i) * 14), 46)
	hero(feet, frame, 80, run.facing, run.velocity.x * 0.00028)
