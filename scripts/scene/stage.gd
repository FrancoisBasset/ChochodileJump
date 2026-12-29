extends Node3D

const Rules = preload("res://resources/rules.gd")
const Run = preload("res://scripts/run.gd")
const G = preload("res://scripts/scene/geometry.gd")
const Islands = preload("res://scripts/scene/islands.gd")
const Landscape = preload("res://scripts/scene/landscape.gd")
const VIEW := G.VIEW
const SKY := Landscape.SKY
const SKY_SHADER = preload("res://shaders/sky.gdshader")
const TRANSITION_SHADER = preload("res://shaders/transition.gdshader")
var game
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var sky := MeshInstance3D.new()
var veil := MeshInstance3D.new()
var scenery: Landscape
var terrain: Islands
var weather := CPUParticles3D.new()
var blocks: Array[MeshInstance3D] = []
var shrapnel: Array[MeshInstance3D] = []
var library := {}
var env := Environment.new()
var quality := -1
var area := -1
var last_size := Vector2.ZERO
var lean := 0.0
var broken_at := -5.0
var broken_pos := Vector2.ZERO

func _ready():
	var world := WorldEnvironment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("7bdcf8")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("eceafa")
	env.ambient_light_energy = 0.46
	world.environment = env
	add_child(world)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_HEIGHT
	camera.near = 10
	camera.far = 4900
	camera.transform = Transform3D(VIEW,VIEW.z*2000)
	add_child(camera)
	camera.current = true
	sun.rotation_degrees = Vector3(-48,-34,0)
	sun.light_energy = 0.63
	sun.shadow_opacity = 0.34
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 2260
	sun.shadow_blur = 1.3
	add_child(sun)
	_plane(sky,SKY_SHADER,-2100)
	_plane(veil,TRANSITION_SHADER,-160)
	add_child(weather)
	weather.local_coords = true
	weather.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 12:
		var b := MeshInstance3D.new()
		b.visible = false
		shrapnel.append(b)
		add_child(b)

func _plane(node: MeshInstance3D, shader: Shader, depth: float):
	node.transform = Transform3D(VIEW,VIEW.z*depth)
	node.mesh = QuadMesh.new()
	var mat := ShaderMaterial.new()
	mat.shader = shader
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _configure(level: int):
	quality = level
	var viewport := get_viewport()
	viewport.msaa_3d = Viewport.MSAA_2X if level == 2 else Viewport.MSAA_DISABLED
	_resolution()
	sun.shadow_enabled = level == 2
	library.clear()
	area = -1
	terrain = Islands.new(quality,library)
	var pieces := G.new(quality,library)
	for i in shrapnel.size():
		var b := shrapnel[i]
		b.mesh = pieces.mesh("slab")
		var mat: StandardMaterial3D = terrain.lit.duplicate()
		mat.albedo_color = Color("afa1a0") if i%2 else Color("756781")
		b.material_override = mat
		b.visible = false

func _resolution():
	# Cap the cost of the 3D pass on high-density phones. Sprites and HUD
	# remain at full device resolution irrespective of this choice.
	var width := maxi(1,DisplayServer.window_get_size().x)
	var target: float = [490,720,1080][quality]
	get_viewport().scaling_3d_scale = clampf(target / width,0.41,1.0)

func _at(x: float, y: float, z := 0.0) -> Vector3:
	return VIEW * Vector3(x-270,game.h*0.5-y,z)

func _weather():
	weather.emitting = false
	weather.visible = area in [1,2,3]
	if not weather.visible:
		return
	var leaves := area == 1
	var sparks := area == 3
	weather.transform = Transform3D(VIEW,Vector3.ZERO)
	weather.position = VIEW.z * -225
	weather.mesh = terrain.g.mesh("bud")
	var color := Color("bded54") if leaves else (Color("ffc244") if sparks else Color.WHITE)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	weather.material_override = mat
	weather.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	weather.emission_box_extents = Vector3(last_size.x * .64,last_size.y*0.62,24)
	weather.amount = [18,37,40 if leaves else 68][quality]
	weather.lifetime = 4.0
	weather.preprocess = 2.0
	weather.direction = Vector3(0,1 if sparks else -1,0)
	weather.spread = 32
	weather.initial_velocity_min = 42
	weather.initial_velocity_max = 114
	weather.gravity = Vector3(13,0,0)
	weather.scale_amount_min = 3.0 if leaves else 1.5
	weather.scale_amount_max = 10 if leaves else 5
	weather.angular_velocity_max = 120
	weather.angular_velocity_min = -60
	weather.emitting = true
	weather.restart()

func _background(altitude: int, t: float, peak: float, playing: bool):
	var next := Rules.biome(altitude)
	var prev := maxi(0,next-1)
	var s := smoothstep(0,90,altitude - Rules.LEVELS[next]) if next else 1.0
	var zone := next if s >= 0.5 else prev
	if area != zone:
		area = zone
		if scenery:
			scenery.free()
		scenery = Landscape.new()
		scenery.build(area,quality,library)
		add_child(scenery)
		_weather()
	weather.speed_scale = 0.0 if playing and game.screen != "play" else 1.0
	scenery.advance(t,peak,lean,game.h,last_size.x,playing)
	var a: Array = SKY[prev]
	var b: Array = SKY[next]
	var sky_mat: ShaderMaterial = sky.material_override
	for i in 4:
		sky_mat.set_shader_parameter(["zenith","horizon","glow","sunlight"][i],Color(a[i]).lerp(Color(b[i]),s))
	sky_mat.set_shader_parameter("rays",lerpf(a[8],b[8],s))
	sky_mat.set_shader_parameter("sun_at",Vector2(a[6],a[7]).lerp(Vector2(b[6],b[7]),s))
	sky_mat.set_shader_parameter("time_s",t)
	sky_mat.set_shader_parameter("space",s if next==5 else 0.0)
	veil.visible = s>0 and s<1
	if veil.visible:
		veil.material_override.set_shader_parameter("amount",sin(s*PI))
		veil.material_override.set_shader_parameter("mist", Color(a[4]).lerp(Color(b[4]),s).lightened(.28))
	sun.light_color = Color(a[5]).lerp(Color(b[5]),s)
	if area == 3:
		terrain.lava.emission_energy_multiplier = 0.22+sin(t*5.6)*0.12

func shatter(where: Vector2):
	if quality < 0:
		return
	broken_at = game.run.time
	broken_pos = where

func _animate_fragments(run: Run):
	var age := run.time-broken_at if run else -1.0
	for i in shrapnel.size():
		var chunk := shrapnel[i]
		chunk.visible = age >= 0 and age < 0.58 and i < 6+quality*3
		if not chunk.visible:
			continue
		var p := broken_pos+Vector2((i-5.5)*9+sin(i*4.77)*134*age, -12+age*(146*sin(i*7.14)-615*age))
		chunk.position = _at(p.x,game.h+run.camera-p.y,24)
		chunk.basis = Basis(Vector3.BACK,age*(i-6)*2.1).scaled_local(Vector3(21,15,12)*(1.0-age/0.58))

func _block(index: int, kind: int, p: Vector2, width: float, bounce := 0.0, life := 1.0):
	if index == blocks.size():
		var new_model := MeshInstance3D.new()
		blocks.append(new_model)
		add_child(new_model)
	var model := blocks[index]
	model.visible = true
	if model.mesh != terrain.models[kind]:
		model.mesh = terrain.models[kind]
		model.material_override = terrain.material(kind)
	var base := 304.0 if kind == Islands.HOME else 140.0
	var compression := sin(bounce*PI)*0.28
	var scale_x := width / base
	var drop := 4*compression + (1.0-life)*15.0
	model.position = _at(p.x,p.y+drop)
	model.scale = Vector3(scale_x*(1.0+compression*0.1),1.0-compression,1.0)*maxf(0.002,life)

func sync():
	if not is_node_ready():
		return
	var run: Run = game.run
	if quality != game.profile.data.quality:
		_configure(game.profile.data.quality)
	var dimensions := Vector2(540+game.position.x*2/game.scale.x,game.h)
	if last_size != dimensions:
		last_size = dimensions
		_resolution()
		camera.size = game.h
		sky.mesh.size = dimensions+Vector2.ONE*4
		veil.mesh.size = sky.mesh.size
		sky.material_override.set_shader_parameter("dimensions",dimensions)
		if area >= 0:
			_weather()
	var t: float = run.time if run else game.clock
	# A periodic function avoids a jump in the parallax at the wrap seam.
	lean = -12.0*sin((run.pos.x-270)*TAU/540) if run else 8.0*sin(t*0.51)
	_background(run.score if run else 0,t,run.peak if run else 0.0,run != null)
	var count := 0
	if run:
		for p in run.route.platforms:
			var y: float = game.h+run.camera-p.y
			if p.fade <= 0 or y < -70 or y > game.h+38:
				continue
			_block(count,p.kind,Vector2(p.x,y),p.width,p.bounce,p.fade)
			count += 1
	else:
		broken_at = -5.0
		var ground: float = game.home_ground()
		_block(0,Islands.HOME,Vector2(270,ground),304)
		count = 1
	for i in range(count,blocks.size()):
		blocks[i].visible = false
	_animate_fragments(run)
