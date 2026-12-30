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
		game.world.advance(Rules.STEP)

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
	var pilot := Pilot.new()
	pilot.tilt = true
	game.sound.sfx_volume = 0.0
	for shot in [["prairie",66],["zone1",699],["zone2",1800],["zone3",3354],["zone4",6159],["zone5",12739]]:
		# Use a single continuous climb with the actual physics and generator.
		while game.run.score < shot[1] and game.run.time < 580 and not game.run.dead:
			_advance(pilot,1)
		if game.run.dead or game.run.score < shot[1]:
			push_error("Échec du parcours pour " + shot[0])
			quit(1)
			return
		await save(shot[0])
		print("%s %d m x%.0f" % [shot[0],game.run.score,game.run.pos.x])
	# Deliberately miss the next jump.
	for tick in 240:
		if game.run.dead:
			break
		game.run.step(1)
	if not game.run.dead:
		quit(1)
		return
	await save("defaite")
	game._act("retry")
	_advance(Pilot.new(),25)
	game._back()
	await save("pause")
	for page in ["settings","guide","stats","credits"]:
		game._act(page)
		await save(page)
		game._back()
	game._go_home()
	for size in [Vector2i(540,1200),Vector2i(720,960),Vector2i(360,640)]:
		root.size = size
		await process_frame
		await process_frame
		await save("menu_%d" % size.x)
		game.start(402)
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
