extends SceneTree

# Extract the tagged renderer first (build/ is excluded from the game):
# git show v1.1.0:scripts/art.gd > build/art_v11.gd
const Art = preload("res://scripts/art.gd")
const CENTERS := [Vector2(285,216),Vector2(679,268),Vector2(1090,207),
	Vector2(253,583),Vector2(657,585),Vector2(1079,594),Vector2(252,1012),
	Vector2(684,995),Vector2(1060,1025)]
const TITLES := ["Repos","Réception","Décollage","Montée","Sommet du saut","Descente","Chute","Propulsion","Défaite"]
var sheet := Art.new()
var views: Array[SubViewport] = []
var side := 1

func _initialize():
	call_deferred("_render")

func _render():
	if not FileAccess.file_exists("res://build/art_v11.gd"):
		push_error("Référence manquante. Extraire scripts/art.gd du tag v1.1.0.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute("res://build/screens")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1776,1380)
	for renderer in [load("res://build/art_v11.gd").new(), Art.new()]:
		var view := SubViewport.new()
		views.append(view)
		view.size = Vector2i(2100,2250)
		view.transparent_bg = true
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
		root.add_child(view)
		view.add_child(renderer)
		renderer.draw.connect(_atlas.bind(renderer))
	root.add_child(sheet)
	sheet.draw.connect(_compose)
	for direction in [1,-1]:
		side = direction
		for view in views:
			view.get_child(0).queue_redraw()
			view.render_target_update_mode = SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		sheet.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var path := "res://build/screens/visages-%s.png" % ("droite" if side==1 else "gauche")
		if root.get_texture().get_image().save_png(path)!=OK:
			quit(1)
			return
	side = 1
	root.size = Vector2i(1260,910)
	sheet.draw.disconnect(_compose)
	sheet.draw.connect(_detail)
	for view in views:
		view.get_child(0).queue_redraw()
		view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await process_frame
	await RenderingServer.frame_post_draw
	sheet.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var saved := root.get_texture().get_image().save_png("res://build/screens/dent.png")
	quit(0 if saved==OK else 1)

func _detail():
	sheet.draw_rect(Rect2(0,0,1260,910),Color("19264a"))
	sheet.words("CHOCHODILE JUMP",50,55,43,Color("ffde62"),0,Color.WHITE,false,1)
	sheet.words("Sommet du saut",1210,54,30,Color.WHITE,0,Color.WHITE,true,-1)
	var src: Rect2 = Art.FRAMES[4]
	var feet := _feet(4)
	var offset := Vector2(-src.size.x*.5,-src.size.y)
	var mouth: Vector2 = feet+(CENTERS[4]-src.position+offset)*2
	for j in 2:
		var x := 325+610*j
		var draw_from := views[j].get_texture()
		sheet.box(Rect2(x-292,105,584,773),Color("d9edf1") if j==0 else Color("96edde"),31)
		sheet.words("v1.1.0" if j==0 else "v1.2.0",x,151,35,Art.INK)
		var dest := Rect2(Vector2(x,503)+offset,src.size)
		sheet.draw_texture_rect_region(draw_from,dest,Rect2(feet+offset*2,src.size*2))
		sheet.box(Rect2(x-271,522,542,332),Art.INK,17)
		sheet.draw_texture_rect_region(draw_from,Rect2(x-265,528,530,320),Rect2(mouth-Vector2(132,80)+Vector2(0,5),Vector2(265,160)))

func _feet(i: int) -> Vector2:
	return Vector2(350+700*(i%3),685+750*floori(i/3.0))

func _atlas(renderer: Node2D):
	for i in 9:
		renderer.hero(_feet(i),i,620,side)

func _compose():
	sheet.draw_rect(Rect2(0,0,1776,1380),Color("19264a"))
	sheet.words("CHOCHODILE JUMP",54,53,43,Color("ffde62"),0,Color.WHITE,false,1)
	sheet.words("Avant et après   /   Regard vers la "+("droite" if side==1 else "gauche"),1720,51,28,Color.WHITE,0,Color.WHITE,true,-1)
	for i in 9:
		var origin := Vector2(28+580*(i%3),100+418*floori(i/3.0))
		sheet.box(Rect2(origin,Vector2(560,396)),Color("fff7e6"),28)
		sheet.words(TITLES[i],origin.x+280,origin.y+31,27,Art.INK)
		var src: Rect2 = Art.FRAMES[i]
		var offset := Vector2(-src.size.x*.5,-src.size.y)
		if i==7:
			offset += Vector2(-20,32)
		var mouth: Vector2 = _feet(i)+(CENTERS[i]-src.position+offset)*Vector2(2*side,2)
		for j in 2:
			var at := origin+Vector2(145+270*j,172)
			sheet.box(Rect2(at-Vector2(128,112),Vector2(256,224)),Color("d9edf1") if j==0 else Color("96edde"),16)
			sheet.words("v1.1.0" if j==0 else "v1.2.0",at.x,origin.y+81,21,Art.INK)
			sheet.draw_texture_rect_region(views[j].get_texture(),Rect2(at-Vector2(128,68),Vector2(256,172)),Rect2(mouth-Vector2(128,86),Vector2(256,172)))
		sheet.hero(origin+Vector2(280,381),i,85,side)
		sheet.words("En jeu",origin.x+200,origin.y+340,18,Art.INK,0,Art.INK,true,-1)
