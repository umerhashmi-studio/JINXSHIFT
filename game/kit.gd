extends Node3D

const INK = "141c35"
const ARMOR = "334260"
const EDGE = "637590"
const RED = "cd2334"
const WHITE = "ebdeca"
const MINT = "+5affdc"
const GOLD = "+ffb344"
const PINK = "+ff4355"
const VIOLET = "+c083ff"
const UP = Vector3.UP
const ZERO = Vector3.ZERO

static var mats = {}
static var shapes = {}

func group(parent, at=ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = at
	return n

func paint(code):
	if code is Material:
		return code
	if not mats.has(code):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(code.trim_prefix("+"))
		if code.begins_with("+"):
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		else:
			m.roughness = 0.52
			m.metallic = 0.12
		mats[code] = m
	return mats[code]

func piece(parent, at, dims, color, kind="box"):
	if not shapes.has(kind):
		var source
		match kind:
			"box": source = BoxMesh.new()
			"orb":
				source = SphereMesh.new()
				source.radial_segments = 16
				source.rings = 10
			_:
				source = CylinderMesh.new()
				source.height = 1
				source.radial_segments = 12
				if kind == "taper":
					source.top_radius = 0.34
		shapes[kind] = source
	var n = MeshInstance3D.new()
	n.mesh = shapes[kind]
	n.material_override = paint(color)
	n.scale = dims
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	n.position = at
	return n

func ball(p,x,y,z,w,h,d,c):
	return piece(p,Vector3(x,y,z),Vector3(w,h,d),c,"orb")

func box(p,x,y,z,w,h,d,c):
	return piece(p,Vector3(x,y,z),Vector3(w,h,d),c)

func link(n,a,b,width,depth=0.0):
	var u = b-a
	var y = u.normalized()
	var x = y.cross(Vector3.BACK if abs(y.z)<0.95 else Vector3.RIGHT).normalized()
	n.transform = Transform3D(Basis(x*width,y*max(0.001,u.length()),x.cross(y)*(depth if depth else width)),(a+b)*0.5)

func rod(p,a,b,w,c,kind="tube"):
	var n = piece(p,ZERO,Vector3.ONE,c,kind)
	link(n,a,b,w)
	return n

func label3(p,at,caption,tint,scale_px=0.012):
	var l = Label3D.new()
	l.font = preload("res://art/BarlowCondensed_700Bold_Italic.ttf")
	l.text = caption
	l.font_size = 76
	l.pixel_size = scale_px
	l.modulate = Color(tint.trim_prefix("+"))
	l.outline_size = 8
	l.shaded = false
	l.double_sided = false
	p.add_child(l)
	l.position = at
	return l

# Consolidate repeated geometry within one visibility zone.
func batch(root):
	var buckets = {}
	for n in root.get_children():
		if n is MeshInstance3D:
			var key = [n.mesh,n.material_override]
			if not buckets.has(key):
				buckets[key] = []
			buckets[key].append(n)
	for pair in buckets:
		var items = buckets[pair]
		if items.size()<3:
			continue
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pair[0]
		mm.instance_count = items.size()
		for i in items.size():
			mm.set_instance_transform(i,items[i].transform)
			items[i].free()
		var obj = MultiMeshInstance3D.new()
		obj.multimesh = mm
		obj.material_override = pair[1]
		obj.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(obj)

func halo(root,pos,size_m,color,power=0.46):
	var n = MeshInstance3D.new()
	var mat = ShaderMaterial.new()
	mat.shader = preload("res://game/halo.gdshader")
	var c = Color(color.trim_prefix("+"))
	c.a = power
	mat.set_shader_parameter("glow",c)
	var quad = QuadMesh.new()
	quad.size = Vector2.ONE*size_m
	n.mesh = quad
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
	n.position = pos
