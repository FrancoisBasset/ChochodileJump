extends SceneTree

const Art = preload("res://scripts/art.gd")
var art := Art.new()

func _initialize():
	call_deferred("_capture")

func _capture():
	DirAccess.make_dir_recursive_absolute("res://build/screens")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(1050,1120)
	root.add_child(art)
	art.draw.connect(_poses)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png("res://build/screens/poses.png")
	quit(0 if result == OK else 1)

func _poses():
	art.draw_rect(Rect2(0,0,1050,1120),Color("8ddbf0"))
	for i in 9:
		art.hero(Vector2(175+350*(i%3),340+365*floori(i/3.0)),i,310)
