extends SceneTree

const Route = preload("res://scripts/route.gd")
const Rules = preload("res://resources/rules.gd")
const Tile = Rules.Tile
const EDGES := [0,150,500,1000,1500,3000,5000,10000,20000,50000,100000]
var rows: Array[Dictionary] = []
var failures := 0
var checks := 0

func check(ok: bool, label: String):
	checks += 1
	if not ok:
		if failures < 10:
			push_error(label)
		failures += 1

func _initialize():
	var args := OS.get_cmdline_user_args()
	var count := 100 if args.is_empty() else int(args[0])
	for i in EDGES.size()-1:
		rows.append({"count":0,"width":0.0,"dx":0.0,"dy":0.0,"special":0,"extra":0,"wraps":0,"time":0.0})
	for j in count:
		_scan(7431+j)
	print("altitude_m;etages;largeur_px;ecart_horizontal_px;ecart_vertical_px;plateformes_1000px;speciales_pct;doubles_pct;bords_pct;vol_ms")
	var last := {}
	for i in rows.size():
		var s := rows[i]
		var n := float(s.count)
		var density: float = 1000.0*(n+s.extra)/s.dy
		print("%d-%d;%d;%.2f;%.2f;%.2f;%.3f;%.2f;%.2f;%.2f;%.1f" % [
			EDGES[i],EDGES[i+1],s.count,s.width/n,s.dx/n,s.dy/n,density,
			s.special*100.0/n,s.extra*100.0/n,s.wraps*100.0/n,1000*s.time/n])
		if not last.is_empty():
			check(s.width/n < last.width/last.count,"Largeur décroissante")
			check(s.dx/n > last.dx/last.count,"Écart horizontal croissant")
			check(s.dy/n > last.dy/last.count,"Hauteur croissante")
			check(density < 1000.0*(last.count+last.extra)/last.dy,"Densité décroissante")
			check(s.special/n > float(last.special)/last.count,"Davantage de surfaces techniques")
		last = s
	print("Géométrie sur %d cartes, %d contrôles, %d échecs." % [count,checks,failures])
	quit(1 if failures else 0)

func _scan(seed_value: int):
	var r := Route.new(seed_value)
	var band := 0
	while true:
		var old := r.platforms[-1]
		var size := r.platforms.size()
		r._row()
		var p := r.platforms[-1]
		var m := p.y/Rules.UNIT
		if m >= EDGES[band+1]:
			band += 1
			if band == rows.size():
				return
		var gap := p.y-old.y
		var dx := absf(Rules.dx(old.origin,p.origin))
		var s := rows[band]
		s.count += 1
		s.width += p.width
		s.dx += dx
		s.dy += gap
		s.time += Rules.airtime(gap)
		s.special += int(p.kind!=Tile.GRASS)
		s.wraps += int(absf(p.origin-old.origin)>Rules.WIDTH*0.5)
		check(gap < Rules.APEX and gap*2 > Rules.APEX, "Saut hors limites")
		_geometry(p)
		_leg(old,p)
		if r.platforms.size() == size+2:
			var extra := r.platforms[-2]
			s.extra += 1
			_geometry(extra)
			_leg(r.platforms[-4],extra)
			_leg(extra,p)
			check(extra.y==old.y and absf(Rules.dx(old.x,extra.x))>(old.width+extra.width)*0.5,"Chevauchement")
		# Retain the same history the generator sees in a normal viewport.
		while r.platforms.size() > 18:
			r.pool.append(r.platforms.pop_front())

func _geometry(p: Route.Platform):
	check(p.width >= 40 and p.width < 160,"Largeur injouable")
	check(p.width*0.5+p.amplitude <= minf(p.origin,Rules.WIDTH-p.origin),"Île coupée")
	check(p.kind == Tile.WOOD or p.amplitude==0.0,"Mouvement parasite")
	if p.kind == Tile.WOOD:
		check(p.rate>0 and p.amplitude>0,"Radeau immobile")

func _leg(a: Route.Platform, b: Route.Platform):
	var span := absf(Rules.dx(a.origin,b.origin))+a.amplitude+b.amplitude
	var radius := Rules.reach(b.y-a.y,b.width,a.kind==Tile.ICE)
	check(span <= radius+0.001,"Saut impossible en phase défavorable")
	check(a.kind!=Tile.WOOD or b.kind!=Tile.WOOD,"Deux radeaux à la suite")
	if b.kind == Tile.CLOUD:
		var window := 2.0*(Rules.airtime(b.y-a.y)-Rules.TAKEOFF/Rules.GRAVITY)
		check(window+Rules.STEP < Route.Platform.LIFETIME,"Le nuage s'évapore trop tôt")
