extends RefCounted

# Models share unit primitives. Dimensions below are diameters in game units.
# A static band of scenery is submitted once per primitive, not once per leaf.
const UP := Vector3.UP
const ONE := Vector3.ONE
const VIEW := Basis(Vector3.RIGHT, -0.29)
var detail: int
var primitives := {}
var batches := {}
var basis := Basis.IDENTITY
var offset := Vector3.ZERO

func _init(quality: int, library: Dictionary):
	detail = quality
	primitives = library

static func point(x: float, y: float, z := 0.0) -> Vector3:
	return VIEW * Vector3(x - 270, 480 - y, z)

func origin(center := Vector3.ZERO, rotation := Basis.IDENTITY):
	offset = center
	basis = rotation

func _round_mesh(exponent: float, taper: float, rough: float) -> ArrayMesh:
	# A bevelled superellipse. The top plane is continuous, including over
	# the two rounded ends. Closed rings share normals along the bevel.
	var segments: int = [16, 24, 32][detail]
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	# radius, height, normal.y, local occlusion
	var rings := [[0.0,0.5,1.0,1.0],[0.87,0.5,1.0,1.0],[0.963,0.424,0.67,1.0],
			[1.0,0.225,0.0,0.98],[taper,-0.23,-0.32,0.95],
			[taper*0.91,-0.455,-0.82,0.84],[0.0,-0.5,-1.0,0.74]]
	for row in rings.size():
		var ring: Array = rings[row]
		for i in segments:
			var a := TAU * i / segments
			var x := cos(a)
			var z := sin(a)
			var k := 1.0 + rough * (sin(5*a+0.9)+0.7*cos(9*a))
			var r: float = ring[0] * k * 0.5
			vertices.append(Vector3(r*signf(x)*pow(absf(x),exponent),ring[1],r*signf(z)*pow(absf(z),exponent)))
			var normal := Vector3(signf(x)*pow(absf(x),2.0-exponent),0,signf(z)*pow(absf(z),2.0-exponent)).normalized()
			normal *= sqrt(1.0 - ring[2]*ring[2])
			normal.y = ring[2]
			normals.append(normal)
			colors.append(Color(ring[3],ring[3],ring[3]))
			if row:
				var p := (row-1)*segments+i
				var q := (row-1)*segments+(i+1)%segments
				indices.append_array(PackedInt32Array([p,p+segments,q, q,p+segments,q+segments]))
	return make_mesh(vertices,normals,indices,colors)

static func make_mesh(vertices: PackedVector3Array, normals: PackedVector3Array, indices: PackedInt32Array, colors: PackedColorArray) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result

func mesh(key: String) -> Mesh:
	if key in primitives:
		return primitives[key]
	var result: Mesh
	match key:
		"ball","bud","planet":
			var sphere := SphereMesh.new()
			sphere.radial_segments = {"ball":[9,12,16], "bud":[6,8,10], "planet":[20,28,40]}[key][detail]
			sphere.rings = maxi(2,int(sphere.radial_segments*0.5)-1)
			result = sphere
		"cone","trunk","column","shard","peak":
			var cylinder := CylinderMesh.new()
			cylinder.height = 1.0
			cylinder.radial_segments = 6 if key == "shard" else [8,12,16][detail]
			cylinder.top_radius = {"column":0.5, "cone":0.012, "trunk":0.335, "peak":0.135, "shard":0.025}[key]
			cylinder.rings = 0
			result = cylinder
		"loaf":
			result = _round_mesh(0.52,0.96,0)
		"slab":
			result = _round_mesh(0.48,0.77,0.028)
		"soil":
			result = _round_mesh(0.72,0.66,0.051)
		"disc":
			result = _round_mesh(1.0,0.97,0.0)
		"ring":
			var torus := TorusMesh.new()
			torus.outer_radius = 0.5
			torus.inner_radius = 0.446
			torus.rings = 48
			torus.ring_segments = 8
			result = torus
		_:
			result = BoxMesh.new()
	primitives[key] = result
	return result

func add(key: String, p: Vector3, size: Vector3, color: Color, rotation := Basis.IDENTITY):
	if not batches.has(key):
		batches[key] = []
	var tr := Transform3D(basis * rotation.scaled_local(size),offset + basis * p)
	batches[key].append([tr,color])

func ball(p: Vector3, size: Vector3, color: Color, roll := 0.0):
	add("bud" if size.length_squared() < 1150 else "ball",p,size,color,Basis(Vector3.BACK,roll))

func bud(p: Vector3, size: Vector3, color: Color, roll := 0.0):
	add("bud",p,size,color,Basis(Vector3.BACK,roll))

func rod(a: Vector3, b: Vector3, width: float, color: Color, kind := "trunk"):
	var d := b - a
	if d.length_squared() < 0.0001:
		return
	add(kind,(a+b)*0.5, Vector3(width,d.length(),width),color,Basis(Quaternion(UP,d.normalized())))

func flush(parent: Node3D, mat: Material):
	for key in batches:
		var list: Array = batches[key]
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.mesh = mesh(key)
		batch.instance_count = list.size()
		for i in list.size():
			batch.set_instance_transform(i,list[i][0])
			batch.set_instance_color(i,list[i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = batch
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(node)
	batches.clear()

# One reusable, vertex-tinted mesh per interactive model. Only bake once
# when its level of detail changes. Resetting a platform allocates no meshes.
func bake() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()
	for key in batches:
		var arrays := mesh(key).surface_get_arrays(0)
		var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var ns: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		for pair in batches[key]:
			var tr: Transform3D = pair[0]
			var color: Color = pair[1]
			var start := vertices.size()
			vertices.append_array(tr * points)
			var normal_matrix := tr.basis.inverse().transposed()
			for i in ns.size():
				var n := (normal_matrix * ns[i]).normalized()
				normals.append(n)
				var shade := 0.87 + 0.13 * n.y
				colors.append(Color(color.r*shade,color.g*shade,color.b*shade,color.a))
			for i in faces:
				indices.append(start+i)
	batches.clear()
	return make_mesh(vertices,normals,indices,colors)
