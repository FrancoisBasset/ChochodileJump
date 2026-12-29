extends Node2D

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Profile = preload("res://scripts/profile.gd")
const Tilt = preload("res://scripts/tilt.gd")
const Sound = preload("res://scripts/sound.gd")
const Stage = preload("res://scripts/scene/stage.gd")
const World = preload("res://scripts/world.gd")
const Hud = preload("res://scripts/hud.gd")
const Item = Rules.Item
const Tile = Rules.Tile

var profile: Profile
var sound := Sound.new()
var stage := Stage.new()
var world := World.new()
var hud := Hud.new()
var run: Run
var screen := "home"
var previous := "home"
var h := 960.0
var inset := 0.0
var bottom := 0.0
var clock := 0.0
var elapsed := 0.0
var popup := ""
var popup_t := 0.0
var best_at_start := 0
var last_saved := Vector3i.ZERO
var pointers := {}
var buttons := {}
var held := {}
var suspended := false
var boosted := false
var steering := 0.0
var motion := Tilt.new()
var calibration_status := ""
var interacted := false
var test_profile := ""

func _ready():
	profile = Profile.new() if test_profile.is_empty() else Profile.new(test_profile)
	add_child(sound)
	stage.game = self
	add_child(stage)
	world.game = self
	hud.game = self
	add_child(world)
	add_child(hud)
	get_viewport().size_changed.connect(_resize)
	_resize()
	_update_audio()

func _resize():
	var size := get_viewport_rect().size
	scale = Vector2.ONE * minf(size.x / Rules.WIDTH, size.y / 900.0)
	position.x = (size.x - Rules.WIDTH * scale.x) / 2.0
	h = size.y / scale.y
	if OS.get_name() == "Android":
		var safe := DisplayServer.get_display_safe_area()
		var real := DisplayServer.window_get_size()
		if real.y > 0 and safe.size.y > 0:
			inset = clampf(float(safe.position.y) / real.y * h, 0.0, 80.0)
			bottom = clampf(float(real.y - safe.end.y) / real.y * h, 0.0, 72.0)
	if run:
		run.height = h
		run.top_inset = inset
		run.route.populate(run.camera, run.camera + h)
	buttons.clear()
	_redraw()

func home_ground() -> float:
	return inset + (h - inset - bottom) * 0.544 + 4.0 * sin(clock*1.52)

func _redraw():
	if DisplayServer.get_name() != "headless":
		stage.sync()
	world.queue_redraw()
	hud.queue_redraw()

func _switch(next: String):
	elapsed = 0.0
	pointers.clear()
	held.clear()
	buttons.clear()
	motion.reset()
	calibration_status = ""
	steering = 0.0
	screen = next
	_update_audio()
	_redraw()

func _update_audio():
	sound.configure(profile.data, screen == "play", boosted and screen == "play", suspended or screen == "pause")

func start(seed_value := -1):
	run = Run.new(randi() if seed_value == -1 else seed_value,h,profile.data.games%Rules.GOALS.size())
	run.top_inset = inset
	run.effect.connect(_effect)
	profile.data.games += 1
	last_saved = Vector3i.ZERO
	best_at_start = profile.data.best
	profile.save()
	interacted = false
	boosted = false
	popup_t = 0.0
	world.reset()
	_switch("play")

func _save_run():
	if run:
		var now := Vector3i(run.score, run.embers, run.jumps)
		var delta := now - last_saved
		profile.data.distance += delta.x
		profile.data.embers += delta.y
		profile.data.jumps += delta.z
		profile.data.best = maxi(profile.data.best, run.score)
		profile.data.best_combo = maxi(profile.data.best_combo,run.best_combo)
		last_saved = now
	profile.save()

func _go_home():
	_save_run()
	run = null
	previous = "home"
	world.reset()
	_switch("home")

func _back():
	match screen:
		"play":
			_save_run()
			_switch("pause")
		"pause":
			_switch("play")
		"settings", "stats", "credits", "guide":
			profile.save()
			_switch(previous)
		"over":
			_go_home()
		"home":
			if test_profile.is_empty():
				sound.silence()
				get_tree().quit()

func _act(action: String):
	if action.is_empty():
		return
	match action:
		"play", "retry":
			_save_run()
			start()
		"pause", "resume", "back":
			_back()
		"home":
			_go_home()
		"settings", "stats", "credits", "guide":
			previous = screen
			_switch(action)
		"quality0", "quality1", "quality2":
			profile.data.quality = int(action.right(1))
			profile.save()
		"calibrate":
			if motion.has_sensor:
				calibration_status = "Garde le téléphone immobile…"
				motion.calibrate()
			else:
				calibration_status = "Capteur indisponible • Tactile actif"
		"tilt", "inverted", "vibration":
			profile.data[action] = not profile.data[action]
			if action == "tilt":
				motion.reset()
				calibration_status = ""
			if action == "vibration":
				_buzz(32)
			profile.save()
		"trail0", "trail1", "trail2", "trail3", "trail4", "trail5":
			var index := int(action.right(1))
			if index<=profile.data.completed:
				profile.data.trail = index
				profile.save()
		"shoot":
			if not run.shoot():
				if run.boost>0:
					_note("Vol en cours")
				elif run.charge<=0:
					_note("Il te faut une braise")
				elif not run.target:
					_note("Pas de cible en vue")
			return
		"ignite":
			if not run.ignite():
				if run.cooldown:
					_note("Encore %d rebond%s" % [run.cooldown,"s" if run.cooldown>1 else ""])
				elif run.target:
					_note("Tir en cours")
				else:
					_note("Ramasse 8 braises !")
			return
	sound.play("pick", 0.84, 0.46)

func _notification(what: int):
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_back()
		NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			suspended = true
			if screen == "play":
				_back()
			_update_audio()
		NOTIFICATION_WM_WINDOW_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			suspended = false
			_update_audio()
		NOTIFICATION_WM_CLOSE_REQUEST:
			_save_run()

func _buzz(ms: int):
	if OS.get_name() == "Android" and profile.data.vibration:
		Input.vibrate_handheld(ms)

func _note(message: String):
	popup = message
	popup_t = 1.25

func _effect(event: String, where: Vector2, value: int):
	match event:
		"land":
			world.burst(where, Color("fff5d5"), 6)
			if value == Tile.VOLCANO:
				world.burst(where, Color("ff8c28"), 22)
				sound.play("fire")
				_buzz(24)
			elif value == Tile.CRACKED:
				stage.shatter(where)
				sound.play("break")
				world.burst(where, Color("736187"), 10)
			else:
				sound.play("land", randf_range(0.94,1.08), 0.42)
		"pickup":
			sound.play("pick", 0.96 + run.charge * 0.035)
			world.burst(where + Vector2(0,36), Color(Rules.PALETTE[value]), 12)
			if value != Item.EMBER:
				_note(Rules.ITEM_NAMES[value])
				_buzz(14)
		"center":
			if value%3==0 or run.centers==1:
				world.award(where,"Au centre !" if value==1 else "Centre ×%d   +1" % value)
		"detour":
			world.award(where,"Détour réussi !")
			sound.play("pick",1.3)
		"complete":
			profile.data.completed += 1
			if profile.data.completed<Rules.TRAILS.size():
				run.unlock = profile.data.completed
				profile.data.trail = run.unlock
				_note("Traînée %s gagnée !" % Rules.TRAILS[run.unlock])
			else:
				_note("Défi réussi !")
			world.burst(where,Color(Rules.TRAIL_COLORS[profile.data.trail]),21)
			sound.play("pick",1.48)
			_buzz(25)
			_save_run()
		"shoot":
			sound.play("fire",1.32,.68)
			_buzz(10)
		"hit":
			world.burst(where,Color("ffea92"),19)
			sound.play("break",1.26)
			world.award(where,Rules.ITEM_NAMES[value]+" !")
		"ready":
			_note("Éruption prête !")
		"eruption":
			sound.play("fire", 0.85)
			world.burst(where, Color("ffcb35"), 28)
			_buzz(32)
			_note("Éruption !")
		"block":
			_note("Bouclier utilisé")
			world.burst(where, Color("57e3fc"), 18)
			sound.play("break")
		"biome":
			_note(Rules.BIOMES[value])
			sound.play("pick", 1.4)
		"lost":
			sound.play("lost")
			_buzz(60)
			_save_run()
			_switch("over")

func _physics_process(dt: float):
	if suspended or screen not in ["settings", "play"]:
		return
	var calibrating := motion.remaining > 0.0
	var axis := motion.sample(Input.get_accelerometer(), profile.data, dt)
	if screen == "settings":
		if calibrating and motion.remaining == 0.0:
			if motion.weight > Tilt.CALIBRATION_TIME * 0.6:
				profile.save()
				calibration_status = "Position neutre enregistrée"
				_buzz(20)
			else:
				calibration_status = "Réessaie en tenant le téléphone"
		return
	steering = float(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_A))
	if not pointers.is_empty():
		steering = pointers.values().back()
	elif profile.data.tilt and is_zero_approx(steering):
		steering = axis
	interacted = interacted or absf(steering) > 0.1
	run.step(steering)
	if boosted != (run.boost > 0):
		boosted = run.boost > 0
		_update_audio()
	if run.score - last_saved.x >= 500:
		_save_run()

func _process(dt: float):
	if suspended:
		return
	clock += dt
	elapsed += dt
	if screen == "play":
		world.advance(dt)
		popup_t = maxf(0, popup_t - dt)
	_redraw()

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE, KEY_P:
				if event.keycode == KEY_ESCAPE or screen in ["pause", "play"]:
					_back()
			KEY_F:
				if screen=="play":
					_act("shoot")
			KEY_SPACE, KEY_ENTER:
				match screen:
					"home", "over": _act("play")
					"play": _act("ignite")
					"pause": _act("resume")
	elif event is InputEventScreenTouch:
		_pointer(event.index, to_local(event.position), event.pressed, event.canceled)
	elif event is InputEventScreenDrag:
		_drag(event.index, to_local(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer(-1, to_local(event.position), event.pressed, false)
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
		_drag(-1, to_local(event.position))

func _hit(p: Vector2) -> String:
	for action in buttons:
		if buttons[action].has_point(p):
			return action
	return ""

func _set_slider(action: String, x: float):
	var area: Rect2 = buttons[action]
	profile.data[action] = clampf((x - area.position.x) / area.size.x, 0, 1)
	if action != "sensitivity":
		_update_audio()

func _drag(id: int, p: Vector2):
	if id in pointers:
		pointers[id] = -1.0 if p.x < Rules.WIDTH / 2 else 1.0
	elif held.get(id, "") in ["music", "sfx", "sensitivity"] and held[id] in buttons:
		_set_slider(held[id], p.x)

func _pointer(id: int, p: Vector2, pressed: bool, canceled: bool):
	var action := _hit(p)
	if pressed and not canceled:
		if action == "" and screen == "play":
			pointers[id] = -1.0 if p.x < Rules.WIDTH / 2 else 1.0
		else:
			held[id] = action
			_drag(id, p)
	else:
		pointers.erase(id)
		var button: String = held.get(id, "")
		held.erase(id)
		if canceled:
			return
		if button in ["music", "sfx", "sensitivity"]:
			profile.save()
			if button == "sfx":
				sound.play("pick")
		elif action == button:
			_act(action)
