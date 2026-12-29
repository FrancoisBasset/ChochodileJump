extends RefCounted

const DEFAULTS := {
	"best": 0, "games": 0, "distance": 0, "embers": 0, "jumps": 0,
	"music": 0.56, "sfx": 0.78, "vibration": true, "tilt": false
}
var data := DEFAULTS.duplicate()
var path: String

func _init(file_path := "user://profil.cfg"):
	path = file_path
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for key in DEFAULTS:
		var value = config.get_value("profil", key, DEFAULTS[key])
		if typeof(value) != typeof(DEFAULTS[key]):
			continue
		match typeof(value):
			TYPE_INT:
				data[key] = maxi(0, value)
			TYPE_FLOAT:
				data[key] = clampf(value, 0.0, 1.0) if is_finite(value) else DEFAULTS[key]
			TYPE_BOOL:
				data[key] = value

func save():
	var config := ConfigFile.new()
	for key in data:
		config.set_value("profil", key, data[key])
	if config.save(path + ".tmp") != OK or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		push_warning("Impossible de sauvegarder le profil.")
