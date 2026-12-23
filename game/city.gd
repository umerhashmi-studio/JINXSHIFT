extends "res://game/kit.gd"

# Each roof is [near, far, centre, width, height]. Progress points down -Z.
const ROUTE = [
	[-12,52,0,13,0],[55,81,-2,10,0],[84,109,1,11,0],
	[118,146,0,13,0],[149,173,0,12,0],[187,221,0,13,0],
	[224,265,0,14,0],[268,295,3,10,0],[298,326,-1,13,0],
	[340,370,-3,11,0],[373,396,0,11,0],[400,437,2,11,0],
	[440,597,0,13,0],[600,643,0,13,0],[646,670,-2,11,0],[683,717,1,13,0],
	[720,745,0,13,0],[759,798,0,13,0]]
const HOOKS = [Vector3(-3,4,-342),Vector3(1,4,-685)]
const GATES = [32,169,635,741]
const WALL = 5.4
const PUNCH = 253
const END = 780
var zones = []
var signs = []
var panels = []
var targets = []
var guns = []
var bridges = {}
var arm
var tram
var wet
var tower
var rng = RandomNumberGenerator.new()

func material(shader):
	var m = ShaderMaterial.new()
	m.shader = shader
	return m

func construct():
	rng.seed = 451
	wet = material(preload("res://game/rain.gdshader"))
	tower = material(preload("res://game/tower.gdshader"))
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = material(preload("res://game/sky.gdshader"))
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("91abe9")
	e.ambient_light_energy = 0.65
	e.fog_enabled = true
	e.fog_light_color = Color("234568")
	e.fog_density = 0.009
	e.fog_sky_affect = 0.16
	var world = WorldEnvironment.new()
	world.environment = e
	add_child(world)
	for spec in [[-44,-28,"bddaff",1.33],[-35,146,"ffd0ae",1.56],[-19,-124,"46ffff",1.32]]:
		var sun = DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(spec[0],spec[1],0)
		sun.light_color = Color(spec[2])
		sun.light_energy = spec[3]
		add_child(sun)
	for i in ROUTE.size():
		roof(i)
	for s in range(-60,950,48):
		skyline(s)
	for i in GATES.size():
		gate(i,GATES[i])
	for hook in HOOKS:
		var h = group(self,hook)
		box(h,0,0.98,0,22,0.31,0.32,ARMOR)
		for signum in [-1,1]:
			box(h,signum*9,-10,0,0.44,22,0.53,EDGE)
		box(h,0,0.6,0,0.16,0.7,0.16,GOLD)
		for j in 4:
			var r = j*PI/2
			box(h,cos(r)*0.5,sin(r)*0.5,0,0.1,1.04,0.1,GOLD).rotation.z = r
		label3(h,UP*2,"SKY HOOK",GOLD,0.009)
	var lane = group(self)
	box(lane,5.84,1,-113,0.72,6,20,ARMOR)
	for y in [0,1,2,3]:
		box(lane,5.43,y,-113,0.07,0.099,20,MINT)
	box(lane,-4.1,-0.04,-113,2.7,0.08,13,wet)
	for x in [-5.42,-2.78]:
		box(lane,x,0,-113,0.064,0.05,13,GOLD)
	label3(lane,Vector3(-4.1,2.5,-118),"WALK",GOLD,0.007)
	label3(lane,Vector3(4.15,3,-118),"WALL RUN",MINT,0.007)
	prize()
	security()
	build_rail()
	tram = group(self,Vector3(0,0,-786))
	box(tram,0,2.4,0,23,4.8,4.2,ARMOR)
	box(tram,0,2.45,2.13,23,2.55,0.09,INK)
	for i in range(-5,6):
		box(tram,i*2,2.43,2.2,1.85,2.06,0.07,GOLD)
	box(tram,0,1.8,2.36,4,3.65,0.16,MINT)
	box(tram,0,1.7,2.51,3.6,3.43,0.13,INK)
	label3(tram,Vector3(0,4.21,2.32),"NIGHT EXPRESS",MINT,0.01)
	batch(tram)

func roof(i):
	var data = ROUTE[i]
	var x = data[2]
	var w = data[3]
	var l = data[1]-data[0]
	var mid = (data[1]+data[0])*0.5
	var root = group(self,Vector3(x,0,-mid))
	zones.append([mid,root])
	box(root,0,-8.1,0,w,15.8,l,tower)
	box(root,0,-0.16,0,w,0.32,l,wet)
	for side in [-1,1]:
		var edge = (w*0.5-0.14)*side
		box(root,edge,0.038,0,0.22,0.077,l,EDGE)
		box(root,edge-side*0.19,0.022,0,0.091,0.048,l,MINT)
		box(root,0,-0.29,side*(l*0.5),w,0.13,0.16,MINT)
		for j in range(1,l,4):
			box(root,edge-0.52*side,0.026,j-l*0.5,0.13,0.045,1.9,WHITE)
		for j in range(4,l,13):
			var z = j-l*0.5
			var u = edge+side*0.42
			box(root,u,0,z,0.36,4.9,0.45,INK)
			box(root,u,2.35,z,0.99,0.14,1,ARMOR)
			piece(root,Vector3(u,1.72,z),Vector3(0.59,1.09,0.59),GOLD if side<0 else MINT,"tube")
			halo(root,Vector3(u-side*0.27,1.72,z+0.35),4.8,GOLD if side<0 else MINT,0.84)
			for y in [1.2,1.49,1.89,2.21]:
				box(root,u,y,z,0.64,0.045,0.64,INK)
			box(root,u,0.19,z+1.7,0.3,0.38,3.3,ARMOR)
	for j in range(-w+1,w,2):
		box(root,j*0.48,0.021,-l*0.5+0.39,0.48,0.039,0.45,GOLD).rotation.y = 0.29
	for j in range(5,l-2,14):
		for side in [-1,1]:
			box(root,side*0.34,0.012,l*0.5-j,0.83,0.025,0.137,MINT).rotation.y = -side*0.54
	batch(root)

func skyline(s):
	var root = group(self,Vector3(0,0,-s))
	zones.append([s,root])
	for side in [-1,1]:
		for j in 10:
			var x = side*rng.randf_range(16,87)
			var z = rng.randf_range(-25,25)
			var y = rng.randf_range(-8,8)+absf(x)*rng.randf_range(0.06,0.63)
			var w = rng.randf_range(8,16)
			var color = [MINT,GOLD,VIOLET,PINK][rng.randi_range(0,3)]
			box(root,x,y-39,z,w,78,w,tower)
			box(root,x,y,z,w+0.63,0.87,w+0.63,INK)
			box(root,x,y-0.54,z,w+0.1,0.19,w+0.1,color)
			box(root,x,y+1,z,w*0.6,2,w*0.6,ARMOR)
			box(root,x,y+4,z,0.18,8,0.19,EDGE)
			ball(root,x,y+8,z,0.45,0.44,0.45,PINK)
		var xt = side*14
		box(root,xt,-8.1,0,2,24,2,INK)
		box(root,xt,4.1,0,3,0.8,48,ARMOR)
		box(root,xt-side*1.53,4.33,0,0.12,0.12,48,GOLD)
	if (s+60)%96==0 or s== -12:
		var panel = group(root,Vector3(-15,8,-12))
		panel.rotation.y = 0.66
		box(panel,0,0,0,8,8,0.19,VIOLET)
		box(panel,0,0,0.14,7.78,7.77,0.13,"27184a")
		ball(panel,0,0.34,0.33,4.5,5.46,0.14,"+eddaff")
		for a in [-1,1]:
			ball(panel,a*0.93,0.87,0.43,1.04,0.49,0.08,"+421665").rotation.z = a*0.38
		for j in range(-7,8):
			ball(panel,j*0.209,-1.15+0.022*j*j,0.44,0.41,0.54-abs(j)*0.044,0.09,"+421665")
		label3(panel,Vector3(0,-3.07,0.26),"GRIN  /  TV",VIOLET,0.013)
		batch(panel)
	batch(root)

func gate(i,s):
	var node = group(self,Vector3(0,0,-s))
	var tint = MINT if i%2==0 else GOLD
	for side in [-1,1]:
		box(node,side*6,2.9,0,1.24,6,1.32,ARMOR)
		box(node,side*5.43,2.87,0.7,0.19,5.74,0.18,tint)
	box(node,0,5.8,0,13.31,1.37,1.65,INK)
	box(node,0,6.49,0,13.35,0.12,1.68,tint)
	label3(node,Vector3(0,5.86,0.85),["01    /    STORM LOCK","02    /    HINGE","03    /    RELAY","04    /    LIFT MOTOR"][i],tint,0.012)
	var slab = group(node)
	panels.append(slab)
	box(slab,0,2.48,0,11.1,5,0.47,"29324b")
	for j in 11:
		box(slab,j-5,2.48,0.25,0.91,4.92,0.17,INK)
	for j in 3:
		box(slab,0,0.24+j*2.26,0.41,11.1,0.058,0.09,PINK)
	var d = group(node,Vector3(0,2.41,2.45))
	targets.append(d)
	ball(d,0,0,0,1.42,0.98,0.91,EDGE)
	ball(d,0,0,0.3,0.71,0.71,0.45,INK)
	halo(d,Vector3(0,0,0.72),4,PINK,0.86)
	ball(d,0,0,0.53,0.41,0.41,0.18,PINK)
	for k in [-1,1]:
		box(d,k*0.83,0.16,0,1.12,0.17,0.4,ARMOR)
		piece(d,Vector3(k*1.31,0.18,0),Vector3(0.94,0.21,0.91),INK,"tube")
		piece(d,Vector3(k*1.31,0.28,0),Vector3(0.97,0.06,0.95),PINK,"tube")
	var gun = group(node,Vector3(-5.63 if i%2==0 else 5.63,4.29,13))
	guns.append(gun)
	box(gun,0,-2.37,0,0.58,4.61,0.61,ARMOR)
	ball(gun,0,0,0,1.64,1.55,1.65,INK)
	ball(gun,0,0,0.49,1.26,1.24,0.82,PINK)
	halo(gun,Vector3(0,0,0.93),6.38,PINK,0.84)
	if i%2==1:
		var bridge = group(node,Vector3(0,-0.17,-4))
		box(bridge,0,0,-7,7,0.32,14,wet)
		for side in [-1,1]:
			box(bridge,side*3.41,0.16,-7,0.2,0.05,14,GOLD)
		bridges[i] = bridge

func prize():
	var p = group(self,Vector3(0,0,-PUNCH))
	for side in [-1,1]:
		box(p,side*3.4,2.54,0,0.58,5.28,1,INK)
		box(p,side*3.4,2.54,0.56,0.22,5.28,0.16,VIOLET)
	box(p,0,5,0,8,1.61,1,INK)
	signs.append(label3(p,Vector3(0,5,0.59),"FREE  PRIZE",GOLD,0.019))
	for j in range(-6,7):
		box(p,j*0.46,0.028,7.4,0.24,0.04,1.16,GOLD).rotation.y = 0.3
	arm = group(p,UP*2.07)
	for j in 15:
		piece(arm,Vector3(0,0,-j*0.61),Vector3(1.64,0.63,1.64),GOLD if j%2 else INK,"tube").rotation.x = PI/2
	ball(arm,0,0,0.32,5.95,2.46,2.32,RED)
	ball(arm,-1.76,-0.41,0.83,1.63,1.24,1.59,"e92a3f")
	box(arm,0,0,-0.72,5.45,2.15,0.63,WHITE)
	label3(arm,Vector3(0,0.13,1.52),"BONK!",WHITE,0.017)
	batch(arm)

func animate(s,t,opened):
	for z in zones:
		z[1].visible = z[0] > s-(101 if z[0]>=518 and z[0]<=519 else 48) and z[0] < s+159
	for i in GATES.size():
		panels[i].position.y = opened[i]*5.13
		targets[i].visible = opened[i]<0.05
		targets[i].position.y = 2.36+0.18*sin(t*3)
		targets[i].rotation.z = 0.07*cos(t*3)
		if i in bridges:
			bridges[i].rotation.x = (opened[i]-1)*PI*0.5

# Beam, height and safe lane. The centre line always has an acrobatic solution.
const SCANS = [[66,0.64,1],[133,1.19,-1],[201,0.61,1],[281,1.19,1],[315,0.62,-1],[354,1.23,-1],[384,0.62,1],[415,1.26,1],[427,0.6,1],[614,1.2,-1],[657,0.61,-1],[699,1.24,1],[710,0.62,1],[768,1.23,-1]]
var scanner_lights = []
func security():
	for data in SCANS:
		var height = data[1]
		var signum = data[2]
		var tint = GOLD if height>1 else PINK
		var root = group(self,Vector3(0,0,-data[0]))
		zones.append([data[0],root])
		for i in [-1,1]:
			var x = -signum*1.8+i*4.62
			box(root,x,0.22,0,0.45,0.4,0.53,INK)
			box(root,x,0.51*height,0,0.25,height,0.29,ARMOR)
			box(root,x,height,0,0.4,0.33,0.44,tint)
			halo(root,Vector3(x,height,0.26),2.41,tint)
		var beam_line = box(group(root),-signum*1.8,height,0,9.22,0.085,0.083,tint)
		scanner_lights.append(beam_line)
		box(root,-signum*1.8,0.018,0,9.27,0.025,0.22,tint)
		for j in range(-6,3):
			box(root,signum*j,0.02,0.53,0.55,0.025,0.13,tint)
		label3(root,Vector3(0,height+0.66,0),"SLIDE" if height>1 else "JUMP",tint,0.009)
		label3(root,Vector3(3.88*signum,1.21,0),"»" if signum>0 else "«",MINT,0.015)
		batch(root)

const WAVES = [[448,-1],[482,1],[523,0],[553,-1]]
var rolling = []
var warnings = []
var wave_index = 0
var train_distance = -1.0

func build_rail():
	var deck = group(self,Vector3(0,0,-518))
	zones.append([518,deck])
	for lane in range(-1,2):
		var x = lane*4.0
		for side in [-1,1]:
			box(deck,x+side*1.1,0.037,0,0.105,0.08,156,EDGE)
		for j in range(-76,76,3):
			box(deck,x,0.032,j,2.6,0.05,0.2,ARMOR)
		var alert_strip = group(self)
		warnings.append(alert_strip)
		for j in 10:
			box(alert_strip,0,0.082,-j*4,3.48,0.062,0.15,PINK)
		batch(alert_strip)
		var train = group(self)
		rolling.append(train)
		box(train,0,1.72,-4.1,3.62,3.08,8.2,ARMOR)
		box(train,0,2.27,-4,3.64,1.41,8.14,INK)
		for side in [-1,1]:
			for i in 5:
				box(train,side*1.83,2.31,-i*1.47-1,0.03,1.11,1.24,GOLD)
			ball(train,side*1.19,1.1,0.03,0.56,0.44,0.26,GOLD)
			halo(train,Vector3(side*1.19,1.1,0.27),3.94,GOLD,0.94)
		box(train,0,0.61,-4,3.68,0.19,8.26,PINK)
		label3(train,Vector3(0,2.23,0.14),"OUT OF SERVICE",PINK,0.0062)
		batch(train)
	for j in range(-70,78,22):
		box(deck,0,6.28,j,15,0.29,0.35,ARMOR)
		box(deck,0,6.1,j,11,0.076,0.31,MINT)
		for side in [-1,1]: box(deck,side*6.75,3,j,0.32,6.5,0.45,EDGE)
	batch(deck)

func reset_rail(progress):
	train_distance = -1
	wave_index = 0
	while wave_index<WAVES.size() and progress>WAVES[wave_index][0]: wave_index += 1
	for n in rolling+warnings: n.visible = false
