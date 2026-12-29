extends SceneTree

# The movie is a selection of segments from one deterministic run. We
# simulate the skipped ticks too, including pickups, collisions and boosts.
const Main = preload("res://scripts/main.gd")
const Rules = preload("res://resources/rules.gd")
const Route = preload("res://scripts/route.gd")
const Run = preload("res://scripts/run.gd")
const PATH := "user://replay.cfg"
const CLIPS := [[0,450],[552,126],[954,132],[1734,139],[3183,167]]
var game := Main.new()
var target: Route.Platform
var ticks := 0

func _initialize():
	call_deferred("_start")

func _tick(drawing: bool):
	var r: Run = game.run
	var apex := r.pos.y+pow(maxf(r.velocity.y,0),2)/(2*Rules.GRAVITY)
	if r.boost>0:
		apex = r.pos.y+350
	if r.velocity.y>0 or not target:
		for p in r.route.platforms:
			if p.on_route and p.y+20<apex and p.y>r.pos.y-25:
				target = p
	var delta := Rules.dx(r.pos.x,target.x)
	var braking := r.velocity.x*absf(r.velocity.x)/(2*Rules.ACCEL)
	var steer := signf(delta-braking) if absf(delta-braking)>5.0 else 0.0
	if r.charge>=Rules.CHARGE and r.boost==0 and r.time>9:
		r.ignite()
	if drawing:
		game.pointers.clear()
		if steer:
			game.pointers[0] = steer
		game._physics_process(Rules.STEP)
	else:
		r.step(steer)
	ticks+=1

func _start():
	seed(110)
	DirAccess.remove_absolute(PATH)
	game.test_profile = PATH
	var prefs := Main.Profile.new(PATH)
	prefs.data.quality = 2
	prefs.save()
	root.add_child(game)
	game.set_physics_process(false)
	for i in 57:
		await process_frame
	game.start(402)
	for clip in CLIPS:
		var r := game.run as Run
		if ticks<clip[0]*2:
			r.effect.disconnect(game._effect)
			while ticks<clip[0]*2:
				_tick(false)
			r.effect.connect(game._effect)
			game.world.reset()
			game.popup_t = 0.0
			game.boosted = r.boost>0
			game._update_audio()
		print("Extrait à %.1f s, %d m" % [r.time,r.score])
		for i in clip[1]:
			_tick(true)
			_tick(true)
			await process_frame
			if r.dead:
				push_error("La démonstration a quitté la route.")
				quit(1)
				return
	print("Fin de l’enregistrement à %d m, %d rebonds." % [game.run.score,game.run.jumps])
	var passed := game.run.biome == 5
	game.sound.silence()
	DirAccess.remove_absolute(PATH)
	await create_timer(.25).timeout
	game.queue_free()
	await process_frame
	quit(0 if passed else 1)
