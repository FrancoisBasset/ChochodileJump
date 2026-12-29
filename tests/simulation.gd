extends SceneTree

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Route = preload("res://scripts/route.gd")
const Profile = preload("res://scripts/profile.gd")
const Item = Rules.Item
const Tile = Rules.Tile
var checks := 0
var failures := 0

func check(condition: bool, message: String):
	checks += 1
	if not condition:
		failures += 1
		if failures < 10:
			push_error(message)

func _initialize():
	_physics()
	_items()
	_generation()
	_marathon()
	_profile()
	print("Vérifications : %d, échecs : %d" % [checks,failures])
	quit(1 if failures else 0)

func _physics():
	var run := Run.new(130,960)
	for i in 60:
		run.step(0)
	check(run.jumps == 1, "Le saut doit se relancer automatiquement.")
	check(absf(run.peak - Rules.TAKEOFF**2 / (2 * Rules.GRAVITY)) < 0.1, "Sommet du saut.")
	run.pos = Vector2(539,100)
	run.velocity.x = 300
	run.step(1)
	check(run.pos.x < 10, "Passage à droite.")
	run.velocity.x = -300
	run.step(-1)
	check(run.pos.x > 532, "Passage à gauche.")
	for kind in 7:
		run = Run.new(100+kind,960)
		var p := run.route.platforms[1]
		p.kind = kind
		run.pos = Vector2(p.x,p.y-2.0)
		run.velocity.y = 370
		run.step(0)
		check(run.pos.y > p.y and run.jumps == 0, "Traversée de bas en haut.")
		run.pos = Vector2(p.x,p.y+2.0)
		run.velocity.y = -970
		run.step(0)
		if kind == Tile.MAGMA:
			check(run.dead, "Le magma doit terminer la partie.")
			continue
		check(run.velocity.y > 0 and run.jumps == 1 and run.pos.y == p.y,"Collision continue.")
		if kind in [Tile.CRACKED,Tile.CLOUD]:
			check(p.broken, "Plateforme consommée.")
			p.advance(0.5, 1)
			check(p.fade == 0, "Disparition progressive.")
		elif kind == Tile.ICE:
			check(run.slide > 0,"Glissade.")
		elif kind == Tile.WOOD:
			check(p.x != p.origin, "Déplacement du bois.")
		elif kind == Tile.VOLCANO:
			check(run.velocity.y > 1400, "Tremplin.")
	run = Run.new(0,960)
	run.pos.y = run.camera - 72
	run.velocity.y = -900
	run.step(0)
	var pos := run.pos
	run.step(1)
	check(run.dead and run.pos == pos,"Chute sans reprise involontaire.")

func _items():
	var run := Run.new(44,1100)
	var p := run.route.platforms[1]
	run.take(Item.SHIELD)
	p.kind = Tile.MAGMA
	run._land(p)
	check(not run.shield and not run.dead, "Bouclier à usage unique.")
	run.take(Item.FLAME)
	p.kind = Tile.GRASS
	run._land(p)
	check(run.velocity.y > Rules.TAKEOFF, "Saut amélioré.")
	run.take(Item.MAGNET)
	p.item = Item.EMBER
	p.item_pos = run.pos + Vector2(152,36)
	for n in 10:
		run._pickups(Rules.STEP)
	check(run.embers == 1 and p.item == Item.EMPTY,"Attraction et collecte unique.")
	check(not run.ignite(),"Éruption prématurée.")
	for i in 9:
		run.take(Item.EMBER)
	check(run.charge == Rules.CHARGE and run.embers == 10,"Plafond de charge.")
	check(run.ignite() and not run.ignite() and run.charge == 0, "Activation unique.")
	for i in 14:
		run.take(Item.EMBER)
	check(run.charge == 0 and run.embers == 24, "Pas de recharge infinie en éruption.")
	for i in 143:
		run.step(0)
	check(run.peak > 3400 and run.boost <= 0 and not run.dead and not run.eruption,"Durée de l'éruption.")
	run.take(Item.ROCKET)
	var start := run.peak
	for i in 101:
		run.step(0)
	check(run.peak - start > 1630 and run.boost <= 0, "Durée du vol.")
	check(Rules.biome(0) == 0 and Rules.biome(499) == 0 and Rules.biome(500) == 1 and Rules.biome(10000) == 5, "Seuils de zone.")

func _generation():
	var types := {}
	var items := {}
	for seed_value in 100:
		var route := Route.new(seed_value)
		for step in 300:
			var start := step*234.0
			route.populate(start, start+1200)
			var last: Route.Platform
			for p in route.platforms:
				types[p.kind] = true
				items[p.item] = true
				if not p.on_route:
					continue
				check(p.kind in [Tile.GRASS, Tile.ICE], "Chemin indispensable instable.")
				if last:
					var v := Rules.TAKEOFF
					var g := Rules.GRAVITY
					var duration := (v + sqrt(v*v - 2*g*(p.y-last.y))) / g
					var travel := Rules.SPEED * (duration - Rules.SPEED / Rules.ACCEL)
					check(p.y > last.y and absf(p.x-last.x) < travel,"Saut impossible sur la graine %d" % seed_value)
				last = p
		check(route.created <= 36,"Allocation non bornée.")
	check(types.size() == 7 and items.size() == 6,"Distribution des plateformes et bonus.")

# Play using only the actual left/right/release inputs. Remove optional
# pickups to demonstrate that progression never requires a power-up.
func _marathon():
	var frames := 0
	for seed_value in [1, 21, 94, 1729, 46813]:
		var run := Run.new(seed_value, 960 if seed_value % 2 else 1200)
		var target := run.route.platforms[1]
		var count := 0
		while not run.dead and run.jumps < 600 and count < 40000:
			if run.jumps != count:
				count = run.jumps
				for p in run.route.platforms:
					if p.on_route and p.y > run.pos.y:
						target = p
						break
			for p in run.route.platforms:
				if p.item > Item.EMBER:
					p.item = Item.EMPTY
			var dx := target.x - run.pos.x
			var vx := run.velocity.x
			var braking := vx * absf(vx) / (2 * Rules.ACCEL)
			var steer := signf(dx - braking) if absf(dx - braking) > 5.0 else 0.0
			run.step(steer)
			frames += 1
			if run.time > 600:
				break
		check(run.jumps == 600 and run.score > 10000 and run.biome == 5, "Parcours %d bloqué après %d rebonds, %d m." % [seed_value,run.jumps,run.score])
		check(run.route.created <= 36, "Trop de plateformes.")
		print("Graine %d, %d m, %d rebonds, %d plateformes allouées." % [seed_value, run.score,run.jumps,run.route.created])
	print("Simulation au pas fixe, %d images." % frames)

func _profile():
	var path := "user://test-profil.cfg"
	var profile := Profile.new(path)
	profile.data.best = 3571
	profile.data.music = 0.0
	profile.data.tilt = true
	profile.save()
	var loaded := Profile.new(path)
	check(loaded.data == profile.data,"Sauvegarde du profil.")
	DirAccess.remove_absolute(path)
