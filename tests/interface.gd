extends SceneTree

const Main = preload("res://scripts/main.gd")
const Profile = preload("res://scripts/profile.gd")
const Rules = preload("res://resources/rules.gd")
var game := Main.new()
var checks := 0
var failures := 0
const PATH := "user://test-ui.cfg"

func _initialize():
	call_deferred("_exercise")

func check(condition: bool, label: String):
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func _frame():
	game._redraw()
	await process_frame
	await process_frame

func touch(id: int, pos: Vector2, down: bool):
	var event := InputEventScreenTouch.new()
	event.index = id
	event.pressed = down
	event.position = game.to_global(pos)
	game._input(event)

func tap(key: String):
	await _frame()
	check(key in game.buttons, "Bouton absent : " + key)
	if not key in game.buttons:
		return
	var point: Vector2 = game.buttons[key].get_center()
	touch(1,point,true)
	touch(1,point,false)
	await _frame()

func _exercise():
	DirAccess.remove_absolute(PATH)
	game.test_profile = PATH
	root.add_child(game)
	game.set_physics_process(false)
	await _frame()
	check(game.screen == "home","Écran d'accueil")
	await tap("settings")
	check(game.screen == "settings","Options")
	var area: Rect2 = game.buttons["music"]
	touch(1,area.get_center(),true)
	game._drag(1,Vector2(area.position.x-70,area.get_center().y))
	touch(1,area.position,false)
	check(game.profile.data.music == 0.0, "Couper la musique")
	await tap("sfx")
	check(is_equal_approx(game.profile.data.sfx,0.5),"Volume des sons")
	check(game.profile.data.tilt, "Inclinaison au premier lancement")
	await tap("tilt")
	await tap("inverted")
	await tap("calibrate")
	check(game.calibration_status.contains("Tactile"), "Pas de capteur")
	await tap("sensitivity")
	await tap("quality0")
	await tap("vibration")
	await tap("back")
	var saved := Profile.new(PATH)
	check(not saved.data.tilt and saved.data.inverted and saved.data.quality == 0 and not saved.data.vibration and saved.data.music == 0, "Préférences persistantes")
	for p in ["credits","stats"]:
		await tap(p)
		check(game.screen == p,"Accès " + p)
		game._back()
		check(game.screen == "home","Retour depuis " + p)
	await tap("settings")
	await tap("tilt")
	await tap("inverted")
	Input.set_accelerometer(Vector3(1.0,-9.6,0))
	game._physics_process(Rules.STEP)
	await tap("calibrate")
	for i in 30:
		game._physics_process(Rules.STEP)
	check(is_equal_approx(game.profile.data.neutral,1.0),"Calibration depuis Options")
	check(is_equal_approx(Profile.new(PATH).data.neutral,1.0),"Décalage mémorisé")
	await tap("back")
	await tap("play")
	check(game.screen == "play" and game.run != null,"Démarrage")
	var waiting := Main.Run.new(402,960)
	for i in 315:
		waiting.step(0)
	check(waiting.jumps>=5 and game.hud.hint_text(waiting).contains("Incline"),"Rebonds sur place sans avance du tutoriel")
	waiting.score = 144
	check(game.hud.hint_text(waiting).contains("étoiles"),"Annonce à la première bifurcation")
	Input.set_accelerometer(Vector3(5.2,-8.2,0))
	for i in 14:
		game._physics_process(Rules.STEP)
	check(game.run.pos.x>312 and game.steering>0.9,"Capteur vers la droite en jeu")
	Input.set_accelerometer(Vector3(-3.2,-9.2,0))
	for i in 16:
		game._physics_process(Rules.STEP)
	check(game.run.velocity.x < 0 and game.steering<-.9,"Capteur vers la gauche en jeu")
	touch(4,Vector2(490,700),true)
	game._physics_process(Rules.STEP)
	check(game.steering==1.0,"Le toucher prime sur le capteur")
	Input.set_accelerometer(Vector3.ZERO)
	for i in 18:
		game._physics_process(Rules.STEP)
	check(game.run.pos.x > 340, "Direction tactile à droite")
	game._drag(4,Vector2(70,700))
	game._physics_process(Rules.STEP)
	check(game.steering < 0, "Changement de côté")
	game.run.charge = 2
	await tap("shoot")
	check(game.run.charge==2 and game.run.shots==0,"Tir sans cible gratuit")
	var capsule := game.run.route.platforms[4]
	capsule.item = Rules.Item.SHIELD
	capsule.locked = true
	await tap("shoot")
	check(game.run.target==capsule and game.run.charge==1,"Une braise par tir")
	for i in 20:
		game._physics_process(Rules.STEP)
	check(not capsule.locked and game.pointers.has(4) and game.steering==-1,"Garder la direction pendant le tir à deux doigts")
	game.run.charge = 8
	await tap("ignite")
	check(game.run.eruption and game.pointers.has(4), "Éruption multitouch")
	touch(4,Vector2(70,700),false)
	await tap("pause")
	var pos := game.run.pos
	for i in 45:
		game._physics_process(Rules.STEP)
	check(game.run.pos == pos and game.screen == "pause", "Pause effective")
	await tap("guide")
	await tap("back")
	check(game.screen == "pause","Retour du guide")
	await tap("settings")
	await tap("back")
	await tap("resume")
	game._physics_process(Rules.STEP)
	check(game.run.pos != pos, "Reprise")
	game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(game.screen == "pause" and game.suspended, "Arrière-plan")
	game._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	game._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(game.screen == "play" and not game.suspended, "Retour Android")
	game.run.centers = 3
	game.run._challenge()
	check(Profile.new(PATH).data.trail==1 and game.run.completed,"Défi sauvegardé immédiatement")
	game.run._challenge()
	game._save_run()
	check(Profile.new(PATH).data.completed==1,"Un seul déblocage par partie")
	var collected := game.run.embers
	game.run.take(Rules.Item.EMBER)
	game.run._die("Chute libre !")
	check(game.screen == "over", "Fin de partie")
	saved = Profile.new(PATH)
	check(saved.data.distance == game.run.score and saved.data.embers == collected + 1 and saved.data.embers == game.run.embers and saved.data.games == 1,"Sauvegarde après une pause et une défaite")
	await tap("retry")
	check(game.screen == "play" and game.run.pos.x == 270 and game.run.score == 0 and not game.run.dead, "Rejouer")
	check(game.run.mission==1 and game.run.progress==0,"Rotation du défi à la nouvelle partie")
	await tap("pause")
	await tap("home")
	await tap("stats")
	check("trail0" in game.buttons and "trail1" in game.buttons and not "trail2" in game.buttons,"Couleurs gagnées ou verrouillées")
	await tap("trail0")
	check(Profile.new(PATH).data.trail==0,"Choix de la couleur initiale")
	await tap("trail1")
	check(Profile.new(PATH).data.trail==1,"Choix d’une couleur débloquée")
	await tap("back")
	check(game.screen == "home" and game.run == null and game.profile.data.games == 2, "Menu principal")
	game.queue_free()
	await _frame_after_exit()
	DirAccess.remove_absolute(PATH)
	print("Interface : %d vérifications, %d échecs." % [checks,failures])
	quit(1 if failures else 0)

func _frame_after_exit():
	await process_frame
	await create_timer(0.2).timeout
