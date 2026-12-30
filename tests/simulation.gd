extends SceneTree

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Route = preload("res://scripts/route.gd")
const Paths = preload("res://tests/paths.gd")
const Profile = preload("res://scripts/profile.gd")
const Tile = Rules.Tile
var checks := 0
var failures := 0

func check(condition: bool, message: String):
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _initialize():
	_physics()
	_surfaces()
	_generation()
	_profile()
	var args := OS.get_cmdline_user_args()
	_marathon(int(args[0]) if args.size()>0 else 100,int(args[1]) if args.size()>1 else 15000)
	print("Simulation, %d contrôles, %d échecs." % [checks,failures])
	quit(1 if failures else 0)

func _physics():
	var run := Run.new(372,960)
	for i in 315:
		run.step(0)
	check(run.jumps>=5 and run.score==0 and is_equal_approx(run.pos.x,270),"Attendre au départ sans progresser")
	check(absf(run.peak-Rules.TAKEOFF*Rules.TAKEOFF/(2*Rules.GRAVITY))<0.05,"Hauteur du saut")
	check(Rules.biome(0)==0 and Rules.biome(499)==0 and Rules.biome(500)==1 and Rules.biome(50000)==5,"Décors")
	check(Rules.dx(532,6)==14 and Rules.dx(6,532)==-14,"Distance au bord")
	for side in [-1,1]:
		var across := Run.new(42,960)
		across.pos.x = 1 if side<0 else 539
		across.velocity.x = side*Rules.SPEED
		across.step(side)
		check(across.pos.x>530 if side<0 else across.pos.x<10,"Traverser un bord")
		var landing := Run.new(42,960)
		landing.pos = Vector2(539 if side<0 else 1,124)
		landing.velocity = Vector2(0,-390)
		var p := landing.route.platforms[1]
		p.kind = Tile.GRASS
		p.x = 24 if side<0 else 516
		p.width = 48
		p.y = 121
		landing.step(0)
		check(landing.last_landing==p and landing.velocity.y==Rules.TAKEOFF,"Rebond à cheval sur le bord")
	var fall := Run.new(79,960)
	fall.pos = Vector2(21,48)
	fall.velocity.y = -520
	for i in 90:
		fall.step(0)
	check(fall.dead and fall.jumps==0,"Chute sans appui")
	var frozen := [fall.pos,fall.score,fall.jumps,fall.time]
	fall.step(1)
	check(frozen==[fall.pos,fall.score,fall.jumps,fall.time],"Score figé après la chute")

func _surfaces():
	for kind in Tile.values():
		var run := Run.new(43,960)
		var p := run.route.platforms[1]
		p.reset(270,131,85,kind)
		if kind == Tile.WOOD:
			p.rate = 2.4
			p.amplitude = 26
		for i in 17:
			run.step(0)
		check(run.jumps==0 and run.pos.y>p.y and not p.broken,"Traverser par le dessous")
		if kind == Tile.CLOUD:
			check(p.remaining>0 and p.remaining<Route.Platform.LIFETIME,"Le nuage commence à se dissiper")
		for i in 36:
			run.step(0)
			if run.jumps:
				break
		check(run.last_landing==p and run.velocity.y==Rules.TAKEOFF and run.pos.y==p.y,"Même rebond sur chaque surface")
		if kind == Tile.WOOD:
			check(absf(p.x-p.origin)>19.0,"Le radeau se déplace")
		if kind == Tile.CRACKED:
			check(p.broken and run.route.platforms[0].broken,"La roche se brise et le bas se dérobe")
		if kind == Tile.ICE:
			run.velocity.x = 300
			for i in 7:
				run.step(0)
			check(run.velocity.x>200 and run.slide>0,"Inertie au décollage sur la glace")
		for i in 29:
			run.step(0)
		check(p.broken==(kind==Tile.CRACKED or kind==Tile.CLOUD),"Durée de vie des surfaces")
		check(run.slide==0 and run.squash==0,"Fin de la glissade et de la compression")
	var missed := Run.new(2,960)
	var cloud := missed.route.platforms[1]
	cloud.reset(397,135,80,Tile.CLOUD)
	for i in 60:
		missed.step(0)
	check(missed.jumps==1 and not cloud.broken and cloud.remaining<0.0,"Le nuage manqué revient après un rebond plus bas")
	var offscreen := Run.new(2,960)
	offscreen.camera = 20
	offscreen.pos.y = 2
	offscreen.velocity.y = -500
	offscreen.step(0)
	check(not offscreen.jumps,"Aucun rebond invisible")

func _generation():
	var paths := {}
	for seed_value in 100:
		var map := Route.new(seed_value)
		var second := Route.new(seed_value)
		map.populate(-110,1850)
		second.populate(-110,850)
		second.populate(-110,1850)
		check(map.platforms.size()==second.platforms.size(),"Densité indépendante du défilement")
		var key := ""
		var seen := {}
		for i in map.platforms.size():
			var p := map.platforms[i]
			var other := second.platforms[i]
			check(p.x==other.x and p.y==other.y and p.width==other.width and p.kind==other.kind,"Graine reproductible")
			key += "%d/" % roundi(p.x)
			if p.kind!=Tile.GRASS and not p.kind in seen:
				var entry: int = Route.INTRO[Route.TYPES.find(p.kind)]
				check(p.y/Rules.UNIT>=entry and p.y/Rules.UNIT<entry+38,"Introduction progressive")
				seen[p.kind] = true
		check(seen.size()>=3,"Surfaces variées avant 400 m")
		paths[key] = true
	check(paths.size()==100,"Cartes distinctes")
	check(Rules.difficulty(1000000)>Rules.difficulty(100000) and Rules.difficulty(100000)>Rules.difficulty(15000),"Pas de dernier palier")

func _marathon(count: int, metres: int):
	var frames := 0
	var jumps := 0
	var worst := INF
	var seam := 0
	var pool := 0
	for seed_value in range(1,count+1):
		for tilt in [false,true]:
			var r := Paths.play(seed_value,tilt,metres)
			if not r.passed:
				Paths.play(seed_value,tilt,metres,true)
			check(r.passed,"Parcours %d bloqué, inclinaison %s." % [seed_value,tilt])
			frames += r.frames
			jumps += r.jumps
			seam += r.seam
			pool = maxi(pool,r.pool)
			worst = minf(worst,r.margin)
		if seed_value%20==0:
			print("Deux commandes sur %d cartes." % seed_value)
	check(seam>0,"Traversées d’écran")
	print("%d parcours à %d m, %d pas, %d rebonds, %d traversées, marge minimale %.2f, pool max. %d." % [count*2,metres,frames,jumps,seam,worst,pool])

func _profile():
	var path := "user://test-profil.cfg"
	DirAccess.remove_absolute(path)
	var profile := Profile.new(path)
	profile.data.best = 3571
	profile.data.music = 0.0
	profile.save()
	var loaded := Profile.new(path)
	check(loaded.data==profile.data,"Sauvegarde du profil")
	for version in [2,3]:
		var older := ConfigFile.new()
		older.set_value("format","version",version)
		for pair in [["tilt",false],["best",8534],["games",27],["jumps",34],["neutral",-1.27],["embers",43],["completed",2],["trail",1],["best_combo",12]]:
			older.set_value("profil",pair[0],pair[1])
		older.save(path)
		loaded = Profile.new(path)
		check(loaded.data.best==8534 and not loaded.data.tilt and loaded.data.games==27 and loaded.data.jumps==34 and loaded.data.neutral==-1.27,"Conserver record et préférences")
		var migrated := ConfigFile.new()
		migrated.load(path)
		check(migrated.get_value("format","version")==Profile.VERSION,"Migration du profil")
		for obsolete in ["embers","completed","trail","best_combo"]:
			check(not loaded.data.has(obsolete) and not migrated.has_section_key("profil",obsolete),"Ancienne donnée retirée")
	DirAccess.remove_absolute(path)
