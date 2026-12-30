extends SceneTree

# The movie samples one continuous seeded ascent. Skipped sections still
# simulate all inputs and collisions. No markers or scripted jumps in game.
const Main = preload("res://scripts/main.gd")
const Rules = preload("res://resources/rules.gd")
const Pilot = preload("res://tests/pilot.gd")
const PATH := "user://replay.cfg"
const CLIPS := [[0,176],[226,86],[636,125],[1746,110],[3300,114],[6090,113],[12600,151]]
var game := Main.new()
var pilot := Pilot.new()
var seen := {}
var frames := 0

func _initialize():
	call_deferred("_start")

func _tick(visible: bool, miss := false):
	var run := game.run
	if run.dead:
		return
	var before := run.jumps
	var steer := 1.0 if miss else pilot.steer(run)
	if visible:
		game.pointers.clear()
		if steer:
			game.pointers[0] = steer
		game._physics_process(Rules.STEP)
	else:
		run.step(steer)
	if visible and run.jumps != before:
		seen[run.last_landing.kind] = true

func _seek(altitude: int) -> bool:
	var r := game.run
	r.effect.disconnect(game._effect)
	while r.score < altitude and not r.dead and r.time < 580:
		_tick(false)
	r.effect.connect(game._effect)
	game.world.reset()
	return not r.dead and r.score >= altitude

func _record(count: int, miss := false):
	for i in count:
		_tick(true,miss)
		_tick(true,miss)
		await process_frame
		frames += 1
		if game.run.dead:
			break

func _hold(count: int):
	for i in count:
		await process_frame
		frames += 1

func _start():
	seed(110)
	DirAccess.remove_absolute(PATH)
	game.test_profile = PATH
	var prefs := Main.Profile.new(PATH)
	prefs.data.quality = 2
	prefs.save()
	root.add_child(game)
	game.set_physics_process(false)
	await _hold(44)
	game.start(402)
	for clip in CLIPS:
		if not _seek(clip[0]):
			break
		print("Extrait %d m après %d rebonds." % [game.run.score,game.run.jumps])
		await _record(clip[1])
	var score := game.run.score
	var valid := not game.run.dead and score>12700 and seen.size()==Rules.Tile.size()
	await _record(150,true)
	print("Chute à %d m, %d rebonds. Surfaces filmées %s." % [game.run.score,game.run.jumps,seen.keys()])
	valid = valid and game.screen=="over"
	await _hold(49)
	game._pointer(1,Vector2(270,592),true,false)
	game._pointer(1,Vector2(270,592),false,false)
	valid = valid and game.screen=="play" and game.run.score==0 and game.best_at_start>=score
	pilot = Pilot.new()
	await _record(63)
	valid = valid and game.run.jumps>=2 and not game.run.dead
	print("Reprise à %d m, %d images. Validation %s" % [game.run.score,frames,valid])
	game.sound.silence()
	DirAccess.remove_absolute(PATH)
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	quit(0 if valid else 1)
