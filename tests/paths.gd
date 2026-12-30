extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")

static func play(seed_value: int, tilt: bool, metres: int, verbose := false) -> Dictionary:
	var run := Run.new(seed_value,960 if seed_value%2 else 1200)
	var pilot := Pilot.new()
	pilot.prefer_right = tilt
	pilot.tilt = tilt
	var frames := 0
	var seam := 0
	var worst := 999.0
	var history: Array[String] = []
	var reached := false
	var bad_jump := false
	while not run.dead and frames < 500 + metres*3:
		var old_x := run.pos.x
		var jumps := run.jumps
		run.step(pilot.steer(run))
		if absf(run.pos.x-old_x)>270:
			seam += 1
		frames += 1
		if run.jumps != jumps:
			var p := run.last_landing
			bad_jump = p != pilot.target
			var distance := absf(Rules.dx(p.x,run.pos.x))
			worst = minf(worst,p.width*0.5+Rules.FOOT-distance)
			if verbose:
				history.append("%d %dm y%.0f x%.0f actual %.0f v%.0f k%d aim%s" % [run.jumps,run.score,p.y,p.x,run.pos.x,run.velocity.x,p.kind,Vector2(pilot.target.x,pilot.target.y) if pilot.target else Vector2.ZERO])
				if history.size()>6:
					history.pop_front()
			reached = run.score >= metres
			if bad_jump or reached:
				break
	var passed := reached and not run.dead and not bad_jump and run.route.created <= 24
	if not passed:
		print("seed=%d tilt=%s alt=%d jump=%d pos=%s target=%s" % [seed_value,tilt,run.score,run.jumps,run.pos,Vector2(pilot.target.x,pilot.target.y) if pilot.target else Vector2.ZERO])
		for item in history:
			print(item)
	return {"passed":passed,"frames":frames,"jumps":run.jumps,"seam":seam,"pool":run.route.created,"margin":worst}
