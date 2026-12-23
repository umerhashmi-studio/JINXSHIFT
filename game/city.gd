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
	var port = preload("res://art/rainport.webp")
	wet.set_shader_parameter("port",port)
	wet.set_shader_parameter("slate",preload("res://art/slate.webp"))
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = material(preload("res://game/sky.gdshader"))
	e.sky.sky_material.set_shader_parameter("port",port)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("7b9dcc")
	e.ambient_light_energy = 0.47
	e.fog_enabled = true
	e.fog_light_color = Color("1a3859")
	e.fog_density = 0.0058
	e.fog_sky_affect = 0.0
	var world = WorldEnvironment.new()
	world.environment = e
	add_child(world)
	for spec in [[-44,-28,"c0e3ff",1.14],[-23,136,"ff9360",2.08],[-16,-124,"55ecff",2.24]]:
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
		box(root,edge-side*0.19,0.022,0,0.043,0.031,l,"+ffc576" if side<0 else MINT)
		box(root,0,-0.29,side*(l*0.5),w,0.13,0.16,MINT)
		for j in range(1,l,4):
			box(root,edge-0.52*side,0.026,j-l*0.5,0.081,0.033,0.72,EDGE)
		for j in range(4,l,13):
			var z = j-l*0.5
			var u = edge+side*0.17
			lantern(root,u,z,side)
			if j+13<l:
				for h in [0.34,0.59]:
					box(root,u,h,z+6.5,0.074,0.085,13,INK)
				for k in 6:
					box(root,u,0.27,z+1.0+k*2,0.12,0.68,0.11,ARMOR)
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
		# Low silhouettes expose the distant towers. The facade moves with parallax.
		for j in 3:
			var x = side*rng.randf_range(19,35)
			var z = rng.randf_range(-19,19)
			var y = rng.randf_range(-9,1.0)
			var w = rng.randf_range(7,13)
			var color = [MINT,GOLD,VIOLET,PINK][rng.randi_range(0,3)]
			box(root,x,y-14,z,w,28,w,tower)
			box(root,x,y,z,w+0.63,0.38,w+0.63,INK)
			box(root,x,y-0.31,z,w+0.1,0.076,w+0.1,color)
			box(root,x,y+0.46,z,w*0.6,0.94,w*0.6,ARMOR)
			box(root,x,y+2,z,0.064,4,0.066,EDGE)
			ball(root,x,y+4,z,0.23,0.2,0.23,PINK)
		var xt = side*16.5
		box(root,xt,-8.1,0,1.48,16,1.28,INK)
		box(root,xt,-0.58,0,2.5,0.46,48,ARMOR)
		box(root,xt-side*1.28,-0.44,0,0.07,0.074,48,GOLD)
		if (s+60)%96==48 and side==1 or (s+60)%96==0 and side==-1:
			pavilion(root,side*16.2,side*6.0,side)
	if (s+60)%144==0:
		var panel = group(root,Vector3(-15,5.1,15))
		panel.rotation.y = 0.66
		box(panel,0,0,-.19,8.19,8.24,.43,INK)
		for side in [-1,1]:
			box(panel,side*2,-6.1,-.36,.23,12.3,.28,ARMOR)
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
	for side in [-1,1]:
		box(node,side*6,3,0.76,0.38,5.72,0.27,"752736")
		box(node,side*6,0.49,0.87,1.25,0.98,0.4,INK)
		box(node,side*6,4.76,0.71,1.31,0.16,0.32,GOLD)
		for k in 4:
			box(node,side*(5.8+k*.63),6.61+k*k*.087,0,.78,.33,2.16,INK).rotation.z=side*k*0.19
			box(node,side*(5.8+k*.63),6.55+k*k*.087,1.1,.78,.063,.12,GOLD).rotation.z=side*k*0.19
		rod(node,Vector3(side*5.4,5.04,0.62),Vector3(side*4.03,5.04,0.62),0.092,"cc7651")
		ball(node,side*4.55,4.4,0.61,0.68,1.15,0.68,"+ffc569")
		halo(node,Vector3(side*4.55,4.4,0.97),3.1,GOLD,.82)
	halo(node,Vector3(0,5.8,1.1),7,tint,0.25)
	box(node,0,6.49,0,13.35,0.12,1.68,tint)
	label3(node,Vector3(0,5.86,0.85),["01    /    STORM LOCK","02    /    HINGE","03    /    RELAY","04    /    LIFT MOTOR"][i],tint,0.012)
	var slab = group(node)
	panels.append(slab)
	box(slab,0,2.48,0,11.1,5,0.47,"29324b")
	for j in 11:
		box(slab,j-5,2.48,0.25,0.91,4.92,0.17,INK)
	for j in 3:
		box(slab,0,0.24+j*2.26,0.41,11.1,0.046,0.09,"+d74b46")
	for side in [-1,1]:
		for j in 2:
			box(slab,side*3.28,1.38+j*2.25,0.39,0.38,5.1,0.11,"48506a").rotation.z = side*(0.985-j*1.97)
		for j in 12:
			box(slab,side*(j*0.43+0.38),0.56,0.47,0.19,0.32,0.083,"dd8a43").rotation.z=-0.42
	batch(slab)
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
		z[1].visible = absf(z[0]-s)<118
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

func lantern(p,x,z,side):
	var light = "+ffb04c" if side<0 else "+83ffe9"
	box(p,x+side*0.39,0.19,z,0.24,4.7,0.25,INK)
	box(p,x,2.45,z,1.72,0.13,0.24,"562536")
	box(p,x,2.53,z,1.8,0.041,0.245,"ba905e")
	var u = x-side*.26
	box(p,u,2.31,z,.06,.31,.06,INK)
	ball(p,u,1.65,z,.69,1.29,.69,light)
	for i in range(-4,5):
		var w = sqrt(1.-pow(i*0.192,2))*.71
		piece(p,Vector3(u,1.65+i*.124,z),Vector3(w,.023,w),"c57743" if side<0 else "286360","tube")
	for y in [1.09,2.2]:
		piece(p,Vector3(u,y,z),Vector3(.42,.15,.42),INK,"tube")
	halo(p,Vector3(u-side*.18,1.65,z+.32),4.63,GOLD if side<0 else MINT,.84)
	box(p,u,0.88,z,0.064,.24,.06,RED)

func pavilion(p,x,z,side):
	box(p,x,-7.4,z,9.6,19.6,12,tower)
	for i in 2:
		var h = 1.58+i*3.1
		var w = 9.62-i*2.1
		box(p,x,h+1,z,w,2.67,w+2.0,INK)
		for j in range(-4,5):
			var off = j*(w-.28)/9.
			box(p,x+off,h+1.02,z+w*.5+1.04,w/12.,1.56,.098,"+ffa649" if j%3 else "+ed662e")
			box(p,x-side*(w*.5+.034),h+1.02,z+off,w*.013,1.56,.82,"+ffaa51")
		for dy in [0.42,1.2,1.52]:
			box(p,x,h+dy,z,w+.21,.064,w+2.19,INK)
		for k in 5:
			var path = w+3.14-.9*k
			var high = h+2.1+.18*k+.032*k*k
			box(p,x,high,z,path,.36+k*.13,path+2,INK)
			if k==0:
				box(p,x,high-.2,z,path+.13,.057,path+2.13,"+ff7450")
				for b in [-1,1]:
					box(p,x+b*(path*.5),high+.13,z,1.91,.21,path+2,INK).rotation.z = .32*b
					box(p,x+b*(path*.5),high+.04,z+path*.5+1.1,1.94,.075,.08,GOLD).rotation.z = .32*b
		halo(p,Vector3(x-side*w*.53,h+1,z+w*.5+1.1),8,GOLD,.51)
