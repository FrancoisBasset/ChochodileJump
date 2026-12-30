extends SceneTree

# Render the same animated character and jaw detail as the game at an
# oversized resolution. The adaptive icon respects Android's 66 dp safe zone.
const Art = preload("res://scripts/art.gd")
var art := Art.new()
var viewport := SubViewport.new()
var layer := ""

func _initialize():
	call_deferred("_render")

func _render():
	viewport.transparent_bg = true
	viewport.size = Vector2i(864,864)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	viewport.add_child(art)
	art.scale = Vector2.ONE*2
	art.draw.connect(_compose)
	for name_ in ["icon","foreground","background","mono"]:
		layer = name_
		art.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var frame := viewport.get_texture().get_image()
		var width := 192 if name_=="icon" else 432
		frame.resize(width,width,Image.INTERPOLATE_LANCZOS)
		if name_ == "mono":
			for x in width:
				for y in width:
					frame.set_pixel(x,y,Color(1,1,1,frame.get_pixel(x,y).a))
		var result := frame.save_png("res://assets/ui/"+name_+".png")
		if result != OK:
			push_error("Échec du rendu de l’icône " + name_)
			quit(1)
			return
	quit()

func _compose():
	var center := Vector2(216,216)
	if layer in ["background","icon"]:
		art.gradient_box(Rect2(-4,-4,440,440),Color("2462dd"),Color("16d7e4"),3)
		art.halo(center,484,484,Color("d8ffefc3"))
		for i in 12:
			var a := TAU*i/12
			var tri := PackedVector2Array([center,center+Vector2.from_angle(a)*310,center+Vector2.from_angle(a+.26)*310])
			art.draw_polygon(tri,PackedColorArray([Color("dafff98a"),Color("ffffff00"),Color("ffffff00")]))
	if layer in ["foreground","icon"]:
		var size := 384 if layer=="icon" else 241
		art.star(center+Vector2(0.319,-0.28)*size,.086*size,Color("ffcc29"))
		art.star(center+Vector2(-.364,-.152)*size,.055*size)
		art.hero(center+Vector2(-.018,.475)*size,4,size,1,-.068)
	if layer == "mono":
		art.hero(center+Vector2(-3,124),4,255)
