extends SceneTree

const Main = preload("res://scripts/main.gd")
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")
var game := Main.new()
var output := "res://build/screens/"

func _initialize():
	call_deferred("_capture")

func save(name: String):
	game.elapsed = 1.0
	game._redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(output + name + ".png")
	if result != OK:
		push_error("Échec capture " + name)
		quit(1)

func _advance(pilot: Pilot, ticks: int):
	for i in ticks:
		game.steering = pilot.steer(game.run)
		game.run.step(game.steering)
		game._process(Rules.STEP)

func _capture():
	DirAccess.make_dir_recursive_absolute(output)
	seed(110)
	game.test_profile = "user://captures.cfg"
	DirAccess.remove_absolute(game.test_profile)
	var profile := Main.Profile.new(game.test_profile)
	profile.data.quality = 2
	profile.save()
	root.add_child(game)
	game.set_physics_process(false)
	game.set_process(false)
	game.clock = 0.6
	game.profile.data.best = 0
	await save("menu")
	game.start(402)
	game.interacted = true
	var pilot := Pilot.new()
	pilot.prefer_narrow = true
	_advance(pilot,25)
	await save("prairie")
	_advance(pilot,213)
	await save("bifurcation")
	var limit := 500
	while not game.run.aim() and limit>0:
		_advance(pilot,1)
		limit -= 1
	_advance(pilot,17)
	await save("cible")
	if not game.run.shoot():
		push_error("Aucune cible pendant la capture")
	else:
		for i in [3,6,5,6]:
			_advance(pilot,i)
			await save("tir%d" % i if i!=6 or game.run.shot_age<.25 else "reprise")
		_advance(pilot,14)
		await save("bonus")
	_advance(pilot,172)
	game.run._die("Chute libre !")
	await save("defaite_defi")
	game.start(1234)
	game.interacted = true
	game._back()
	await save("pause")
	for page in ["settings","guide","stats","credits"]:
		game._act(page)
		await save(page)
		game._back()
	game._back()
	game.best_at_start = 8764
	game.run.mission = 1
	game.run.progress = 1
	for i in range(1,6):
		var run := game.run as Run
		run.peak = (Rules.LEVELS[i]+[0,138,492,184,1066,2325][i]) * Rules.UNIT
		run.score = int(run.peak/Rules.UNIT)
		run.biome = i
		run.camera = run.peak - game.h*0.52
		run.pos.y = run.peak + [0,-15,-43,0,-66,0][i]
		run.time = [0.0,13.21,21.4,32.13,55.6,82.08][i]
		run.velocity.y = [0,227,-407,1480,1008,0][i]
		run.facing = -1 if i in [1,5] else 1
		run.pos.x = [0,337,208,298,252,239][i]
		run.shield = i == 5
		run.magnet = 5.2 if i==1 else 0
		run.flame = 3.2 if i==2 else 0
		run.boost = .59 if i==3 else (.28 if i==4 else 0.0)
		run.eruption = i==3
		run.embers = [0,13,35,72,113,216][i]
		run.charge = [0,5,3,0,1,8][i]
		game.world.reset()
		if run.boost>0:
			for n in 8:
				var p := run.pos-Vector2(27*run.facing,n*24)
				game.world.burst(p,Color("ffb420"),2)
				game.world.burst(p,Color("fff0d6"),1,true)
				game.world.advance(0.018)
		var base := run.route.last_y-2*game.h
		while base<run.camera:
			base = minf(run.camera,base+600)
			run.route.populate(base,base+game.h)
		for p in run.route.platforms:
			p.advance(0,run.time)
		game.popup_t = 0
		await save("zone%d" % i)
	game.run._die("Chute libre !")
	await save("defaite")
	game._go_home()
	game.profile.data.best = 10564
	for size in [Vector2i(540,1200),Vector2i(720,960),Vector2i(360,640)]:
		root.size = size
		await process_frame
		await process_frame
		await save("menu_%d" % size.x)
		game.start(402)
		game.interacted = true
		_advance(Pilot.new(),228)
		await save("partie_%d" % size.x)
		game._go_home()
	DirAccess.remove_absolute(game.test_profile)
	game.sound.silence()
	await create_timer(.3).timeout
	game.queue_free()
	await process_frame
	await create_timer(0.15).timeout
	quit()
