extends RefCounted

const Geometry = preload("res://scripts/scene/geometry.gd")
const Tile = preload("res://resources/rules.gd").Tile
const HOME := 7
const UP := Vector3.UP
const ONE := Vector3.ONE
const F := Vector3.BACK
var models: Array[Mesh] = []
var lit := StandardMaterial3D.new()
var ice := StandardMaterial3D.new()
var lava := StandardMaterial3D.new()
var g: Geometry

func _init(detail: int, library: Dictionary):
	g = Geometry.new(detail,library)
	lit.vertex_color_use_as_albedo = true
	lit.vertex_color_is_srgb = true
	lit.roughness = 0.79
	lit.cull_mode = BaseMaterial3D.CULL_DISABLED
	ice = lit.duplicate()
	ice.roughness = 0.19
	ice.metallic = 0.17
	ice.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ice.albedo_color.a = 0.89
	ice.cull_mode = BaseMaterial3D.CULL_BACK
	lava = lit.duplicate()
	lava.emission_enabled = true
	lava.emission = Color("ff4500")
	lava.emission_energy_multiplier = 0.15
	for kind in 8:
		match kind:
			Tile.GRASS, HOME:
				_grass(kind == HOME)
			Tile.ICE:
				_ice()
			Tile.CRACKED:
				_rock()
			Tile.CLOUD:
				_cloud()
			Tile.WOOD:
				_raft()
			Tile.VOLCANO, Tile.MAGMA:
				_volcano(kind == Tile.MAGMA)
		models.append(g.bake())

func material(kind: int) -> StandardMaterial3D:
	if kind == Tile.ICE:
		return ice
	if kind == Tile.MAGMA:
		return lava
	return lit

func _grass(home: bool):
	var w := 304.0 if home else 140.0
	var depth := 168.0 if home else 54.0
	var th := 2.0 if home else 1.0
	g.add("soil", Vector3(0,-18*th,0),Vector3(w*0.94,22*th,depth*0.92), Color("a35338"))
	g.add("soil", Vector3(0,-14*th,0),Vector3(w*0.972,15*th,depth*0.96), Color("df8941"))
	for i in (13 if home else 5):
		var angle := i*2.35
		var point := Vector3(sin(angle)*w*0.331,-19*th,(0.24+0.12*cos(angle))*depth)
		g.bud(point,Vector3(14+i%6,10+i%4,11)*th,Color("d37b43") if i%2 else Color("af5b3e"))
	g.add("slab",Vector3(0,-9.6*th,0),Vector3(w,10*th,depth),Color("237439"))
	g.add("loaf",Vector3(0,-4.7*th,0),Vector3(w,10*th,depth),Color("63ce3a"))
	for i in (16 if home else 9):
		var f := i / (15.0 if home else 8.0)
		var x := (f-0.5)*w*0.88
		var front := pow(1.0 - pow(absf(2*x/w),4),0.25)*0.46*depth
		var n := 10.0+sin(7.7*i)*3
		g.bud(Vector3(x,-8*th,front-1),Vector3(18,n,7)*th,Color("48ad25") if i%2 else Color("61be2c"))
	for side in [-1,1]:
		var root := Vector3(side*w*0.38,1,-depth*0.2)
		for j in 3:
			var size := Vector3(5,12+5*cos(3*j),4)*th
			g.bud(root+Vector3((j-1)*4*th,3*th,0),size,Color("48c53b") if j%2 else Color("79dc21"),0.74*(1-j))
		if home:
			for i in 3:
				_flower(root+Vector3(-side*(8+13*i),2,i*10),[1.2,0.77,0.86][i], [Color("fff9e0"),Color("ff5285"),Color("ffac2f")][i])
			for i in 5:
				var p := Vector3(side*(78+i*10),-16*th-i*2.1,60-i*2)
				g.bud(p,Vector3(13,20,7),Color("4cb942"),side*0.63)
			for i in 2:
				var p := Vector3(side*(116-20*i),6,9)
				g.bud(p,Vector3(30,18,23)*(0.72+i*0.14),Color("b8a18e"))
		elif side == 1 and g.detail > 0:
			_flower(root+Vector3(-8,0,3),0.47,Color("fffadb"))

func _flower(root: Vector3, size: float, color: Color):
	var center := root + Vector3(3,19,1)*size
	g.rod(root,center,3*size,Color("37953a"))
	for i in 5:
		var theta := TAU*i/5
		g.bud(center+Vector3(cos(theta),sin(theta),0)*6*size,Vector3(8,9,5)*size,color,theta)
	g.bud(center + F*3.4*size, ONE*8*size, Color("ffb01d"))

func _ice():
	g.add("loaf",Vector3(0,-12,0),Vector3(140,23,51),Color("31c6f7"))
	g.add("loaf",Vector3(0,-4,0),Vector3(140,8,52),Color("c0fdff"))
	for i in 11:
		var p := Vector3(i*11.6 - 58,-19+3*cos(i*2),11)
		var tint := Color("58dbfc") if i%2 else Color("8affe9")
		g.add("shard",p,Vector3(18,16+18*absf(sin(i*2)),19),tint,Basis(F,PI+0.19*sin(i)))
	for i in [-1,1]:
		g.rod(Vector3(i*36,-16,26),Vector3(i*36+11,-6,26),3,Color("ffffff"),"column")

func _rock():
	g.add("slab",Vector3(0,-13,0),Vector3(138,24,52),Color("81778a"))
	g.add("slab",Vector3(0,-5,0),Vector3(140,10,53),Color("b8a398"))
	for x in [-42,15]:
		var p := Vector3(x,1,-21)
		for off in [Vector3(-9,0,20),Vector3(13,0,3),Vector3(-11,0,24),Vector3(11,-8,2),Vector3(-8,-9,-5),Vector3(6,-6,-2)]:
			g.rod(p,p+off,4,Color("473451"),"column")
			p += off

func _cloud():
	g.ball(Vector3(0,-15,0),Vector3(138,26,52),Color("c1dff6"))
	for i in 7:
		var x := (i-3)*17.0
		var r := 32.0+cos(3*i)*5.0
		g.ball(Vector3(x,-12,9*sin(2*i)),Vector3(37,r,45),Color("fbfeff"))
		g.bud(Vector3(x,-15,19),Vector3(25,r*0.57,22),Color("ecfaff"))

func _raft():
	for i in 3:
		var z := (i-1)*17.6
		g.add("loaf",Vector3(0,-9,z),Vector3(140,18,17),[Color("cc713d"),Color("eba044"),Color("ec9646")][i])
	for x in [-52,52]:
		for i in [-1,1]:
			g.add("loaf",Vector3(x+3*i,-10,0),Vector3(5,24,58),Color("63344b"))
			g.bud(Vector3(x+3*i,-11,28),ONE*4.5,Color("f8c556"))
		for i in 2:
			var end := Vector3(x*0.65,-11,26)
			g.rod(end,end+Vector3(-signf(x)*9,(i*2-1)*6,0),4,Color("fff5bf"),"column")

func _volcano(danger: bool):
	g.add("slab",Vector3(0,-18,0),Vector3(137,20,51),Color("452b50"))
	g.add("loaf",Vector3(0,-10,0),Vector3(140,14,54),Color("ff5127") if danger else Color("ff9626"))
	g.add("slab",Vector3(0,-4,0),Vector3(140,8,53),Color("aa2638") if danger else Color("7b3d51"))
	for i in 6:
		g.add("shard", Vector3(-52+21*i,-13,25),Vector3(16,19-5*cos(i),7), Color("ffb627") if danger else Color("ffe963"), Basis(F,PI-0.26))
		if danger:
			g.add("cone",Vector3(-52+21*i,10,1),Vector3(21,27,24),Color("ff4726"))
			g.add("cone",Vector3(-52+21*i,15,1),Vector3(13,18,14),Color("ffec88"))
	if not danger:
		g.add("disc", Vector3(0,0,1),Vector3(91,5,45),Color("ffb630"))
		for x in [-1,1]:
			for y in [0,-9]:
				g.rod(Vector3(0,y,30),Vector3(11*x,y-6,30),5,Color("fff7ce"),"column")
