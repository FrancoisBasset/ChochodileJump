extends SceneTree

# Run with a real renderer (X11 or Wayland). The dummy headless driver
# cannot verify projection, GL shader compilation or 3D draw-call counts.
const Main = preload("res://scripts/main.gd")
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const PATH := "user://test-rendu.cfg"
var game := Main.new()
var checks := 0
var failures := 0

func _initialize():
	call_deferred("_exercise")

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func render():
	game._redraw()
	await process_frame
	await RenderingServer.frame_post_draw

func _check_positions():
	var run: Run = game.run
	var count := 0
	for p in run.route.platforms:
		var y := game.h+run.camera-p.y
		if p.fade <= 0 or y < -70 or y > game.h+38:
			continue
		var mesh := game.stage.blocks[count]
		var point := game.stage.camera.unproject_position(mesh.global_position)
		var center := game.to_global(Vector2(p.x,y))
		check(center.distance_to(point) < 0.25,"Projection %s / %s" % [point,center])
		check(mesh.visible and mesh.mesh == game.stage.terrain.models[p.kind],"Modèle de plateforme")
		count += 1
	for i in range(count,game.stage.blocks.size()):
		check(not game.stage.blocks[i].visible,"Plateforme inactive masquée")

func _exercise():
	DirAccess.remove_absolute(PATH)
	game.test_profile = PATH
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	for level in [0,1,2]:
		game.profile.data.quality = level
		game.start(2087)
		var run := game.run as Run
		for i in 6:
			run.peak = (Rules.LEVELS[i]+138)*Rules.UNIT
			run.camera = run.peak-0.52*game.h
			run.score = int(run.peak/Rules.UNIT)
			run.biome = i
			run.pos.y = run.peak
			run.route.populate(run.camera,run.camera+game.h)
			run.route.populate(run.camera,run.camera+game.h)
			await render()
			check(game.stage.area==i,"Zone %d" % i)
			_check_positions()
			var before := Time.get_ticks_usec()
			var frames := 6
			for n in frames:
				run.time += 1.0/60
				await render()
			var elapsed := Time.get_ticks_usec()-before
			var draws := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)
			var primitives := root.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)
			print("%s / %s  %d appels, %d primitives, %.1f ms par image sur %s" % [Main.Profile.QUALITY[level], Rules.BIOMES[i],draws,primitives,elapsed/1000.0/frames,RenderingServer.get_video_adapter_name()])
			check(draws>0 and primitives>0,"Rendu vide")
		check(game.stage.blocks.size()<=36, "Taille du pool 3D")
		for height in [539,544,545,546,552,589,590]:
			run.score = height
			await render()
			check(game.stage.veil.visible == (height<590),"Banc de brume pendant la transition")
		game._go_home()
	game.start(2)
	for size in [Vector2i(540,1200),Vector2i(720,960),Vector2i(360,640)]:
		root.size = size
		await process_frame
		await render()
		_check_positions()
	DirAccess.remove_absolute(PATH)
	game.sound.silence()
	await create_timer(.3).timeout
	game.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("Rendu : %d vérifications, %d échecs." % [checks,failures])
	quit(1 if failures else 0)
