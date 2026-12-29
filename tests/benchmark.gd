extends SceneTree

# Copy this file and pilot.gd into a clean worktree of either release.
# All starting bands are independent so the upper bands do not contain
# only survivors. This benchmark measures a deliberately imprecise pilot.
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")
const STARTS := [0,150,500,1500,3000,5000,10000,12000,15000]
const RESTARTS := [0,170,545,1560,3090,5950,10080,12080]
var reps := 300

func _initialize():
	if not OS.get_cmdline_user_args().is_empty():
		reps = int(OS.get_cmdline_user_args()[0])
	print("version;band;attempts;jumps;falls;falls_100;margin_p50;margin_p10;flight_pct;choices_100;rewarding_100;stalled;seconds")
	for i in RESTARTS.size():
		_band(i)
	quit()

func _band(i: int):
	var jumps := 0
	var falls := 0
	var flying := 0
	var ticks := 0
	var choices := 0
	var rewarding := 0
	var margins := PackedFloat32Array()
	var stalled := 0
	for k in reps:
		var r := Run.new(7463+k,960)
		Pilot.enter(r,RESTARTS[i])
		var pilot := Pilot.new()
		pilot.prefer_narrow = k%3==0
		pilot.fallible = true
		pilot.tilt = k%2==0
		pilot.noise.seed = 9841+k
		var highest := r.peak
		var since_gain := 0
		var launched := -1
		while r.score<STARTS[i+1] and not r.dead and r.jumps<45 and r.time<55:
			var before := r.jumps
			if before!=launched:
				jumps += 1
				launched = before
			if r.charge>=Rules.CHARGE:
				r.ignite()
			if r.boost>0:
				flying += 1
			var steer := pilot.steer(r)
			r.step(steer)
			ticks += 1
			if r.jumps!=before:
				for p in r.route.platforms:
					if is_equal_approx(p.y,r.pos.y):
						var margin := p.width*.5+Rules.FOOT-absf(Rules.dx(p.x,r.pos.x))
						if margin>=0:
							margins.append(margin)
							break
				if r.peak>highest+30:
					highest = r.peak
					since_gain = 0
				else:
					since_gain += 1
					if since_gain>=5:
						stalled += 1
						break
		choices += pilot.choices
		rewarding += pilot.rewarding
		falls += int(r.dead)
	margins.sort()
	var scale := 100.0/maxi(1,jumps)
	print("%s;%d-%d;%d;%d;%d;%.3f;%.2f;%.2f;%.2f;%.2f;%.2f;%d;%.1f" % [
		ProjectSettings.get_setting("application/config/version"),STARTS[i],STARTS[i+1],reps,
		jumps,falls,falls*scale,margins[margins.size()>>1],margins[floori(margins.size()*.1)],
		100.0*flying/maxi(1,ticks),choices*scale,rewarding*scale,stalled,ticks*Rules.STEP])
