extends RefCounted

const Tilt = preload("res://scripts/tilt.gd")
const Rules = preload("res://resources/rules.gd")
const VERSION := 3
const QUALITY := ["Éco", "Normal", "Élevé"]
const DEFAULTS := {
	"best_combo": 0, "completed": 0, "trail": 0,
	"best": 0, "games": 0, "distance": 0, "embers": 0, "jumps": 0,
	"music": 0.56, "sfx": 0.78, "vibration": true, "tilt": true,
	"inverted": false, "neutral": 0.0, "sensitivity": 0.5, "quality": 1
}
var data := DEFAULTS.duplicate()
var path: String

static func auto_quality() -> int:
	var ram := int(OS.get_memory_info().get("physical", 0)) / 1048576.0
	var cores := OS.get_processor_count()
	if (ram > 0 and ram < 3200) or cores <= 3:
		return 0
	if OS.get_name() != "Android" or (ram >= 7400 and cores >= 8):
		return 2
	return 1

func _init(file_path := "user://profil.cfg"):
	path = file_path
	data.quality = auto_quality()
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	var legacy: bool = config.get_value("format", "version", 1) == 1
	for key in DEFAULTS:
		# 1.0 offered a default-off switch. Migrate once without undoing
		# an explicit opt-out made in 1.1 on subsequent launches.
		if legacy and key == "tilt":
			continue
		var value = config.get_value("profil", key, data[key])
		if typeof(value) != typeof(DEFAULTS[key]):
			continue
		match typeof(value):
			TYPE_INT:
				data[key] = clampi(value, 0, 2) if key == "quality" else maxi(0, value)
			TYPE_FLOAT:
				if not is_finite(value):
					continue
				data[key] = clampf(value, -Tilt.MAX_OFFSET, Tilt.MAX_OFFSET) if key == "neutral" else clampf(value, 0.0, 1.0)
			TYPE_BOOL:
				data[key] = value
	data.trail = mini(data.trail,mini(data.completed,Rules.TRAILS.size()-1))
	if legacy:
		save()

func save():
	var config := ConfigFile.new()
	config.set_value("format", "version", VERSION)
	for key in data:
		config.set_value("profil", key, data[key])
	if config.save(path + ".tmp") != OK or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		push_warning("Impossible de sauvegarder le profil.")
