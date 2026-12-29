extends "res://scripts/art.gd"

const ORANGE := Color("fb7e29")
const SHADOW := Color("24234a65")
const AQUA := Color("62e8dd")
const SURFACE := Color("fff9e9")
const DIM := Color("564971")
const SHADE := Color("1020499e")

func _draw():
	game.buttons.clear()
	match game.screen:
		"home": _home()
		"play": _play()
		_:
			draw_rect(Rect2(-1200,0,2940,game.h), Color(SHADE,SHADE.a * smoothstep(0,.15,game.elapsed)))
			var mid: float = (game.h + game.inset - game.bottom) / 2.0 + 34.0 * (1.0-smoothstep(0,0.18,game.elapsed))
			match game.screen:
				"pause": _pause(mid)
				"over": _over(mid)
				"stats": _stats(mid)
				"settings": _settings(mid)
				"credits": _credits(mid)
				"guide": _guide(mid)

func _register(action: String, area: Rect2) -> float:
	game.buttons[action] = area
	return 5.0 if action in game.held.values() else 0.0

func _pill(x: float, y: float, w: float, h: float, base: Color, rim: Color, down := 0.0):
	var corner := int(minf(h*.49,44))
	var r := Rect2(x-w/2,y-h/2,w,h)
	var face := Rect2(r.position+Vector2(0,down),r.size)
	box(Rect2(r.position+Vector2(0,12),r.size),SHADOW,corner)
	box(Rect2(r.position+Vector2(0,7),r.size),rim,corner,4)
	box(face,base,corner,4)
	var top := Color("fff689") if base==GOLD else base.lightened(.42)
	var foot := Color("ffb019") if base==GOLD else base.darkened(.049)
	gradient_box(face.grow(-5),top,foot,corner-5)
	draw_arc(face.position+Vector2.ONE*corner,corner-9,PI*1.12,PI*1.40,16,Color("ffffffbe"),4.3,true)
	draw_line(face.position+Vector2(corner,9),face.position+Vector2(w-corner,9),Color("ffffff92"),3,true)

func _button(action: String, title: String, y: float, w := 342.0, primary := false, x := 270.0):
	var h := 82.0 if primary else 62.0
	var down := _register(action,Rect2(x - w/2,y - h/2,w,h + 7))
	_pill(x,y,w,h,GOLD if primary else SURFACE, ORANGE if primary else Color("daa072"), down)
	var cy := y + down
	if primary:
		var sz := 44 if title.length() <= 7 else 36
		var text_width := LABEL.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		var start := x - (text_width + 44) / 2
		_triangle(Vector2(start + 14,cy),19,INK)
		_triangle(Vector2(start + 12,cy),11,WHITE)
		words(title,x+22,cy,sz,INK)
	else:
		words(title,x,cy,27,INK)

func _triangle(center: Vector2, radius: float, color: Color):
	draw_colored_polygon(PackedVector2Array([center+Vector2(-0.74,-1)*radius,center+Vector2(1,0)*radius,center+Vector2(-0.74,1)*radius]),color)

func _symbol(id: String, p: Vector2, color: Color):
	match id:
		"stats":
			for i in 3:
				var tall: int = [18,31,24][i]
				box(Rect2(p.x-17 + i*12,p.y+15-tall,10,tall), color, 3)
		"settings":
			for i in 8:
				draw_set_transform(p,PI * i/4)
				draw_rect(Rect2(-4,-19,8,7),color)
			draw_set_transform(Vector2.ZERO)
			draw_arc(p,10.5,0,TAU,32,color,8,true)
		"credits":
			draw_circle(p,17,color)
			draw_circle(p+Vector2(0,-8),3.2,WHITE)
			box(Rect2(p.x-3,p.y-2,6,13),WHITE,2)
		"pause":
			for off in [-10,2]:
				box(Rect2(p.x+off,p.y-12,8,24),color,3)
		"guide":
			words("?",p.x,p.y,34,color)

func _small_button(id: String, title: String, x: float, y: float):
	var down := _register(id,Rect2(x-57,y-38,114,118))
	_pill(x,y,74,70,Color("fffbf3"),Color("e88f4e"),down)
	_symbol(id,Vector2(x,y+down),Color("304d87"))
	words(title,x,y+63,21,WHITE,6)

func _logo_line(s: String, y: float, size: int, rise: float, color: Color, bevel: Color):
	var widths := []
	var length := 0.0
	for letter in s:
		var w := LABEL.get_string_size(letter,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x + 1
		widths.append(w)
		length += w
	var factor := minf(1,458.0/length)
	for layer in 5:
		var cursor := -length * 0.5
		for i in s.length():
			var xx: float = cursor + widths[i] * 0.5
			var ratio := 2.0 * xx / length
			var yy := y + rise * ratio * ratio
			var extra: int = [9,8,1,4,0][layer]
			var edge: int = [22,16,14,0,0][layer]
			var fill: Color = [PAPER,INK,INK,bevel,color][layer]
			draw_set_transform(Vector2(270+xx*factor,yy+extra),ratio*0.15,Vector2(factor,1))
			words(s[i],0,0,size,fill,edge,fill)
			cursor += widths[i]
	draw_set_transform(Vector2.ZERO)

func _home():
	var t: float = game.clock
	var top: float = game.inset
	var usable: float = game.h - top - game.bottom
	var title_y := top + usable * 0.103
	var ground: float = game.home_ground()
	var play_y := top + usable * 0.748
	var nav_y := top + usable * 0.873
	var jump := fposmod(t*0.59+0.013,1.0)
	var phase := clampf((jump-0.048)/0.67,0.0,1.0)
	var lift := phase*4*(1.0-phase)
	var scale_y := 1.0+0.022*sin(t*5.4)
	if phase>0 and phase<1:
		scale_y = 1.0+0.032*absf(phase*2.0-1.0)
	var pose := 0
	if jump<.05 or (jump>=.715 and jump<.77):
		pose = 1
	elif jump < .715:
		pose = 2 if phase<.18 else (3 if phase<.37 else (4 if phase<.64 else 5))
	# Rays, sparks and an island frame the character without covering the controls.
	var center := Vector2(270,ground - 138)
	halo(center,446,417,Color("fffcbb87"))
	for i in 15:
		var a := t * 0.09 + i * TAU / 15
		var beam := PackedVector2Array([center, center+Vector2(214,0).rotated(a),center+Vector2(214,0).rotated(a+0.19)])
		draw_polygon(beam,PackedColorArray([Color("fff9cf61"), Color("fff9cf00"),Color("fff9cf00")]))
	_logo_line("CHOCHODILE",title_y,75,21,Color("fffefa"),Color("ff9651"))
	_logo_line("JUMP",title_y+92,128,9,Color("ffdf40"),Color("fb8424"))
	for sign_x in [-1,1]:
		var a := Vector2(270 + sign_x * 194,title_y+92)
		for j in 3:
			var start := a + Vector2(-sign_x * 4*j, (j-1)*15)
			var end := start + Vector2(sign_x*(31-6*j), (j-1)*7)
			draw_line(start,end,INK,12,true)
			draw_line(start,end,GOLD,6,true)
	var island := Vector2(270,ground)
	halo(island+Vector2(0,3),168-lift*42,37-13*lift,Color("23502095"))
	for i in 8:
		var a := TAU * i / 8 + 0.22
		var p := center + Vector2(157*cos(a),112*sin(a))
		var r := 8.0+sin(t*3+i*8)*3.0
		if i % 2 == 0:
			star(p, r+4,Color("ef9131"))
			star(p,r+1,GOLD)
		else:
			star(p,r,WHITE)
	hero(Vector2(270,ground-1-lift*56),pose,minf(204,usable*0.214),1,0.046*sin(t*3.71),WHITE,scale_y)
	var record_y := (play_y+ground)*.5+3
	var score_text := "Record  %d m" % game.profile.data.best
	var rw := LABEL.get_string_size(score_text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x + 76
	box(Rect2(270-rw/2,record_y-23,rw,46),INK,23,2,Color("fffdf1bb"))
	stamp(CUP,Vector2(270-rw/2+28,record_y),29)
	words(score_text,289,record_y,24,WHITE)
	_button("play","JOUER",play_y,332,true)
	_small_button("stats","Stats",87,nav_y)
	_small_button("guide","Aide",209,nav_y)
	_small_button("settings","Options",331,nav_y)
	_small_button("credits","Crédits",453,nav_y)

func _play():
	var run: Run = game.run
	var top: float = game.inset
	var base: float = game.h - game.bottom
	var y := top + 50
	var margin: float = game.position.x/game.scale.x
	var rect := PackedVector2Array([Vector2(-margin,0),Vector2(540+margin,0),Vector2(540+margin,y+74),Vector2(-margin,y+74)])
	draw_polygon(rect,PackedColorArray([Color("10214580"),Color("10214580"),Color("10214500"),Color("10214500")]))
	box(Rect2(17,y-25,139,49),INK,24,2,Color("ffffffa1"))
	stamp(CUP,Vector2(44,y),31)
	words("%d m" % game.best_at_start,104,y,22,WHITE)
	var score_text := "%d m" % run.score
	var font_size := 38 if run.score < 10000 else 33
	words(score_text,270,y+3,font_size,INK,9)
	words(score_text,270,y,font_size,WHITE,7)
	var down := _register("pause",Rect2(448,top+8,84,86))
	_pill(490,y,61,55,PAPER, Color("da9468"),down)
	_symbol("pause",Vector2(490,y+down),INK)
	var offset := 0
	for pair in [[Item.SHIELD, 1 if run.shield else 0], [Item.MAGNET, run.magnet], [Item.FLAME,run.flame], [Item.ROCKET,run.boost]]:
		if pair[1] > 0:
			var cy := y+60+offset
			box(Rect2(18,cy-20,78 if pair[0] != Item.SHIELD else 43,40),INK,18)
			stamp(ITEMS[pair[0]], Vector2(40,cy),27)
			if pair[0] != Item.SHIELD:
				words("%ds" % ceili(pair[1]),71,cy,19)
			offset += 46
	var mission_text := "%s   %d/%d" % [Rules.GOALS[run.mission],run.progress,Rules.COUNTS[run.mission]]
	if run.completed:
		mission_text = "Défi réussi !"
	var label_width := body_font.get_string_size(mission_text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+53
	var badge := Rect2(270-label_width*.5,y+32,label_width,35)
	box(badge,INK,18,2,AQUA if run.completed else Color("ffffff77"))
	star(badge.position+Vector2(20,17),9,AQUA if run.completed else GOLD)
	words(mission_text,283,y+49,18,AQUA if run.completed else WHITE,0,INK,true)
	if run.combo>=2:
		words("×%d" % run.combo,403,y,25,GOLD,6)
	if game.popup_t>0:
		words(game.popup,270,y+99,25,GOLD,6)
	var hint := hint_text(run)
	if not hint.is_empty():
		var length := body_font.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+36
		box(Rect2(270-length*.5,base-155,length,43),INK,22)
		words(hint,270,base-134,20,WHITE,0,INK,true)
	for sx in [-1,1]:
		var at := Vector2(270+sx*212,base-56)
		var filled: bool = game.steering * sx > 0.1
		draw_circle(at,30,Color("23294fa8") if not filled else INK,true,-1,true)
		draw_arc(at,29,0,TAU,42,GOLD if filled else Color("ffffff86"),2,true)
		draw_polyline(PackedVector2Array([at+Vector2(-sx*6,-12), at+Vector2(sx*7,0), at+Vector2(-sx*6,12)]), GOLD if filled else WHITE,7,true)
	var ready := run.charge>=Rules.CHARGE and run.cooldown==0
	var bar := Rect2(105,base-89,211,66)
	if ready:
		halo(Vector2(210,base-56),285,130,Color(1.0,.62,.08,.56+.22*sin(game.clock*6)))
	_register("ignite",bar)
	box(bar,INK,32,3,GOLD if ready else PAPER)
	stamp(FIRE,Vector2(134,base-56),35)
	if run.boost>0:
		words("EN VOL",218,base-67,19,GOLD)
		var ratio := run.boost/(Rules.ERUPTION_TIME if run.eruption else Rules.ROCKET_TIME)
		box(Rect2(161,base-54,128,12),DIM,5)
		if ratio>.015:
			box(Rect2(161,base-54,128*ratio,12),GOLD,5)
	elif ready:
		words("ÉRUPTION !",226,base-56,24,GOLD if sin(game.clock*8)>0 else WHITE)
	else:
		for i in Rules.CHARGE:
			box(Rect2(159+i*17,base-53,14,11),ORANGE if i < run.charge else DIM,4)
		words("Éruption",159,base-68,18,WHITE,0,INK,true,1)
		words("%d/8" % run.charge,290,base-68,18,GOLD,0,INK,false,-1)
	_fire_button(run,base)

# Idle rebounds on the starting island must not advance the tutorial.
func hint_text(run: Run) -> String:
	if not game.interacted and run.score<68:
		return "Incline ou touche pour te diriger" if game.profile.data.tilt else "Touche à gauche ou à droite"
	elif run.score>=117 and run.score<190:
		return "Suis les étoiles pour le détour bonus"
	elif run.charge>0 and run.aim() and run.shots==0 and run.score<600:
		return "Touche Tir pour libérer le bonus"
	return ""

func _fire_button(run: Run, base: float):
	var ready := run.aim()!=null and run.charge>0
	var rect := Rect2(326,base-89,109,66)
	var down := _register("shoot",rect)
	rect.position.y += down*.6
	var c := rect.get_center()
	var rim := GOLD if ready else Color("edf3ff")
	var tint := INK if ready else Color("d3def2")
	if ready:
		halo(c,176,118,Color(1.0,.67,.05,.6+.22*sin(game.clock*9)))
	box(rect,INK,32,3,rim)
	if ready:
		gradient_box(rect.grow(-5),Color("fff78b"),Color("ffad30"),27)
	var aim := c-Vector2(26,0)
	draw_arc(aim,11,0,TAU,35,tint,3,true)
	for i in 4:
		var v := Vector2.from_angle(PI*.5*i)
		draw_line(aim+v*7,aim+v*16,tint,3,true)
	draw_circle(aim,2.7,tint,true,-1,true)
	words("TIR",c.x+15,c.y-9,21,tint)
	words("−1",c.x+5,c.y+11,16,tint,0,INK,true)
	stamp(FIRE,c+Vector2(24,11),17)

func _card(mid: float, title: String, height: float):
	var top := mid - height*0.5
	box(Rect2(48,top+15,444,height),SHADOW,39)
	box(Rect2(48,top+8,444,height),Color("c78063"),39,5)
	box(Rect2(48,top,444,height),SURFACE,39,5)
	gradient_box(Rect2(58,top+9,424,89),Color("ffffff"),SURFACE,32)
	words(title,270,top+58,43,INK)
	var pad := LABEL.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,43).x*.5+22.0
	for side in [-1,1]:
		star(Vector2(270+side*pad,top+57),10,ORANGE)

func _pause(mid: float):
	_card(mid,"Pause",530)
	words("%s   •   %d m" % [Rules.BIOMES[game.run.biome],game.run.score],270,mid-145,23,DIM,0,INK,true)
	_button("resume","REPRENDRE",mid-61,344,true)
	_button("settings","Options",mid+34)
	_button("guide","Comment jouer",mid+118)
	_button("home","Menu principal",mid+202)

func _over(mid: float):
	var run: Run = game.run
	var record: bool = run.score>game.best_at_start
	_card(mid,"Fin de partie",698)
	hero(Vector2(270,mid-162),8,93,1,.08*sin(game.clock*3))
	words(run.cause,270,mid-140,21,DIM,0,INK,true)
	words("%d m" % run.score,270,mid-84,61,GOLD,8)
	if record:
		for i in 8:
			var a: float = i*TAU/8+game.clock
			star(Vector2(270+cos(a)*160,mid-84+sin(a)*35),6+2*sin(3*game.clock+i),ORANGE)
		words("Nouveau record !",270,mid-37,25,Color("b64029"))
	else:
		words("Record   %d m" % game.profile.data.best,270,mid-37,24,INK)
	var goal := Rules.next_goal(run.score)
	var name_goal: String = Rules.BIOMES[run.biome+1] if run.biome<5 else "%d m" % goal
	words("%s dans %d m" % [name_goal,goal-run.score],270,mid+4,20,BLUE,0,INK,true)
	box(Rect2(78,mid+29,384,100),Color("ece8de"),23)
	words("%s   %d/%d" % [Rules.GOALS[run.mission],run.progress,Rules.COUNTS[run.mission]],270,mid+57,21,INK,0,INK,true)
	if run.unlock>=0:
		draw_circle(Vector2(116,mid+98),12,Color(Rules.TRAIL_COLORS[run.unlock]),true,-1,true)
		draw_arc(Vector2(116,mid+98),12,0,TAU,32,INK,3,true)
		words("Traînée %s gagnée !" % Rules.TRAILS[run.unlock],284,mid+97,20,BLUE)
	elif run.completed:
		words("Défi réussi !",270,mid+97,22,BLUE)
	else:
		words("Encore %d pour réussir" % (Rules.COUNTS[run.mission]-run.progress),270,mid+97,19,DIM,0,INK,true)
	stamp(FIRE,Vector2(117,mid+159),25)
	words("%d braise%s   •   Série de %d" % [run.embers,"s" if run.embers>1 else "",run.best_combo],289,mid+159,19,DIM,0,INK,true)
	_button("retry","REJOUER",mid+220,332,true)
	_button("home","Menu principal",mid+303,332)

func _stats(mid: float):
	_card(mid,"Statistiques",724)
	var stats: Dictionary = game.profile.data
	var entries := [
		["Record","%d m" % stats.best],
		["Parties",str(stats.games)],
		["Distance cumulée","%d m" % stats.distance],
		["Rebonds",str(stats.jumps)],
		["Meilleure série","×%d" % stats.best_combo],
		["Braises",str(stats.embers)],
		["Zones visitées","%d / 6" % (Rules.biome(stats.best)+1 if stats.games else 0)],
		["Défis réussis",str(stats.completed)]
	]
	for i in entries.size():
		var y := mid-238+i*44
		words(entries[i][0],87,y,20,INK,0,INK,true,1)
		words(entries[i][1],451,y,22,BLUE,0,INK,false,-1)
		draw_line(Vector2(87,y+22),Vector2(451,y+22),Color("ead5b6"),2)
	words("Traînée %s" % Rules.TRAILS[stats.trail],270,mid+124,25,INK)
	for i in Rules.TRAILS.size():
		var c := Vector2(120+i*60,mid+179)
		var earned: bool = i<=stats.completed
		var shade := Color(Rules.TRAIL_COLORS[i]) if earned else Color("dadddf")
		if earned:
			c.y += _register("trail%d" % i,Rect2(c-Vector2(28,27),Vector2(56,54)))
		draw_circle(c,23,INK if stats.trail==i else Color("b8aeb0"),true,-1,true)
		draw_circle(c,19,shade,true,-1,true)
		if stats.trail==i:
			draw_polyline(PackedVector2Array([c+Vector2(-10,0),c+Vector2(-3,7),c+Vector2(11,-7)]),INK,5,true)
		elif not earned:
			draw_arc(c-Vector2(0,3),6,PI,TAU,18,DIM,3,true)
			box(Rect2(c-Vector2(9,3),Vector2(18,13)),DIM,3)
		else:
			star(c,10)
	words("Un défi réussi débloque une couleur" if stats.completed<5 else "Toutes les couleurs débloquées !",270,mid+232,18,DIM,0,INK,true)
	_button("back","Retour",mid+299)

func _switch_row(key: String, title: String, y: float):
	var active: bool = game.profile.data[key]
	_register(key,Rect2(84,y-25,372,50))
	words(title,88,y,21,INK,0,INK,true,1)
	var x := 431 if active else 393
	box(Rect2(374,y-18,76,36),Color("16ad9a") if active else Color("abaabc"),18,3)
	draw_circle(Vector2(x,y),12.5,WHITE,true,-1,true)
	if active:
		draw_polyline(PackedVector2Array([Vector2(387,y-1),Vector2(393,y+5),Vector2(403,y-6)]),WHITE,3.8,true)

func _slider(key: String, title: String, y: float):
	var v: float = game.profile.data[key]
	var value := 50+roundi(v*100) if key == "sensitivity" else roundi(v*100)
	words(title,88,y,21,INK,0,INK,true,1)
	words("%d %%" % value,452,y,21,BLUE,0,INK,false,-1)
	_register(key,Rect2(92,y+4,356,49))
	box(Rect2(92,y+23,356,13),INK,6)
	if v>0.0:
		box(Rect2(95,y+26,350*v,7),ORANGE,4)
	var knob := Vector2(92+356*v,y+29)
	draw_circle(knob,14,INK,true,-1,true)
	draw_circle(knob,10,GOLD,true,-1,true)

func _settings(mid: float):
	_card(mid,"Options",778)
	var data: Dictionary = game.profile.data
	_switch_row("tilt","Inclinaison",mid-266)
	_switch_row("inverted","Inverser gauche et droite",mid-211)
	_slider("sensitivity","Sensibilité",mid-158)
	var axis: float = game.motion.output
	var y := mid-65
	# Live preview keeps calibration testable without leaving the menu.
	box(Rect2(90,y-7,157,14),Color("cbd5da"),7)
	box(Rect2(157,y-7,23,14),Color("98dcad"),6)
	draw_circle(Vector2(168+axis*78,y),12,INK,true,-1,true)
	draw_circle(Vector2(168+axis*78,y),7,AQUA,true,-1,true)
	var down := _register("calibrate",Rect2(270,y-26,185,52))
	box(Rect2(270,y-23+down,185,46),BLUE,23)
	words("Calibrer",363,y+down,22,WHITE)
	var status: String = game.calibration_status
	if status.is_empty():
		status = "Tiens le téléphone droit, puis calibre." if data.tilt else "Mode tactile • Inclinaison désactivée"
	words(status,270,mid-15,17,DIM,0,INK,true)
	draw_line(Vector2(87,mid+11),Vector2(453,mid+11),Color("e7d8c0"),2)
	_slider("music","Musique",mid+42)
	_slider("sfx","Effets sonores",mid+111)
	_switch_row("vibration","Vibrations",mid+185)
	words("Qualité graphique",270,mid+232,19,INK,0,INK,true)
	for i in 3:
		var x := 144+i*126
		var active: bool = data.quality == i
		var d := _register("quality%d" % i,Rect2(x-61,mid+247,122,50))
		box(Rect2(x-60,mid+250+d,120,43),BLUE if active else Color("e4edf4"),21)
		words(game.Profile.QUALITY[i],x,mid+271+d,19,WHITE if active else INK,0,INK,true)
	_button("back","Retour",mid+337,310)

func _credits(mid: float):
	_card(mid,"Crédits",580)
	hero(Vector2(270,mid-71),0,107)
	var rows := ["Chochodile Jump  •  v" + ProjectSettings.get_setting("application/config/version"),"François Basset","Moteur Godot 4.7.2","Polices Lilita One et Nunito","Musique et effets créés avec Sound","Illustrations adaptées avec ChatGPT","Projet de fans indépendant"]
	for i in rows.size():
		words(rows[i],270,mid-34+i*34,23 if i < 2 else 18,INK if i < 2 else DIM,0,INK,true)
	_button("back","Retour",mid+224)

func _guide(mid: float):
	_card(mid,"Comment jouer",758)
	var lines := ["Incline ou touche un côté pour bouger.","Chochodile rebondit tout seul.","Traverse un bord pour changer de côté."]
	for i in lines.size():
		words(lines[i],270,mid-261+29*i,19,INK,0,INK,true)
	for row in [[Tile.ICE,"Glace glissante"],[Tile.VOLCANO,"Tremplin"],[Tile.MAGMA,"Magma mortel"]]:
		var i: int = [Tile.ICE,Tile.VOLCANO,Tile.MAGMA].find(row[0])
		ledge(Vector2(143,mid-163+44*i),86,row[0])
		words(row[1],215,mid-153+44*i,20,INK,0,INK,true,1)
	words("Nuages et roches fissurées à usage unique",270,mid-19,17,DIM,0,INK,true)
	for i in 4:
		var x := 106+192*(i%2)
		var y := mid+23+43*floori(i/2.0)
		stamp(ITEMS[2+i], Vector2(x,y),31)
		words(["Saut haut","Fusée","Bouclier","Aimant"][i],x+22,y,18,INK,0,INK,true,1)
	draw_line(Vector2(87,mid+99),Vector2(451,mid+99),Color("ead5b6"),2)
	words("Tir ou Éruption ?",270,mid+131,26,Color("b64029"))
	for i in 4:
		var line: String = ["1 braise ouvre la capsule dans le viseur.","8 braises te propulsent de 171 m.","Vise 3 centres de suite pour une braise.","Suis les étoiles pour les détours bonus."][i]
		words(line,270,mid+168+i*29,18,INK,0,INK,true)
	_button("back","Retour",mid+318)
