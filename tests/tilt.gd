extends SceneTree

const Tilt = preload("res://scripts/tilt.gd")
const Profile = preload("res://scripts/profile.gd")
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize():
	var path := "user://test-inclinaison.cfg"
	DirAccess.remove_absolute(path)
	var fresh := Profile.new(path)
	check(fresh.data.tilt and not fresh.data.inverted, "Nouveau profil")
	var old := ConfigFile.new()
	old.set_value("profil","tilt",false)
	old.set_value("profil","best",12345)
	old.set_value("profil","music",0.15)
	old.save(path)
	var prefs := Profile.new(path)
	check(prefs.data.tilt and prefs.data.best == 12345 and prefs.data.music == 0.15, "Migration v1")
	prefs.data.tilt = false
	prefs.save()
	check(not Profile.new(path).data.tilt, "Désactivation persistante après migration")
	prefs.data.tilt = true
	var motion := Tilt.new()
	for i in 200:
		check(motion.sample(Vector3(sin(i)*0.37, -9.8, 0),prefs.data,Rules.STEP) == 0, "Zone neutre")
	for side in [1.0,-1.0]:
		var run := Run.new(13,960)
		motion.reset()
		for i in 16:
			var steering := motion.sample(Vector3(side * 4,-9,0),prefs.data, Rules.STEP)
			if not i:
				check(absf(steering) < 0.5 and absf(steering)>0.1, "Début progressif")
			check(signf(steering) == side, "Sens du capteur")
			run.step(steering)
		check((run.pos.x - 270)*side > 62,"Déplacement réel")
		for i in 22:
			motion.sample(Vector3(0,-9,0),prefs.data,Rules.STEP)
		check(motion.output == 0.0,"Freinage")
	prefs.data.inverted = true
	check(motion.sample(Vector3(3,-9,0),prefs.data,Rules.STEP)<0, "Inversion manuelle")
	motion.calibrate()
	for i in 36:
		motion.sample(Vector3(-1.2,-9.6,0),prefs.data,Rules.STEP)
	check(is_equal_approx(prefs.data.neutral,-1.2) and motion.output==0, "Calibration")
	check(motion.sample(Vector3.ZERO,prefs.data,Rules.STEP)==0,"Sans capteur")
	var previous := 0.0
	for level in [0.0, 0.5, 1.0]:
		prefs.data.sensitivity = level
		motion.reset()
		for i in 24:
			motion.sample(Vector3(-2.9,-9.3,0),prefs.data,Rules.STEP)
		check(motion.output>previous,"Sensibilité progressive")
		previous = motion.output
	prefs.save()
	var saved := Profile.new(path).data
	check(is_equal_approx(saved.neutral, prefs.data.neutral) and saved.sensitivity == prefs.data.sensitivity and saved.inverted, "Conserver calibration et sensibilité")
	DirAccess.remove_absolute(path)
	print("Inclinaison : %d vérifications, %d échecs." % [checks,failures])
	quit(1 if failures else 0)
