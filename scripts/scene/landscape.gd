extends Node3D

const G = preload("res://scripts/scene/geometry.gd")
const LAND = preload("res://shaders/scenery.gdshader")
const VIEW := G.VIEW
const ONE := Vector3.ONE
const F := Vector3.BACK
const UP := Vector3.UP
const SKY := [
	# zenith, horizon, horizon glow, sun, haze, ambient, sun x, sun y, shafts
	["1689ee","92ebff","fff5bb","fff9bd","baeefa","ffffff",0.786,0.303,0.06],
	["0793b0","b0efd4","ffe566","ffffbb","8debd0","fffada",0.65,0.198,0.27],
	["406ed5","bbecff","faeaff","fff6e8","cee9ff","f2f7ff",0.234,0.294,0.056],
	["44205e","ed6044","ffaf35","ffdb72","f28b62","ffcaad",0.694,0.30,0.054],
	["5289f6","ffc1dd","fffada","ffffff","ffeafa","fff0ff",0.583,0.24,0.1],
	["100e36","262071","1356af","ecfaff","685dbe","dde1ff",0.84,0.32,0.0]
]
var g: G
var rng := RandomNumberGenerator.new()
var zone: int
var bands: Array[Dictionary] = []
var current: Node3D
var details: int
var haze: Color
var tint: Color
var animated: Array[Dictionary] = []

func build(area: int, quality: int, library: Dictionary):
	zone = area
	details = quality
	g = G.new(quality,library)
	rng.seed = 37271 + zone
	haze = Color(SKY[zone][4])
	tint = Color(SKY[zone][5])
	match zone:
		0: _meadow()
		1: _jungle()
		2: _alps()
		3: _volcano()
		4: _heavens()
		5: _space()
	_flush()

func _band(depth: float, fog: float, drift: float, effect := 0, speed := 0.0):
	_flush()
	current = Node3D.new()
	add_child(current)
	var mat := ShaderMaterial.new()
	mat.shader = LAND
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("haze",haze)
	mat.set_shader_parameter("effect",effect)
	bands.append({"node":current,"mat":mat,"depth":depth,"fog":fog,"drift":drift,"wind":speed,"effect":effect})

func _flush():
	if current:
		g.flush(current,bands.back().mat)
	g.origin()

func advance(t: float, camera_y: float, lean: float, h: float, width: float, playing: bool):
	# Tilt the camera in 3D, but stretch the *projection* only for backdrops.
	# This keeps the collision plane pixel-exact on tablets and tall screens.
	var stretch := VIEW * Basis.from_scale(Vector3(maxf(1.0,width/610.0),h/960.0,1.0)) * VIEW.inverse()
	for layer in bands:
		var drift: float = layer.drift
		var wind: float = layer.wind
		var x := lean * drift + sin(t*0.153+drift)*wind
		var y := (sin(camera_y/1650.0+drift*0.35)*30.0 + sin(camera_y/382.0)*9.0) * drift
		if zone == 4:
			y += 10.0*sin(t*0.8+layer.depth/60.0)
		layer.node.transform = Transform3D(stretch,VIEW*Vector3(x,-y,layer.depth))
		layer.mat.set_shader_parameter("fog_amount",layer.fog+(0.105 if playing and zone != 5 else 0.0))
		if layer.effect:
			layer.mat.set_shader_parameter("time_s",t)
	for a in animated:
		var local: Node3D = a.node
		var center: Vector3 = a.center
		var phase: float = a.phase
		match a.kind:
			"planet":
				local.basis = VIEW * Basis(F,phase) * Basis(UP,t*0.18)
			"rock":
				local.basis = Basis(F,phase+t*0.17) * Basis(UP,t*0.4)
				local.position = center+UP*sin(phase+t)*13.0
			"smoke":
				var u := fposmod(t*0.23+phase,1.0)
				local.position = center + VIEW * Vector3((80*sin(u*1.7)+17*sin(u*7))*u,245*u,0)
				local.scale = ONE * maxf(0.01,sin(PI*u)*1.3)
			"butterfly":
				local.position = center + VIEW * Vector3(38*sin(t*0.69+phase),28*cos(t*1.42+phase)+8*sin(t*4.2),0)
				local.basis = VIEW*Basis(F,0.46*sin(phase+t*2.7)).scaled_local(Vector3(0.57+0.38*cos(phase+t*16),1,1))
			"fragment":
				var u := fposmod(t*0.72+phase,1.0)
				local.position = center + VIEW*Vector3((phase-0.5)*210*u, (110+sin(28*phase)*46)*4*u*(1-u),0)
				local.scale = ONE*maxf(0.01,sin(PI*u))

func _actor(kind: String, center: Vector3, phase: float) -> Node3D:
	_flush()
	var model := Node3D.new()
	current.add_child(model)
	model.position = center
	animated.append({"node":model,"center":center,"phase":phase,"kind":kind})
	return model

func _finish(model: Node3D):
	g.flush(model,bands.back().mat)
	g.origin()

func _p(x: float, y: float, z := 0.0) -> Vector3:
	return G.point(x,y,z)

func _blob(x: float, y: float, w: float, h: float, color: String, z := 0.0, thickness := 0.4):
	g.add("planet" if w>225 else "ball",_p(x,y,z),Vector3(w,h,w*thickness),Color(color),VIEW)

func _puff(x: float, y: float, w: float, color := "fffeff", z := 0.0):
	var shade := Color(color)
	var s := w/200
	var p := _p(x,y,z)
	g.ball(p,Vector3(187,37,84)*s,shade)
	for i in 6:
		var k := (i-2.5)/2.5
		var h := (1.0-k*k)*50+30.0+14.0*sin(i*8+x)
		var d := Vector3(k*77,h*0.32,15*cos(i*4.2))
		g.ball(p+d*s,Vector3(47+(1.0-k*k)*30,h,h*0.85)*s,shade)
	if details:
		for i in 4:
			g.bud(p+Vector3((i-1.6)*39,2+sin(42*i)*6,34)*s,Vector3(47,32,33)*s,shade)

func _cloud_banks():
	_band(-1690,0.23,0.24,0,30)
	for pos in [[48,208,99],[431,117,127],[308,367,99],[97,426,185],[537,378,194],[280,536,300],[-99,457,264]]:
		_puff(pos[0],pos[1],pos[2])
	_band(-1510,0.11,0.5,0,-22)
	for pos in [[-34,323,295],[581,504,289],[13,546,332],[243,608,260],[440,600,263]]:
		_puff(pos[0],pos[1],pos[2])

func _oak(x: float, y: float, size: float, z := 0.0):
	var p := _p(x,y,z)
	var k := size/100.0
	var tree := Color(["45b743","90ce22","61c839","20ab65"][rng.randi_range(0,3)])
	g.ball(p-Vector3(0,1,1),Vector3(52,5,30)*k,Color("489b49"))
	g.rod(p,p+Vector3(2,69,0)*k,13*k,Color("9d5832"))
	for i in [-1,1]:
		g.rod(p+UP*26*k,p+Vector3(28*i,62,2)*k,7*k,Color("aa6230"))
	for i in 4:
		var off := Vector3((i-1)*25 if i<3 else 2,67+11*cos(i*2.4),i*4.1-9)
		var d := 55.0 if i<3 else 67.0
		g.ball(p+off*k, Vector3(d, d*1.11, d)*k, tree.lightened(0.09*i))
	g.ball(p+Vector3(-8,93,-10)*k, Vector3(67,65,58)*k, tree.lightened(0.18))
	if size>90 and details>0:
		for i in 16:
			var a := i*TAU/16.0
			var off := Vector3(43*cos(a),74+28*sin(a),23)
			g.bud(p+off*k,Vector3(15,18,14)*k,tree.lightened(0.28),a)
		for i in 7:
			var off := Vector3(27*cos(i*4.27),76+12*sin(i*3.55),26)
			g.bud(p+off*k,ONE*6*k,Color("ff8332"))

func _sprig(x: float, y: float, z: float, s: float, flower: bool):
	var p := _p(x,y,z)
	for j in 3:
		var r := (1-j)*0.74
		g.bud(p+Vector3(6*(j-1),5,0)*s,Vector3(6,18+sin(j)*5,6)*s,Color("60c62c") if j%2 else Color("98db2d"),r)
	if flower:
		var center := p+UP*s*18
		var c := Color(["ffffea","ff4d7f","ff9e1a","fffde1"][rng.randi_range(0,3)])
		for i in 5:
			var a := TAU*i/5
			g.bud(center+Vector3(cos(a),sin(a),0)*5*s,Vector3(7,8,4)*s,c,a)
		g.bud(center+F*3*s,ONE*7*s,Color("ffbe1b"))

func _ribbon(name_: String, centers: Array[Vector3], widths: Array[float], color: Color):
	var key := "ribbon_" + name_
	if not g.primitives.has(key):
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		var idx := PackedInt32Array()
		var colors := PackedColorArray()
		for i in centers.size():
			for sign_x in [-1,1]:
				v.append(centers[i]+Vector3.RIGHT*widths[i]*sign_x*0.5)
				n.append(VIEW.z)
				colors.append(Color.WHITE)
			var j := i*2
			if i:
				idx.append_array(PackedInt32Array([j-2,j-1,j,j,j-1,j+1]))
		g.primitives[key] = G.make_mesh(v,n,idx,colors)
	g.add(key,Vector3.ZERO,ONE,color)

func _river():
	_band(-790,0.13,0.92,1)
	var centers: Array[Vector3] = []
	var widths: Array[float] = []
	for i in 51:
		var u := i/50.0
		var x := 315+sin(u*11-.8)*(51+109*u)-57*sin(u*4)
		centers.append(_p(x,654+u*404,u*32))
		widths.append(17+u*162)
		if i%2 == 1:
			var offset := rng.randf_range(-0.25,0.25)*widths[i]
			g.bud(centers[i]+Vector3(offset,0,3),Vector3(widths[i]*0.26,1+3*u,2),Color("d3ffff"))
	_ribbon("brook",centers,widths,Color("29cef7"))

func _butterflies():
	_band(-370,0.058,1.39)
	for i in (4 if details else 2):
		var anchor := _p([83,439,512,46][i],[489,362,673,224][i])
		var b := _actor("butterfly",anchor,i*1.47)
		var c := Color(["ffbd1f","ff6584","7fe8ff","fff080"][i])
		for side in [-1,1]:
			g.bud(Vector3(side*6,5,0),Vector3(10,15,4),c,-side*0.74)
			g.bud(Vector3(side*4,-3,0),Vector3(7,9,4),c,side*0.68)
		g.bud(Vector3(0,1,0),Vector3(3,10,3),Color("713752"))
		_finish(b)

func _meadow():
	_cloud_banks()
	_band(-1330,0.42,0.58)
	for i in 12:
		var h := 200.0+112.0*sin(i*9.1)
		_blob(-115+i*74,669,142,h,["4299c5","2c9db1","3baec8"][i%3],i*0.5)
	_band(-1100,0.28,0.77)
	_blob(113,756,570,308,"21b985")
	_blob(431,769,543,345,"54c769",24)
	for i in 19:
		var x := -72+i*38
		var y := 636+13*sin(0.017*x)+6*cos(i*4)
		_oak(x,y,22+16*rng.randf(),130)
	_band(-936,0.145,0.92)
	_blob(270,937,1140,574,"9cde37",0,0.12)
	_river()
	_band(-675,0.135,1.04)
	_blob(-50,872,497,385,"88d632")
	_blob(524,901,394,435,"6fc935",11)
	for row in [[136,769,55],[94,731,66],[483,746,80],[381,831,54],[426,777,58]]:
		_oak(row[0],row[1],row[2],108)
	_band(-521,0.068,1.18)
	_oak(-25,805,231)
	_oak(559,850,205)
	_blob(69,1026,498,370,"76d329",84,0.19)
	_blob(485,1037,518,312,"90db37",95,0.18)
	_band(-327,0.035,1.42,3)
	for i in [24,42,58][details]:
		var x := rng.randf_range(-85,625)
		_sprig(x,872+102*rng.randf()+42*sin(x*0.009),i,rng.randf_range(0.57,1.9),i%3==0)
	_butterflies()

func _cascade(x: float, y: float, w: float, h: float, z: float):
	var top := _p(x,y,z)
	for i in 8:
		var xoff := w*(i-3.5)/8
		var col := Color("44d6f5") if i%2 else Color("81edff")
		g.add("loaf",top+Vector3(xoff,-h*0.49,4*sin(i)),Vector3(w/6,h,25),col)
	for i in 11:
		var p := top + Vector3((i-5)*w*0.124,-h+6*cos(i*2),25)
		g.ball(p,Vector3(32,23+14*cos(i*5),27), Color("e6ffff"))

func _palm(x: float, y: float, h: float, side: float):
	var base := _p(x,y)
	var k := h/200
	var a := base
	for i in 9:
		var b := a+Vector3(side*5*sin(i*.36),23,0)*k
		g.rod(a-2*UP,b, (23-i*1.1)*k,Color("934a34"))
		g.rod(a,b-UP*5*k, (24-i*1.1)*k,Color("c97036"))
		a=b
	for i in 13:
		var d := Vector3(cos(i*2.39),0,sin(i*2.39))
		var l := (71+27*sin(i*7.62))*k
		var axis := Basis(UP,-i*2.39)
		var rot := 0.46+sin(i)*0.41
		var mid := a + (d*cos(rot)+UP*sin(rot))*l*0.5
		var c := Color(["149a4d","78d737","10b06b","4ebe42"][i%4])
		g.add("ball",mid,Vector3(l*1.13,17*k,34*k),c,axis*Basis(F,rot))
		g.add("bud",a + (d*cos(rot)+UP*sin(rot))*l + (d-UP)*l*0.15, Vector3(l*0.59,10*k,24*k),c,axis*Basis(F,-0.77))
	for i in 3:
		g.ball(a+Vector3(13*(i-1),-10,13)*k,Vector3(17,25,19)*k,Color("e99028"),(i-1)*0.48)

func _vine(x: float, y: float, length: float, spread: float):
	var last := _p(x,y)
	for i in 16:
		var u := (i+1)/16.0
		var p := _p(x+spread*u+14*sin(6*u),y+length*(u if spread==0 else sin(PI*u)))
		g.rod(last,p+Vector3(0,-2,0),6,Color("146a43"),"column")
		if i%2:
			g.bud(p+Vector3(7,1,1),Vector3(13,28,5),Color("70c936"),.66)
		else:
			g.bud(p+Vector3(-7,-3,1),Vector3(16,23,5),Color("21a452"),-.71)
		last = p

func _jungle():
	_band(-1550,0.44,0.28)
	for i in 10:
		var x := i*88-125
		_blob(x,640,267,720-333*sin(i*7.8),"167b61",i)
		g.add("loaf",_p(x,818,85),Vector3(138,580-371*cos(i*1.19),214),Color("177564"))
	_band(-1230,0.29,0.53)
	_blob(246,841,828,398,"0ca996")
	for i in 9:
		var x := -136+i*99
		var y := 451-65*cos(x*.011)
		g.add("loaf",_p(x,y+249),Vector3(121,499,117),Color("23615e"))
		for j in 3:
			g.ball(_p(x+33*(j-1),y-13*sin(3*i+j),52),Vector3(71,78,87),Color("3eba38") if j%2 else Color("0d9155"))
	_band(-1070,0.19,0.55,1)
	_cascade(118,410,85,368,0)
	_cascade(207,484,35,313,0)
	_cascade(455,420,70,354,0)
	_blob(270,925,1002,315,"17ccc9",35,0.12)
	_band(-862,0.12,0.85)
	for side in [-1,1]:
		var x: float = 270+side*300
		g.rod(_p(x,913),_p(x-side*18,53),133,Color("865035"))
		for i in 4:
			var end := _p(x-side*(74+67*sin(i)),224+i*88)
			g.rod(_p(x,308+i*92),end,41,Color("935235"))
			g.ball(end,Vector3(169,94,105),Color("0a945f"))
			g.ball(end+UP*36,Vector3(106,86,88),Color("37b858"))
		for i in 9:
			g.ball(_p(x-side*(40+85*sin(i+side)),160+i*0.7,3*i),Vector3(155,102+i*11,157),Color("219340") if i%2 else Color("158b55"))
		_palm(x-side*84,827,319,-side)
		_palm(x-side*145,893,188,side)
	_band(-564,0.10,1.08,3)
	for i in 14:
		g.ball(_p(-90+i*58,42+68*cos(i*.49),-60),Vector3(155,166,121),Color("198838") if i%2 else Color("0a753f"))
	_vine(0,105,234,0)
	_vine(62,115,365,0)
	_vine(-52,70,163,336)
	_vine(434,63,269,0)
	_vine(330,15,235,250)
	_vine(517,131,412,0)
	for i in 38:
		var x := -100+751*rng.randf()
		var p := _p(x,920+90*sin(0.006*x),i*1.4)
		g.ball(p,Vector3(53,115+141*rng.randf(),43),Color(["178e4a","70bd29","0aab63"][i%3]),0.68*sin(i))
		if i%2:
			_sprig(x,907+79*sin(0.006*x),i*1.4+45,1.96,true)
	_butterflies()

func _evergreen(x: float, y: float, h: float, z := 0.0):
	var p := _p(x,y,z)
	var k := h/160
	g.rod(p,p+UP*102*k,14*k,Color("755363"))
	for i in 3:
		var at := p+UP*(51+34*i)*k
		var size := Vector3(92-15*i,83-7*i,92-15*i)*k
		g.add("cone",at,size,Color("187d83"))
		g.add("cone",at+UP*14*k,size*0.82,Color("f6fdff"))

func _mountain(x: float, y: float, w: float, h: float):
	var p := _p(x,y)
	var size := Vector3(w,h,w*0.63)
	g.add("shard",p,size,Color("6683b0"))
	g.add("shard",p+UP*h*0.347,size*Vector3(0.407,0.333,0.407),Color("f5fcff"))
	for side in [-1,1]:
		var off := Vector3(w*side*.107,h*.195,w*.092)
		g.add("shard",p+off,size*Vector3(0.118,0.174,0.112),Color("e4f2ff"),Basis(F,PI+side*0.3))

func _alps():
	_band(-1680,0.28,0.25,0,20)
	for pos in [[45,167,119],[524,243,235],[330,387,193],[70,426,327]]:
		_puff(pos[0],pos[1],pos[2])
	_band(-1430,0.44,0.36)
	for i in 7:
		_mountain(i*130-72,631,482+151*sin(i),756+231*cos(i))
	_band(-1060,0.15,0.63)
	_mountain(58,707,623,777)
	_mountain(419,630,550,902)
	_mountain(609,737,404,660)
	_band(-833,0.48,0.72,0,38)
	_puff(26,596,506)
	_puff(373,673,453)
	_puff(558,580,392)
	_band(-660,0.12,0.95)
	_blob(134,892,987,476,"d7eeff",0,0.21)
	_blob(568,882,554,385,"edf7ff",46)
	for i in 26:
		_evergreen(i*36-167,702+sin(i*0.4)*41,59+60*rng.randf(),161)
	_band(-406,0.08,1.23)
	_blob(108,987,743,382,"f4faff",-39,0.19)
	_blob(526,960,620,331,"dcf4ff",-29,0.15)
	for point in [[-55,852,187],[51,874,292],[138,927,122],[438,917,169],[545,888,317]]:
		_evergreen(point[0],point[1],point[2],51)
	for i in 15:
		var p := _p(rng.randf_range(-120,670),922+64*sin(i),109)
		var w := 20+48*rng.randf()
		g.add("slab",p,Vector3(w,w*.68,w*.61),Color("808eaf"))
		g.add("slab",p+UP*w*.28,Vector3(w,10,w*.62),Color("ffffff"))

func _volcano():
	_band(-1555,0.28,0.29,0,-13)
	for pos in [[45,153,254],[169,101,308],[486,190,258],[650,270,300]]:
		_puff(pos[0],pos[1],pos[2],"79506d")
	for i in 9:
		g.add("shard",_p(i*119-214,838),Vector3(501,855+280*sin(i*1.74),360),Color("802f51"))
	_band(-1220,0.083,0.74)
	var crater := _p(193,398,0)
	g.add("peak",crater-UP*292,Vector3(675,588,450),Color("54283e"))
	g.add("disc",crater,Vector3(193,33,138),Color("bb3d2c"))
	g.add("disc",crater+UP*12,Vector3(168,25,120),Color("ff8720"))
	_band(-1120,0.05,0.74,2)
	for i in 5:
		var centers: Array[Vector3] = []
		var widths: Array[float] = []
		for j in 35:
			var u := j/34.0
			var x := 193+((i-2)*(30+91*u)) + (8*sin(j*.64+i)+12*sin(j*0.47+i))*(.5+.5*u)
			centers.append(_p(x,390+u*(444+46*sin(i)),60+129*u))
			widths.append(18+6*cos(i)*sin(j*3.1)+12*u)
		_ribbon("lava%d" % i,centers,widths,Color("ff5317") if i%2 else Color("ff9c18"))
	for i in 13:
		var f := _actor("fragment",_p(193,381,18),i/13.0)
		g.bud(Vector3.ZERO,Vector3(9,18,9),Color("ffbe33"),(i-6)*0.14)
		_finish(f)
	_band(-1022,0.115,0.74)
	for i in 8:
		var cloud := _actor("smoke",_p(185,368),i/8.0)
		for j in 3:
			g.ball(Vector3(29*(j-1),10*sin(j),j*7),ONE*(52+17*sin(i+j)),Color("734a5b").lightened(j*.076))
		_finish(cloud)
	_band(-716,0.155,1.08)
	_blob(264,967,1516,427,"ff592a",-65,.13)
	for i in 11:
		var x := i*68-45
		g.add("shard",_p(x,902),Vector3(219,219+416*pow(absf(x-270)/270,2),142),Color("3a2043"))
	_band(-537,0.048,1.21,2)
	_blob(270,983,1122,335,"ff771d",-60,.1)
	for i in 40:
		g.bud(_p(rng.randf_range(-120,610),rng.randf_range(834,960),24),Vector3(33+56*sin(i)*sin(i),6,9),Color("ffe958"))
	_band(-366,0.05,1.39)
	for i in 16:
		var p := _p(i*53-114,988-112*absf(sin(i*.34)),i*3)
		g.add("slab",p,Vector3(91,83+52*sin(i),83),Color("48233d"),Basis(F,0.26*sin(i)))
		g.add("slab",p+UP*23,Vector3(95,8,90),Color("ff541b"),Basis(F,0.26*sin(i)))

func _aerie(x: float, y: float, s: float):
	var base := _p(x,y)
	g.add("shard",base-UP*55*s,Vector3(139,127,99)*s,Color("8673a9"),Basis(F,PI))
	g.add("slab",base,Vector3(158,24,128)*s,Color("58bc80"))
	g.add("slab",base+UP*7*s,Vector3(153,17,124)*s,Color("b8ed50"))
	_oak(x-16*s,y-15*s,69*s)
	_oak(x+32*s,y-16*s,37*s)
	for i in 6:
		g.bud(base+Vector3(-60+i*24,-8,49)*s,Vector3(27,30+20*sin(i),18)*s,Color("71da42"))
	for i in 4:
		g.add("shard",base+Vector3(67*sin(i*4.4),-108-43*cos(i),34)*s,Vector3(17,26,17)*s,Color("9278c4"),Basis(F,PI+.5*sin(i)))

func _heavens():
	_band(-1690,0.24,0.32,4)
	for i in 7:
		var r := 388-11*i
		var c := Color(["ff696d","ffb344","ffe888","87ef96","55d7f0","7198ff","b678ff"][i])
		var last := _p(448-r,640)
		for j in 1+40:
			var a := PI-j*PI/40
			var end := _p(448+r*cos(a),640-r*sin(a))
			g.rod(last,end,14,c,"column")
			last=end
	_band(-1450,0.17,0.47,0,31)
	for p in [[27,174,257],[566,293,223],[33,466,339],[272,469,119],[526,536,383],[92,633,288]]:
		_puff(p[0],p[1],p[2])
	_band(-1104,0.23,0.72)
	_aerie(422,453,1.44)
	_aerie(76,293,0.61)
	_aerie(106,644,0.94)
	_band(-819,0.12,1.0,0,-37)
	for i in 7:
		_puff(i*137-120,740+22*cos(i*4.64),356,"ffebff",i*24)
	_band(-492,0.044,1.36,0,27)
	for i in 7:
		_puff(i*151-130,852+49*sin(i*4.24),392,"ffffff",i*18)
	for i in 6:
		_puff(i*169-155,992+24*cos(i*5),417,"ffebfb",i*18+80)

func _planet(x: float, y: float, size: float, angle: float, ring: bool):
	var planet := _actor("planet",_p(x,y),angle)
	g.add("planet",Vector3.ZERO,ONE*size, Color("f99049") if ring else Color("8645d6"))
	for i in 4:
		var lat := -0.3+i*0.186
		var diam := sqrt(1.0-4*lat*lat)*size
		var c := Color("ffe198") if ring else Color("e794f0")
		g.add("disc",Vector3(0,lat*size,0),Vector3(diam+4,size*(0.059+0.062*sin(i)*sin(i)),diam+4),c.darkened(0.13*i))
	for i in 6:
		var pos := Vector3(cos(i*3.69),.38*sin(i*7.04),sin(i*3.69)).normalized()
		g.bud(pos*size*.48,Vector3(.19,.084,.144)*size,Color("ffde89") if ring else Color("ad59dd"))
	_finish(planet)
	if ring:
		# Tilt the orbital plane toward the camera. The globe occludes its back.
		var rot := VIEW*Basis(F,angle)*Basis(Vector3.RIGHT,0.29)
		for i in 3:
			g.add("ring",_p(x,y),Vector3(1.83+i*.13,0.45,1.83+i*.13)*size,Color(["ffeeb5","e58370","ffd691"][i]),rot)

func _space():
	_band(-1580,0.08,0.39)
	_planet(421,258,132,.34,true)
	_planet(66,525,88,-0.43,false)
	_band(-1180,0.075,0.59)
	var earth := _actor("planet",_p(285,1174),0.14)
	g.add("planet",Vector3.ZERO,ONE*962,Color("318aee"))
	for i in 40:
		var theta := TAU*i/40
		var lat := 0.79+0.39*sin(i*1.84)
		var d := Vector3(cos(theta)*cos(lat),sin(lat),sin(theta)*cos(lat))
		g.add("ball",d*478,Vector3(124+48*sin(i*1.37),27,133),Color("45cb9c") if i%3 else Color("9edc63"),Basis(Quaternion(UP,d)))
	for i in 65:
		var a := i*2.39
		var b := 0.49+0.78*rng.randf()
		var dir := Vector3(cos(a)*cos(b),sin(b),sin(a)*cos(b))
		g.add("bud",dir*495,Vector3(124,13,22+26*rng.randf()),Color("e7fbff"),Basis(Quaternion(UP,dir)))
	g.ball(UP*472,Vector3(325,53,304),Color("ffffff"))
	_finish(earth)
	_band(-599,0.096,1.12)
	for i in (12 if details else 6):
		var rock := _actor("rock",_p(rng.randf_range(-72,625),rng.randf_range(140,828)),i*4.34)
		var s := 10+33*rng.randf()
		g.add("soil",Vector3.ZERO,Vector3(1.2,0.98,1)*s,Color("79677f"))
		g.add("slab",Vector3(.31,.1,.23)*s,Vector3(.69,.78,.72)*s,Color("896c7d"))
		_finish(rock)
