extends SceneTree

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const Route = preload("res://scripts/route.gd")
const Pilot = preload("res://tests/pilot.gd")
const Paths = preload("res://tests/paths.gd")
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
	_actions()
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
			check(run.velocity.y > Rules.TAKEOFF, "Tremplin.")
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
	var start := run.pos.y
	for i in 54:
		run.step(0)
	check(absf(run.pos.y-start-855)<.1 and run.boost==0 and not run.eruption,"Éruption de 171 m.")
	check(run.land_here and run.land_here.kind!=Tile.MAGMA,"Réception indiquée.")
	run.take(Item.ROCKET)
	check(run.boost==0 and run.cooldown==3,"Pas de second vol juste à la coupure.")
	run = Run.new(3,960)
	run.take(Item.ROCKET)
	for i in 30:
		run.step(0)
	check(absf(run.pos.y-375.0)<.1 and run.boost==0,"Fusée de 75 m.")
	check(Rules.biome(0)==0 and Rules.biome(499)==0 and Rules.biome(500)==1 and Rules.biome(10000)==5,"Seuils de zone.")
	check(Rules.next_goal(499)==500 and Rules.next_goal(500)==1500 and Rules.next_goal(12999)==13000,"Prochain objectif.")

func _actions():
	var r := Run.new(1,960)
	r.charge = 2
	check(not r.shoot() and r.charge==2,"Aucune dépense à vide.")
	var p := r.route.platforms[2]
	p.locked = true
	p.item = Item.MAGNET
	p.item_pos.y = r.camera+r.height+2
	check(not r.shoot() and r.charge==2,"Aucune cible hors champ.")
	p.item_pos.y = r.pos.y+41
	check(not r.shoot() and r.charge==2,"Aucune cible sous le museau.")
	p.item_pos.y = p.y+52
	check(r.shoot() and r.charge==1 and not r.shoot(),"Coût et délai du tir.")
	for t in 9:
		r.step(-1)
	check(r.target==p and r.shot_pos!=r.shot_from and p.locked,"Projectile en vol.")
	for t in 12:
		r.step(-1)
	check(r.target==null and not p.locked and p.item==Item.MAGNET,"Bonus libéré.")
	r.pos = p.item_pos-Vector2(0,34)
	r._pickups(Rules.STEP)
	check(p.item==Item.EMPTY and r.magnet>0,"Bonus utilisable.")
	r = Run.new(1,960,0)
	for i in range(1,4):
		var pad := r.route.platforms[i]
		r.pos.x = pad.x
		r._land(pad)
	check(r.completed and r.combo==3 and r.charge==1 and r.progress==3,"Défi de précision et récompense.")
	r._land(r.route.platforms[3])
	check(r.combo==0 and r.centers==3 and r.charge==1,"Un seul centre par appui.")
	r = Run.new(1,960,2)
	r.take(Item.EMBER,8)
	r.peak = 501*Rules.UNIT
	r.step(0)
	check(r.progress==0 and r.embers==8,"Braises d’une zone.")
	r.take(Item.EMBER,10)
	check(r.completed and r.progress==10 and r.score==501,"Défi sans points artificiels.")
	r = Run.new(4,960,1)
	var pilot := Pilot.new()
	pilot.prefer_narrow = true
	for t in 1200:
		r.step(pilot.steer(r))
		if r.completed or r.dead:
			break
	check(r.completed and r.detours==2 and not r.dead,"Deux détours suivis jusqu’à leur jonction.")

func _generation():
	var types := {}
	var items := {}
	var count := [0,0,0,0,0,0,0]
	var special := count.duplicate()
	var pads := count.duplicate()
	var total_width := count.duplicate()
	var streak_max := count.duplicate()
	for seed_value in 100:
		var route := Route.new(seed_value)
		var prev := 0.0
		var last_fork := 0
		var pending := 0
		var index := 0
		var last_row := 0
		var consecutive := 0
		for batch in 126:
			var start := batch*600.0
			route.populate(start,start+1200)
			for p in route.platforms:
				# Lava is on the same row as a real pad. Count its type even
				# when the altitude was already included in the width sample.
				types[p.kind] = true
				items[p.item] = true
				if p.y<=prev or p.y>15000*Rules.UNIT:
					continue
				prev = p.y
				if not p.on_route:
					if p.kind!=Tile.MAGMA:
						check(p.item!=Item.EMPTY and p.leg>0 and p.fork==pending,"Chaque détour rapporte.")
						pads[Rules.band(int(p.y/Rules.UNIT))] += 1
					continue
				var band := Rules.band(int(p.y/Rules.UNIT))
				var minimum: float = [134,122,110,100,92,84,78][band]
				count[band] += 1
				total_width[band] += p.width
				check(p.width>=minimum and p.width<=Rules.WIDTHS[band],"Largeur hors plage.")
				check(p.kind!=Tile.MAGMA,"Magma sur le chemin principal.")
				if p.kind!=Tile.GRASS:
					special[band] += 1
					consecutive += 1
					streak_max[band] = maxi(streak_max[band],consecutive)
					check(consecutive<=4,"Appui de récupération absent.")
				else:
					consecutive = 0
				index += 1
				if p.fork and not pending:
					var gap := index-last_row
					check((index==6 if not last_fork else gap>=4 and gap<=7),"Intervalle des bifurcations.")
					last_row = index
					last_fork = p.fork
					pending = p.fork
				if p.join:
					check(p.join==pending and p.kind==Tile.GRASS and index-last_row in [2,3],"Jonction stable après deux ou trois étages.")
					pending = 0
		check(route.created<=36,"Allocation non bornée.")
	check(types.size()==7 and items.size()==6,"Distribution des plateformes et bonus.")
	for i in 7:
		var share: float = float(special[i])/count[i]
		var expected: float = Rules.TECHNICAL[i]
		check(absf(share-expected)<.025 if i<6 else share>=.55 and share<=.60,"Densité technique au palier %d" % i)
		print("Dès %d m, %d appuis, %.2f de largeur moyenne, %.2f %% techniques, série max. %d, %d appuis facultatifs." % [Rules.BANDS[i],count[i],float(total_width[i])/count[i],share*100,streak_max[i],pads[i]])

func _marathon():
	var frames := 0
	var jumps := 0
	var joins := [0,0]
	var worst := INF
	var seam := 0
	var pool := 0
	for seed_value in 100:
		var islands := PackedVector2Array()
		for narrow in [false,true]:
			var tilt: bool = seed_value%2==int(narrow)
			var r := Paths.play(seed_value,narrow,tilt)
			if narrow:
				check(islands==r.reunions,"Jonctions différentes sur la graine %d" % seed_value)
			else:
				islands = r.reunions
			if not r.passed:
				Paths.play(seed_value,narrow,tilt,true)
			check(r.passed,"Parcours %d bloqué, détour %s, inclinaison %s." % [seed_value,narrow,tilt])
			frames += r.frames
			jumps += r.jumps
			joins[int(narrow)] += r.joins
			seam += r.seam
			pool = maxi(pool,r.pool)
			worst = minf(worst,r.margin)
		if seed_value%20==19:
			print("Deux voies parcourues sur %d graines." % (seed_value+1))
	check(seam>0,"Le test doit couvrir les traversées d’écran.")
	print("200 parcours, %d pas, %d rebonds, jonctions %s, %d traversées, marge minimale %.2f, pool max. %d." % [frames,jumps,joins,seam,worst,pool])

func _profile():
	var path := "user://test-profil.cfg"
	var profile := Profile.new(path)
	profile.data.best = 3571
	profile.data.music = 0.0
	profile.data.tilt = true
	profile.save()
	var loaded := Profile.new(path)
	check(loaded.data == profile.data,"Sauvegarde du profil.")
	var older := ConfigFile.new()
	older.set_value("format","version",2)
	older.set_value("profil","tilt",false)
	older.set_value("profil","best",8534)
	older.set_value("profil","games",27)
	older.save(path)
	loaded = Profile.new(path)
	check(loaded.data.best==8534 and not loaded.data.tilt and loaded.data.games==27,"Conserver le profil 1.1.")
	check(loaded.data.trail==0 and loaded.data.completed==0,"Champs du profil 1.2.")
	older.set_value("profil","trail",57)
	older.set_value("profil","completed",2)
	older.save(path)
	check(Profile.new(path).data.trail==2,"Rejet d’une couleur inconnue ou verrouillée.")
	DirAccess.remove_absolute(path)
