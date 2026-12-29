extends RefCounted

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Pilot = preload("res://tests/pilot.gd")
const Tile = Rules.Tile
const Item = Rules.Item

static func play(seed_value: int, narrow: bool, tilt: bool, verbose := false) -> Dictionary:
	var run := Run.new(seed_value,960 if seed_value%2 else 1200)
	var pilot := Pilot.new()
	pilot.prefer_narrow = narrow
	pilot.tilt = tilt
	pilot.latency = 9
	var frames := 0
	var last := -1
	var joins := 0
	var reunions := PackedVector2Array()
	var steps := 0
	var previous_y := -1.0
	var misses := 0
	var seam := 0
	var worst := 999.0
	var log: Array[String] = []
	while not run.dead and frames<38000:
		if last!=run.jumps:
			if last>=0:
				var p := run.last_landing
				# Assess coverage only after a landing. The pilot has no access to
				# the generator's route, branch counters or future motion.
				if p.join:
					joins += 1
					reunions.append(Vector2(p.x,p.y))
				if p.leg:
					steps += 1
				if p != pilot.target or p.y<=previous_y or not narrow and p.leg!=0:
					misses += 1
				if p.fork and p.leg==0 and narrow:
					misses += 1
				var distance := absf(Rules.dx(p.x,run.pos.x))
				worst = minf(worst,p.width*.5+Rules.FOOT-distance)
				if verbose:
					log.append("%d %dm y%.0f x%.0f at %.0f aim %.0f k%d leg%d fork%d join%d slide%.2f" % [run.jumps,run.score,p.y,p.x,run.pos.x,pilot.target.y if pilot.target else 0.0,p.kind,p.leg,p.fork,p.join,run.slide])
					if log.size()>8:
						log.pop_front()
				if misses or (p.join and p.y>=15000*Rules.UNIT):
					break
			previous_y = run.pos.y
			last = run.jumps
			# No rockets, shield, flames, magnet or fireball for either path.
			for p in run.route.platforms:
				p.item = Item.EMPTY
		var steer := pilot.steer(run)
		var prev_x := run.pos.x
		run.step(steer)
		if absf(run.pos.x-prev_x)>270:
			seam += 1
		frames += 1
	var passed := not reunions.is_empty() and reunions[-1].y>=15000*Rules.UNIT and not run.dead and not misses and joins>=70 and (run.detours==joins if narrow else steps==0) and run.route.created<=36
	if verbose or not passed:
		print("seed=%d narrow=%s tilt=%s alt=%d jump=%d joins=%d detours=%d wrong=%d at=%s target=%s" % [seed_value,narrow,tilt,run.score,run.jumps,joins,run.detours,misses,run.pos,Vector2(pilot.target.x,pilot.target.y) if pilot.target else Vector2.ZERO])
		for item in log:
			print(item)
	return {"passed":passed,"reunions":reunions,"frames":frames,"jumps":run.jumps,"joins":joins,"steps":steps,"seam":seam,"pool":run.route.created,"margin":worst}
