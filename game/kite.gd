extends "res://game/kit.gd"

var trunk
var hips
var hood
var sword
var wings = []
var legs = []
var arms = []
var phase = 0.0
var clock = 0.0
var stride = 0.0
var crouch = 0.0
var lean = 0.0

func dress(enemy=false):
	hips = group(self)
	trunk = group(hips)
	var coat = "4c1c35" if enemy else "1c2744"
	var sash = "ed7316" if enemy else "d6122d"
	tailor(trunk,"tunic",coat,[[-.11,.237,.18,0],[.046,.218,.17,0],[.12,.211,.151,.01],[.22,.228,.166,.004],[.33,.259,.188,0],[.438,.293,.179,.016],[.51,.25,.148,.016],[.58,.12,.11,0]],.072)
	tailor(hips,"hem",coat,[[-.252,.306,.238,.048],[-.177,.28,.206,.04],[-.088,.262,.191,.019],[.037,.215,.161,0]],.067)
	tailor(hips,"sash",sash,[[-.02,.256,.202,0],[.014,.238,.199,0],[.042,.248,.2,0],[.078,.224,.192,0],[.1,.229,.188,0]])
	ball(hips,0,0,0,.481,.33,.361,INK)
	for side in [-1,1]:
		rod(trunk,Vector3(-side*.171,.083,.161),Vector3(side*.212,.51,.133),.064,"121624")
		rod(trunk,Vector3(-side*.155,.11,-.138),Vector3(side*.186,.51,-.138),.057,"121624")
		box(hips,side*.213,.01,.111,.089,.132,.113,INK).rotation.z=side*.17
		box(hips,side*.214,.013,.174,.073,.024,.019,"b8854c")
	hood = group(trunk,UP*.743)
	cowl(coat,enemy)
	tailor(trunk,"wrap",sash,[[.478,.22,.195,0],[.527,.281,.235,0],[.564,.261,.259,.014],[.59,.293,.272,.017],[.622,.272,.246,.006],[.659,.225,.221,.011]],.06)
	ball(trunk,-.156,.582,.201,.174,.148,.12,sash)
	for side in [-1,1]:
		var hip = group(hips,Vector3(side*0.125,0,0))
		var knee = group(hip,-UP*0.406)
		var foot = group(knee,-UP*0.416)
		tailor(hip,"trousers",coat,[[-.429,.085,.093,0],[-.357,.11,.116,0],[-.312,.133,.159,.02],[-.271,.114,.141,.01],[-.239,.139,.146,0],[-.145,.146,.154,0],[-.09,.142,.147,0],[.02,.112,.128,0]],.081)
		tailor(knee,"boot",INK,[[-.461,.072,.1,-.028],[-.395,.078,.087,0],[-.285,.071,.082,0],[-.121,.098,.106,.01],[-.04,.091,.093,0],[.023,.086,.099,0]])
		ball(knee,0,0,-0.064,0.212,0.206,0.152,ARMOR)
		for j in 3:
			piece(knee,-UP*(0.09+0.072*j),Vector3(0.214-0.015*j,0.045,0.21-0.015*j),ARMOR,"tube").rotation.x = side*0.12
		ball(foot,0,-0.028,-0.053,0.19,0.169,0.346,INK)
		ball(foot,0,-0.079,-0.055,0.19,0.078,0.35,EDGE)
		legs.append([hip,knee,foot])
		var shoulder = group(trunk,Vector3(side*0.278,0.458,0))
		var elbow = group(shoulder,-UP*0.326)
		var palm = group(elbow,-UP*0.31)
		tailor(shoulder,"sleeve",coat,[[-.362,.078,.092,0],[-.315,.097,.098,0],[-.255,.113,.107,.011],[-.181,.096,.1,0],[-.14,.115,.117,0],[.041,.094,.108,0]],.063)
		var pad = group(shoulder, Vector3(side*.02,0,0))
		pad.rotation.z = side*.24
		var shell = WHITE if side<0 else "273350"
		tailor(pad,"pad",shell,[[-.119,.121,.127,.006],[-.071,.136,.154,0],[.037,.13,.155,0],[.084,.099,.113,0],[.118,.012,.02,0]],.01)
		for h in [-.116,-.057]:
			piece(pad,Vector3(0,h,0),Vector3(.286,.027,.317),"ae7a38" if side<0 else EDGE,"tube")
		ball(elbow,0,-0.15,0,0.169,0.407,0.18,INK)
		piece(elbow,-UP*0.153,Vector3(0.155,0.22,0.176),ARMOR,"taper").rotation.z = PI
		ball(elbow,0,-0.25,0,0.159,0.066,0.167,sash)
		ball(palm,0,-0.028,0,0.15,0.195,0.16,INK)
		arms.append([shoulder,elbow])
		if side>0:
			sword = group(palm)
			rod(sword,UP*-0.21,UP*0.18,0.047,INK)
			rod(sword,UP*0.155,UP*0.184,0.178,"f7b359")
			box(sword,0,0.69,0,0.022,1.036,0.061,"a4cbe5")
			box(sword,0,0.69,-0.035,0.021,1.04,0.013,GOLD if enemy else MINT)
		elif not enemy:
			scarf(0)
			scarf(1)
	rod(trunk,Vector3(-0.54,-0.36,0.206),Vector3(0.405,0.566,0.21),0.08,"111322")
	rod(trunk,Vector3(0.32,0.48,0.21),Vector3(0.36,0.525,0.21),0.101,"ffb449")

	for j in [0.05,0.21,0.86,0.97]:
		var at = Vector3(-.54,-.36,.206).lerp(Vector3(.405,.566,.21),j)
		rod(trunk,at,at+Vector3(.022,.022,0),.087,"cb944d")

func pose(dt,pace,turn,air,low,wall,cut,block,stun,cast,landing):
	clock += dt
	stride = lerpf(stride,clampf(pace,0,1),minf(dt*14,1))
	phase += dt*(6+pace*10) if pace>0.05 else 0.0
	var step = sin(phase)*stride
	var idle = (1.0-stride)*(1.0-crouch)*float(not air)
	crouch = move_toward(crouch,float(low),dt*12)
	lean = lerpf(lean,turn,minf(dt*9,1))
	hips.position.y = 0.87+0.061*abs(step)+0.012*sin(clock*3)-0.53*crouch-0.136*landing
	trunk.rotation = Vector3(-0.174-0.393*stride+1.21*crouch+0.53*stun-0.26*landing,-step*0.3+cut*1.1-.25*idle,-lean*0.21-wall*0.61)
	hood.rotation.x = -trunk.rotation.x*0.72
	hood.rotation.y = .25*idle
	for i in 2:
		var k = i*2-1
		var a = k*step*0.91+0.266+k*.17*idle+landing*0.56
		var b = -0.445-maxf(0,-k*cos(phase))*stride*1.27-landing*0.95
		if air:
			a = 0.57+k*0.73
			b = -1.12+k*0.21
		a = lerpf(a,1.56,crouch)
		b = lerpf(b,-0.36-i*1.51,crouch)
		legs[i][0].rotation = Vector3(a,0,k*(0.158+idle*.064+0.166*crouch-.084*stride))
		legs[i][1].rotation.x = b
		legs[i][2].rotation.x = -(a+b)*0.76
		arms[i][0].rotation = Vector3(-step*k*0.95-0.23-k*.24*idle+block*1.16+cast*(1-i)*1.8+cut*i*1.66,0,k*(0.22+float(air)*0.76+absf(cut)*0.73))
		arms[i][1].rotation.x = 0.57+stride*0.51+block*0.64
	sword.rotation = Vector3(-1.96+block*1.66+absf(cut)*1.48,0,-0.49+block*1.71+cut)
	for i in wings.size():
		var start = trunk.transform*Vector3(-0.119,0.59,0.205)+hips.position
		wave(i,start)

# Cross-sections are specified as height, lateral radius, depth and spine offset.
# Offset the rings in the direction of each fold so the clothing has a silhouette
# even at the low resolutions used on mobile.
static var fabric_cache = {}
static var forms = {}
func cloth(tint):
	if not fabric_cache.has(tint):
		var m = ShaderMaterial.new()
		m.shader = preload("res://game/silk.gdshader")
		m.set_shader_parameter("dye",Color(tint))
		fabric_cache[tint] = m
	return fabric_cache[tint]

func tailor(parent,key,tint,rings,pleats=0.04):
	if not forms.has(key):
		var data = SurfaceTool.new()
		data.begin(Mesh.PRIMITIVE_TRIANGLES)
		var count = 24
		for j in rings.size():
			var r = rings[j]
			var prev = rings[maxi(0,j-1)]
			var next = rings[mini(rings.size()-1,j+1)]
			for k in count:
				var a = TAU*k/count
				var fold = 1.0+pleats*(sin(a*6.0+j*0.83)+0.38*sin(a*9.0-j))
				var rad = Vector3(sin(a),0,cos(a))
				var pt = Vector3(rad.x*r[1]*fold,r[0],r[3]+rad.z*r[2]*fold)
				pt.y += pleats*0.23*sin(3*a+j*0.43)
				var slope = (prev[1]-next[1])/maxf(.008,next[0]-prev[0])
				var normal = (rad+UP*slope+Vector3(rad.z,0,-rad.x)*pleats*3*cos(6*a+j)).normalized()
				data.set_normal(normal)
				data.set_uv(Vector2(float(k)/count,float(j)/(rings.size()-1)))
				data.add_vertex(pt)
				if j>0:
					var i = (j-1)*count+k
					var b = (j-1)*count+(k+1)%count
					for at in [i,i+count,b,b,i+count,b+count]: data.add_index(at)
		forms[key] = data.commit()
	var n = MeshInstance3D.new()
	n.mesh = forms[key]
	n.material_override = cloth(tint)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(n)
	return n

func cowl(tint,enemy):
	# A peaked, open-front hood. The edge follows the brow instead of a sphere.
	var rows = [[-.195,.22,.226,.055,.53],[-.15,.224,.226,.06,.76],[-.077,.211,.231,.041,.93],[.015,.201,.241,.01,.89],[.072,.19,.272,.005,.48],[.11,.176,.291,.004,0],[.164,.143,.197,.026,0],[.21,.088,.125,.038,0],[.231,.002,.003,.061,0]]
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count = 29
	for j in rows.size():
		var r = rows[j]
		for i in count:
			var ratio = float(i)/(count-1)
			var a = lerpf(-PI+r[4],PI-r[4],ratio)
			var slope = 1.+.039*sin(a*5.4+j*.69)
			var p = Vector3(sin(a)*r[1]*slope,r[0]-.029*absf(sin(a)),cos(a)*r[2]*slope+r[3])
			if j<6:
				p.z -= .085*pow(absf(ratio*2.-1.),5.)
				p.y += .018*sin(a*3.+0.3)
			st.set_uv(Vector2(ratio,j/8.0))
			st.set_normal(Vector3(sin(a),maxf(-.14,(j-4.1)*.47),cos(a)).normalized())
			st.add_vertex(p)
			if j>0 and i>0:
				var v = j*count+i
				for n in [v-count-1,v-1,v-count,v-count,v-1,v]: st.add_index(n)
	var c = MeshInstance3D.new()
	c.mesh = st.commit()
	c.material_override = cloth(tint)
	hood.add_child(c)
	ball(hood,0,-.027,-.053,.355,.391,.411,"080e1d")
	ball(hood,0,-.12,-.123,.345,.188,.297,"101525")
	for side in [-1,1]:
		var color = GOLD if enemy else MINT
		ball(hood,side*.076,.009,-.249,.112,.022,.018,color).rotation.z = side*.27
		rod(hood,Vector3(side*.158,.019,-.212),Vector3(side*.104,.071,-.276),.018,ARMOR)
		rod(hood,Vector3(side*.104,.071,-.276),Vector3(0,.11,-.374),.013,ARMOR)
		rod(hood,Vector3(side*.158,.019,-.212),Vector3(side*.175,-.125,-.174),.025,INK)
		rod(hood,Vector3(side*.013,-.041,-.263),Vector3(side*.128,-.086,-.195),.011,ARMOR)

func scarf(i):
	var n = MeshInstance3D.new()
	n.mesh = ImmediateMesh.new()
	n.material_override = cloth("e51630" if not i else "ab0920")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	wings.append(n.mesh)

func wave(i,start):
	var m = wings[i]
	m.clear_surfaces()
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for j in 19:
		var t = float(j)/18.0
		var sway = t*5.-clock*(4.3+stride*4.)+i*.5
		var fall = -.69+stride*.91+crouch*.38+i*.14
		var pt = start+Vector3(-t*(.98-.25*i+.20*sin(sway)+lean*.35),t*fall+.112*sin(5.33*t-clock*5.6+i)*t+.16*sin(PI*t),t*(.36+1.26*stride-i*.16)+.064*sin(5*t))
		var axis = Vector3(.61*(1.-stride)+.23*sin(sway),-.81-.24*cos(sway),.28*sin(sway)).normalized()
		var width = (.109-.054*t)*(1.-i*.35)
		var normal = Vector3(.3*cos(sway),.32*sin(sway),1.).normalized()
		for side in [-1,1]:
			var v = pt+axis*width*side
			if j==18 and side==1: v.x += .12
			m.surface_set_normal(normal)
			m.surface_set_uv(Vector2((side+1)*.5,t))
			m.surface_add_vertex(v)
	m.surface_end()
