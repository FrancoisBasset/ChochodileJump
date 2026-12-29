extends "res://scripts/art.gd"

const ORANGE := Color("fb7e29")
const SHADOW := Color("24234a65")
const AQUA := Color("62e8dd")
const SURFACE := Color("fff7dc")
const DIM := Color("564971")
const SHADE := Color("20163e94")

func _draw():
	game.buttons.clear()
	match game.screen:
		"home": _home()
		"play": _play()
		_:
			draw_rect(Rect2(-1200,0,2940,game.h), SHADE)
			var mid: float = (game.h + game.inset - game.bottom) / 2.0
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
	var corner := int(minf(h * 0.39, 32))
	var rect := Rect2(x - w/2, y - h/2 + down, w, h)
	box(Rect2(rect.position.x, y - h/2 + 11, w, h), SHADOW, corner)
	box(Rect2(rect.position.x, y - h/2 + 7, w, h), rim, corner, 5)
	box(rect, base, corner, 5)
	box(Rect2(rect.position + Vector2(11,7),Vector2(w - 22, h * 0.32)),Color(1,1,1,0.2),corner - 4)

func _button(action: String, title: String, y: float, w := 342.0, primary := false, x := 270.0):
	var h := 79.0 if primary else 63.0
	var down := _register(action,Rect2(x - w/2,y - h/2,w,h + 7))
	_pill(x,y,w,h,GOLD if primary else SURFACE, ORANGE if primary else Color("daa072"), down)
	var cy := y + down
	if primary:
		var sz := 42 if title.length() <= 7 else 37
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
	var down := _register(id,Rect2(x-60,y-38,120,100))
	_pill(x,y,78,69,SURFACE,Color("d69362"),down)
	_symbol(id,Vector2(x,y+down),INK)
	words(title,x,y+62,23,WHITE,6)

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
	var title_y := top + usable * 0.105
	var ground := top + usable * 0.554
	var play_y := top + usable * 0.746
	var nav_y := top + usable * 0.873
	var lift := absf(sin(t * 2.22))
	# Rays, sparks and an island frame the character without covering the controls.
	var center := Vector2(270,ground - 119)
	for i in 15:
		var a := t * 0.09 + i * TAU / 15
		var beam := PackedVector2Array([center, center+Vector2(198,0).rotated(a),center+Vector2(198,0).rotated(a+0.19)])
		draw_polygon(beam,PackedColorArray([Color("fff9cf8f"), Color("fff9cf00"),Color("fff9cf00")]))
	_logo_line("CHOCHODILE",title_y,75,22,Color("fffbdf"),Color("eb9351"))
	_logo_line("JUMP",title_y+92,123,9,Color("ffdc3f"),Color("f28123"))
	for sign_x in [-1,1]:
		var a := Vector2(270 + sign_x * 194,title_y+92)
		for j in 3:
			var start := a + Vector2(-sign_x * 4*j, (j-1)*15)
			var end := start + Vector2(sign_x*(31-6*j), (j-1)*7)
			draw_line(start,end,INK,12,true)
			draw_line(start,end,GOLD,6,true)
	var island := Vector2(270,ground)
	ledge(island,218,Tile.GRASS)
	draw_set_transform(island + Vector2(0,4),0,Vector2(1,0.16))
	draw_circle(Vector2.ZERO,54-18*lift,Color("1c2a5263"))
	draw_set_transform(Vector2.ZERO)
	for i in 8:
		var a := TAU * i / 8 + 0.22
		var p := center + Vector2(143*cos(a),105*sin(a))
		var r := 8.0+sin(t*3+i*8)*3.0
		if i % 2 == 0:
			star(p, r+4,Color("dd8130"))
			star(p,r+1,GOLD)
		else:
			star(p,r,WHITE)
	hero(Vector2(270,ground-1-lift*56),4 if lift > 0.76 else (3 if lift > 0.18 else 1), minf(188,usable*0.198),1,0.055*sin(t*2.22))
	var record_y := ground + clampf((play_y-ground)*0.54, 91, 109)
	var score_text := "Record  %d m" % game.profile.data.best
	var rw := LABEL.get_string_size(score_text,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x + 76
	box(Rect2(270-rw/2,record_y-22,rw,44),INK,22)
	stamp(CUP,Vector2(270-rw/2+28,record_y),29)
	words(score_text,289,record_y,24,WHITE)
	_button("play","JOUER",play_y,320,true)
	_small_button("stats","Stats",116,nav_y)
	_small_button("settings","Options",270,nav_y)
	_small_button("credits","Crédits",424,nav_y)

func _play():
	var run: Run = game.run
	var top: float = game.inset
	var base: float = game.h - game.bottom
	var y := top + 50
	box(Rect2(17,y-25,139,49),INK,22)
	stamp(CUP,Vector2(44,y),31)
	words("%d m" % game.best_at_start,104,y,22,WHITE)
	words("%d m" % run.score,270,y,40,WHITE,8)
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
	if game.popup_t > 0:
		words(game.popup,270,y+65,27,GOLD,6)
	if not game.interacted and run.jumps <= 3:
		box(Rect2(62,base-158,416,46),INK,23)
		var hint := "Incline ou touche pour te diriger" if game.profile.data.tilt else "Touche à gauche ou à droite"
		words(hint,270,base-135,22,WHITE,0,INK,true)
	for sx in [-1,1]:
		var at := Vector2(270+sx*205,base-56)
		var filled: bool = game.steering * sx > 0.1
		draw_circle(at,30,Color("29234a99") if not filled else INK)
		draw_polyline(PackedVector2Array([at+Vector2(-sx*6,-12), at+Vector2(sx*7,0), at+Vector2(-sx*6,12)]), GOLD if filled else WHITE,7,true)
	var ready := run.charge >= Rules.CHARGE
	var bar := Rect2(147,base-88,246,64)
	_register("ignite",bar)
	box(bar,INK,30,3,GOLD if ready else PAPER)
	stamp(FIRE, Vector2(176,base-56),36)
	if run.eruption:
		words("EN VOL",208,base-68,18,GOLD,0,INK,true,1)
		words("%d" % run.embers,361,base-68,18,WHITE,0,INK,false,-1)
		box(Rect2(208,base-54,156 * (run.boost / 2.35),11),GOLD,5)
	elif ready:
		words("ÉRUPTION !",274,base-56,23,GOLD if sin(game.clock*8) > 0 else WHITE)
		words("%d" % run.embers,370,base-56,18,GOLD,0,INK,false,-1)
	else:
		for i in Rules.CHARGE:
			box(Rect2(208+i*20,base-54,16,11),ORANGE if i < run.charge else DIM,3)
		words("Éruption",208,base-68,18,WHITE,0,INK,true,1)
		words("%d" % run.embers,361,base-68,18,GOLD,0,INK,false,-1)

func _card(mid: float, title: String, height: float):
	var top := mid - height*0.5
	box(Rect2(48,top+9,444,height),Color("c78063"),36,6)
	box(Rect2(48,top,444,height),SURFACE,36,6)
	words(title,270,top+60,43,INK)

func _pause(mid: float):
	_card(mid,"Pause",530)
	words("%s   •   %d m" % [Rules.BIOMES[game.run.biome],game.run.score],270,mid-145,23,DIM,0,INK,true)
	_button("resume","REPRENDRE",mid-61,344,true)
	_button("settings","Options",mid+34)
	_button("guide","Comment jouer",mid+118)
	_button("home","Menu principal",mid+202)

func _over(mid: float):
	var run: Run = game.run
	var record: bool = run.score > game.best_at_start
	_card(mid,"Fin de partie",568)
	hero(Vector2(270,mid-99),8,91,1,0.08*sin(game.clock*3))
	words(run.cause,270,mid-79,21,DIM,0,INK,true)
	words("%d m" % run.score,270,mid-19,64,GOLD,8)
	if record:
		for i in 10:
			var a: float = i*TAU/10 + game.clock
			star(Vector2(270 + cos(a)*158,mid-23+sin(a)*39),6+2*sin(3*game.clock+i),ORANGE)
		words("Nouveau record !",270,mid+37,28,Color("b64029"))
	else:
		words("Record   %d m" % game.profile.data.best,270,mid+37,25,INK)
	stamp(FIRE, Vector2(199,mid+81),29)
	words("%d braise%s" % [run.embers,"s" if run.embers > 1 else ""],288,mid+81,22,DIM,0,INK,true)
	_button("retry","REJOUER",mid+153,332,true)
	_button("home","Menu principal",mid+238,332)

func _stats(mid: float):
	_card(mid,"Statistiques",596)
	var stats: Dictionary = game.profile.data
	var entries := [
		["Record","%d m" % stats.best],
		["Parties",str(stats.games)],
		["Distance cumulée","%d m" % stats.distance],
		["Rebonds",str(stats.jumps)],
		["Braises",str(stats.embers)],
		["Zones visitées","%d / 6" % (Rules.biome(stats.best)+1 if stats.games else 0)]
	]
	for i in entries.size():
		var y := mid-154+i*58
		words(entries[i][0],87,y,21,INK,0,INK,true,1)
		words(entries[i][1],451,y,24,BLUE,0,INK,false,-1)
		if i != entries.size()-1:
			draw_line(Vector2(87,y+29),Vector2(451,y+29),Color("ead5b6"),2)
	_button("back","Retour",mid+222)

func _settings(mid: float):
	_card(mid,"Options",622)
	var data: Dictionary = game.profile.data
	for entry in [["music","Musique",-171],["sfx","Effets sonores",-74]]:
		var y: float = mid + entry[2]
		words(entry[1],94,y,23,INK,0,INK,true,1)
		var value: float = data[entry[0]]
		words("%d %%" % roundi(value*100),446,y,22,BLUE,0,INK,false,-1)
		_register(entry[0],Rect2(96,y+9,348,64))
		box(Rect2(96,y+31,348,18),INK,9)
		box(Rect2(100,y+35,340*value,10),GOLD,5)
		draw_circle(Vector2(96+348*value,y+40),16,INK)
		draw_circle(Vector2(96+348*value,y+40),11,GOLD)
	for entry in [["tilt","Inclinaison",48],["vibration","Vibrations",123]]:
		var y: float = mid+entry[2]
		_register(entry[0],Rect2(87,y-33,370,66))
		words(entry[1],94,y,23,INK,0,INK,true,1)
		var active: bool = data[entry[0]]
		box(Rect2(363,y-20,83,40),AQUA if active else Color("c2b8c5"),20,4)
		draw_circle(Vector2(425 if active else 384,y),13,INK)
	words("Le tactile reste toujours disponible.",270,mid+181,18,DIM,0,INK,true)
	_button("back","Retour",mid+249)

func _credits(mid: float):
	_card(mid,"Crédits",580)
	hero(Vector2(270,mid-71),0,107)
	var rows := ["Chochodile Jump  •  v" + ProjectSettings.get_setting("application/config/version"),"François Basset","Moteur Godot 4.7.2","Polices Lilita One et Nunito","Musique et effets créés avec Sound","Illustrations adaptées avec ChatGPT","Projet de fans indépendant"]
	for i in rows.size():
		words(rows[i],270,mid-34+i*34,23 if i < 2 else 18,INK if i < 2 else DIM,0,INK,true)
	_button("back","Retour",mid+224)

func _guide(mid: float):
	_card(mid,"Comment jouer",702)
	var lines := ["Maintiens un côté pour te déplacer.","Tu rebondis automatiquement.","Traverse les bords pour changer de côté."]
	for i in lines.size():
		words(lines[i],270,mid-214+31*i,19,INK,0,INK,true)
	for row in [[Tile.ICE,"Glace glissante"],[Tile.VOLCANO,"Super saut"],[Tile.MAGMA,"Danger !"]]:
		var i: int = [Tile.ICE,Tile.VOLCANO,Tile.MAGMA].find(row[0])
		ledge(Vector2(139,mid-102+42*i),88,row[0])
		words(row[1],216,mid-91+42*i,21,INK,0,INK,true,1)
	for i in 4:
		stamp(ITEMS[2+i], Vector2(126,mid+47+39*i),30)
		words(["Sauts plus hauts","Vol propulsé","Protection contre le magma","Aimant à braises"][i],155,mid+47+39*i,18,INK,0,INK,true,1)
	words("8 braises ? Touche Éruption !",270,mid+217,22,Color("b64029"))
	_button("back","Retour",mid+288)
