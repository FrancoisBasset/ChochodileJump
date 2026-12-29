extends SceneTree

# Two takes of the same seed. The second simulates every tick between the
# excerpts as well. The movie overlay is outside the shipped game.
const Main = preload("res://scripts/main.gd")
const Rules = preload("res://resources/rules.gd")
const Pilot = preload("res://tests/pilot.gd")
const Art = preload("res://scripts/art.gd")
const PATH := "user://replay.cfg"
const MAP := 402
var game := Main.new()
var caption := Art.new()
var pilot: Pilot
var title := ""
var seen_boost := false
var fired := false
var anchor := Vector2.ZERO
var merge := Vector2.ZERO
var bad := false

func _initialize():
	call_deferred("_start")

func _label():
	if title.is_empty() or game.screen!="play":
		return
	var y := game.h-135
	caption.box(Rect2(41,y-25,458,50),Art.INK,25,2,Art.GOLD)
	caption.words(title,270,y,22,Art.WHITE,0,Art.INK,true)

func _take(detour: bool):
	pilot = Pilot.new()
	pilot.prefer_narrow = detour
	pilot.latency = 7
	game.profile.data.games = 0
	game.profile.data.completed = 0
	game.profile.data.trail = 0
	game.start(MAP)

func _tick(visible: bool):
	var r := game.run
	if r.dead:
		bad = true
		return
	if pilot.prefer_narrow and visible:
		if not fired and r.aim() and r.charge>0 and r.jumps>=9:
			game._act("shoot")
			fired = r.shots>0
			print("Tir à %.2f s, %d m" % [r.time,r.score])
		elif not seen_boost and fired and r.jumps>=13 and r.charge==8:
			game._act("ignite")
			seen_boost = r.eruption
			print("Éruption à %.2f s, %d m" % [r.time,r.score])
	var before := r.jumps
	var steer := pilot.steer(r)
	if visible:
		game.pointers.clear()
		if steer:
			game.pointers[0] = steer
		game._physics_process(Rules.STEP)
	else:
		r.step(steer)
	if before!=r.jumps and r.jumps==5:
		if pilot.prefer_narrow:
			bad = bad or not anchor.is_equal_approx(r.pos)
		else:
			anchor = r.pos
	if before!=r.jumps and r.jumps<=10 and r.last_landing.join==1:
		var at := Vector2(r.last_landing.x,r.last_landing.y)
		print("Bifurcation depuis %s, jonction %s au rebond %d, %d braises." % [anchor,at,r.jumps,r.embers])
		if pilot.prefer_narrow:
			bad = bad or not merge.is_equal_approx(at) or r.detours!=1 or r.jumps!=8
		else:
			merge = at
			bad = bad or r.jumps!=9

func _seek(altitude: int):
	var r := game.run
	r.effect.disconnect(game._effect)
	while r.score<altitude and not r.dead and r.time<750:
		_tick(false)
	if r.dead or r.score<altitude:
		bad = true
	r.effect.connect(game._effect)
	game.world.reset()
	game.popup_t = 0.0
	game.boosted = r.boost>0
	game._update_audio()

func _record(frames: int, note: String):
	title = note
	caption.queue_redraw()
	for i in frames:
		_tick(true)
		_tick(true)
		await process_frame
		if game.run.dead or bad:
			print("Arrêt à %d m, %s" % [game.run.score,game.run.cause])
			return

func _start():
	seed(110)
	DirAccess.remove_absolute(PATH)
	game.test_profile = PATH
	var prefs := Main.Profile.new(PATH)
	prefs.data.quality = 2
	prefs.save()
	root.add_child(game)
	game.add_child(caption)
	caption.draw.connect(_label)
	game.set_physics_process(false)
	for i in 45:
		await process_frame
	_take(false)
	await _record(96,"")
	await _record(146,"1   •   Voie large, trois appuis")
	_take(true)
	# Rewind to just before the fifth bounce, preserving actual pickups.
	game.sound.sfx_volume = 0.0
	for i in 192:
		_tick(false)
		game.world.advance(Rules.STEP)
		game.popup_t = maxf(0,game.popup_t-Rules.STEP)
	game._update_audio()
	await _record(110,"2   •   Détour, braises et tremplin")
	await _record(93,"Une braise pour ouvrir la capsule")
	await _record(108,"Huit braises pour l’Éruption")
	pilot.prefer_narrow = false
	for clip in [[822,84,"Forêt   •   La roche se fissure"],[2020,97,"Montagnes   •   Freine sur la glace"],[3324,93,"Volcan   •   Évite les pointes"],[5935,108,"Nuages   •   Un rebond par nuage"],[12120,138,"Espace   •   Enchaîne les obstacles"]]:
		if bad:
			break
		_seek(clip[0])
		print("Extrait %d m après %d rebonds." % [game.run.score,game.run.jumps])
		await _record(clip[1],clip[2])
	var passed := not bad and not game.run.dead and game.run.score>12200 and seen_boost and fired and merge!=Vector2.ZERO and game.run.detours>=1
	print("Fin de l’enregistrement à %d m, %d rebonds. Validation %s" % [game.run.score,game.run.jumps,passed])
	game.sound.silence()
	DirAccess.remove_absolute(PATH)
	await create_timer(.25).timeout
	game.queue_free()
	await process_frame
	quit(0 if passed else 1)
