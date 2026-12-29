extends SceneTree

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")

func _initialize():
	var fails := 0
	var n := 0
	for k in 180:
		for m in [0,320,680,1690,3500,5640,10045,12500,14980]:
			for eruption in [false,true]:
				n += 1
				if not _trial(k,m,eruption):
					fails += 1
					if fails<10:
						push_error("Échec du vol %d à %d m, éruption %s" % [k,m,eruption])
	print("Sorties de vol avec 150 ms de réaction, %d essais, %d échecs." % [n,fails])
	quit(1 if fails else 0)

func _trial(k: int, m: int, eruption: bool) -> bool:
	var r := Run.new(k,960)
	Pilot.enter(r,m)
	var pilot := Pilot.new()
	pilot.tilt = k%2==0
	var stick := k%3-1.0
	if eruption:
		r.charge = 8
		r.ignite()
	else:
		r.take(Rules.Item.ROCKET)
	var start := r.pos.y
	while r.boost>0:
		for p in r.route.platforms:
			p.item = 0
		r.step(stick)
	var target := r.land_here
	var thrust := (r.pos.y-start)/Rules.UNIT
	if not target or absf(thrust-(171.0 if eruption else 75.0))>.12:
		return false
	pilot.previous = r.jumps
	pilot.target = target
	pilot.lag = 9
	for f in 100:
		for p in r.route.platforms:
			p.item = 0
		r.step(pilot.steer(r))
		if r.dead or r.jumps:
			break
	return not r.dead and r.last_landing==target and r.land_here==null and r.cooldown==2
