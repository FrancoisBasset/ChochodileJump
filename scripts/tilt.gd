extends RefCounted

# Godot presents the gravity component along the screen's X axis, in m/s².
# In portrait, lowering the right edge gives a positive reading.
const DEADZONE := 0.38
const FULL := 3.8
const MAX_OFFSET := 4.5
const CALIBRATION_TIME := 0.45
var output := 0.0
var remaining := 0.0
var sum := 0.0
var weight := 0.0
var has_sensor := false

func reset():
	output = 0.0
	remaining = 0.0

func calibrate():
	sum = 0.0
	weight = 0.0
	remaining = CALIBRATION_TIME
	output = 0.0

# Only count samples with a plausible gravity vector. Missing sensors give
# Vector3.ZERO, which must not steer a player with a stored offset.
func sample(gravity: Vector3, settings: Dictionary, dt: float) -> float:
	var length := gravity.length_squared()
	has_sensor = gravity.is_finite() and length >= 4.0 and length <= 400.0
	if remaining > 0.0:
		remaining = maxf(0.0, remaining - dt)
		if has_sensor:
			sum += gravity.x * dt
			weight += dt
		if remaining == 0.0 and weight > CALIBRATION_TIME * 0.6:
			settings.neutral = clampf(sum / weight, -MAX_OFFSET, MAX_OFFSET)
		output = 0.0
		return output
	if not has_sensor or not settings.tilt:
		output = 0.0
		return output
	var x := gravity.x - float(settings.neutral)
	var sensitivity := lerpf(0.5, 1.5, settings.sensitivity)
	var strength := clampf((absf(x) - DEADZONE) * sensitivity / (FULL - DEADZONE), 0.0, 1.0)
	var target := signf(x) * strength * (-1.0 if settings.inverted else 1.0)
	# Exponential smoothing gives the same response regardless of sample rate.
	output = lerpf(output, target, 1.0 - exp(-dt * 19.0))
	if absf(output) < 0.003 and target == 0:
		output = 0.0
	return output
