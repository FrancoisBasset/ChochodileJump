extends SceneTree

# The same distribution of input errors is replayed from independent
# starts. High-altitude samples include every seed, not just survivors.
const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")
const STARTS := [0,150,500,1000,1500,3000,5000,10000,20000,50000]
const JUMPS := 8

func _initialize():
	var args := OS.get_cmdline_user_args()
	var reps := 500 if args.is_empty() else int(args[0])
	print("depart_m;essais;sauts;rattrapages;chutes;manques_pct;chutes_100;marge_mediane_px;marge_decile_px")
	for start in STARTS:
		_trial(start,reps)
	quit()

func _trial(start: int, reps: int):
	var jumps := 0
	var falls := 0
	var recovered := 0
	var margins := PackedFloat32Array()
	for k in reps:
		var r := Run.new(7463+k,960)
		Pilot.enter(r,start)
		var pilot := Pilot.new()
		pilot.prefer_right = k%3==0
		pilot.fallible = true
		pilot.tilt = k%2==0
		pilot.noise.seed = 9841+k
		for attempt in JUMPS:
			jumps += 1
			var initial := r.jumps
			var y := r.pos.y
			while not r.dead and initial==r.jumps:
				r.step(pilot.steer(r))
			if r.dead:
				falls += 1
				break
			if r.pos.y <= y:
				recovered += 1
			else:
				var p := r.last_landing
				margins.append(p.width*0.5+Rules.FOOT-absf(Rules.dx(p.x,r.pos.x)))
	margins.sort()
	var scale := 100.0/maxi(1,jumps)
	print("%d;%d;%d;%d;%d;%.2f;%.2f;%.2f;%.2f" % [
		start,reps,jumps,recovered,falls,(falls+recovered)*scale,falls*scale,
		margins[margins.size()>>1],margins[floori(margins.size()*0.1)]])
