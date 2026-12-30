extends "res://scripts/art.gd"

const Route = preload("res://scripts/route.gd")
var particles: Array[Dictionary] = []

func reset():
	particles.clear()

func burst(origin: Vector2, cloud: bool):
	if game.profile.data.quality == 0:
		return
	for i in (8 if cloud else 5):
		particles.append({
			"pos": origin,
			"vel": Vector2(randf_range(-150.0,150.0),randf_range(42.0,175.0)),
			"life": randf_range(0.12,0.28), "size": randf_range(5.0,11.0) if cloud else randf_range(2.0,4.0)
		})

func advance(dt: float):
	for i in range(particles.size()-1,-1,-1):
		var part := particles[i]
		part.life -= dt
		if part.life <= 0:
			particles.remove_at(i)
			continue
		part.pos += part.vel * dt
		part.vel.y -= dt * 600

func _shadow(run: Run, plane: float):
	var support: Route.Platform
	var gap := 305.0
	for p in run.route.platforms:
		if p.broken or p.y > run.pos.y or run.pos.y-p.y > gap:
			continue
		if absf(Rules.dx(p.x,run.pos.x)) > p.width*0.5:
			continue
		support = p
		gap = run.pos.y-p.y
	if support:
		var f := 1.0-gap/305.0
		var offset := clampf(Rules.dx(support.x,run.pos.x),-support.width*0.34,support.width*0.34)
		halo(Vector2(support.x+offset,plane-support.y+2),minf(support.width,34+51*f),10+10*f,Color(.11,.11,.21,.56*f))

func _draw():
	var run: Run = game.run
	if not run:
		return
	var plane: float = game.h + run.camera
	_shadow(run,plane)
	for p in run.route.platforms:
		var y := plane-p.y
		if p.broken or y < -40 or y > game.h+100:
			continue
		if p.kind == Tile.WOOD:
			for side in [-1,1]:
				var tip := Vector2(p.x+side*(p.width*0.5+10),y+11)
				var arrow := PackedVector2Array([tip+Vector2(-side*5,-5),tip,tip+Vector2(-side*5,5)])
				draw_polyline(arrow,INK,6,true)
				draw_polyline(arrow,PAPER,3,true)
		elif p.kind == Tile.CLOUD and p.remaining > 0.0:
			# Strands of mist drift off the sides before the cloud vanishes.
			for i in 6:
				var age := fposmod((Route.Platform.LIFETIME-p.remaining)*2.5+i*0.17,1.0)
				var x := p.x+(p.width*0.42+age*20)*(1 if i%2 else -1)
				draw_circle(Vector2(x,y+15+sin(i*2.7)*11-age*14),7*(1.0-age),Color(WHITE,0.78*(1.0-age)),true,-1,true)
	for part in particles:
		var at := Vector2(part.pos.x,plane-part.pos.y)
		var alpha := minf(1, part.life * 5.0)
		draw_circle(at,part.size*alpha,Color(WHITE,0.8*alpha),true,-1,true)
	var foot := Vector2(run.pos.x, plane-run.pos.y)
	_player(run,foot)
	if foot.x < 59:
		_player(run,foot+Vector2(Rules.WIDTH,0))
	elif foot.x > Rules.WIDTH-59:
		_player(run,foot-Vector2(Rules.WIDTH,0))
	var margin: float = game.position.x / game.scale.x
	if margin > 0:
		for x in [-margin,Rules.WIDTH]:
			draw_rect(Rect2(x,0,margin,game.h),Color("18244d87"))

func _player(run: Run, feet: Vector2):
	var frame := 6
	if run.dead:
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
	var stretch := 1.0-0.058*run.squash/0.095 if frame==1 else 1.0+minf(0.042,absf(run.velocity.y)*0.00005)
	hero(feet,frame,85,run.facing,run.velocity.x*0.00028,WHITE,stretch)
