extends "res://game/city.gd"

const Kite = preload("res://game/kite.gd")
const SAVES = [0,57,121,193,271,309,345,406,443,518,603,649,688,723,763]
const FILE = "user://courier.cfg"
var mode = "title"
var ui
var audio
var cam
var hero
var shadow
var beam
var mark
var fx = []
var enemies = []
var gates = [0.0,0.0,0.0,0.0]
var time = 0.0
var elapsed = 0.0
var saved = 0
var best = 0.0
var retry = 0.0
var deaths = 0
var trick = false
var punched = false
var x = 0.0
var y = 0.0
var s = 0.0
var vel = Vector2.ZERO
var vy = 0.0
var ground = true
var wall = 0.0
var wall_used = 0.0
var buffer = 0.0
var grace = 0.1
var low = 0.0
var burst = 0.0
var charge = 2
var regen = 0.0
var rope = 0.0
var anchor
var origin
var hook_cd = 0.0
var slash = 0.0
var combo = 0
var queued = 0.0
var parry = 0.0
var stun = 0.0
var safe = 0.0
var hearts = 3
var landing = 0.0
var shake = 0.0
var hit_flash = 0.0
var reduced = false
var aim = Vector2.ZERO
var peek = false
var left_down = false
var drag_amount = 0.0
var zoom = 4.15
var yaw = 0.0
var pitch = 0.0
var keys = {}
var holder = -1
var curse = 0.0
var cooldown = 0.0
var cast = 0.0
var lock = 0.0
var gun_id = -1
var shot = 0.0
var return_cue = false
var point = ZERO
var fist = -1.0
var tokens = 0
var note = ""
var note_time = 0.0
var step_timer = 0.0
var conf = ConfigFile.new()
var testing = false

func _ready():
	construct()
	audio = preload("res://game/sound.gd").new()
	add_child(audio)
	cam = Camera3D.new()
	add_child(cam)
	cam.far = 182
	cam.fov = 65
	hero = Kite.new()
	add_child(hero)
	hero.dress()
	shadow = MeshInstance3D.new()
	shadow.mesh = PlaneMesh.new()
	shadow.material_override = material(preload("res://game/shadow.gdshader"))
	add_child(shadow)
	shadow.scale = Vector3(.91,1,1.47)
	beam = box(self,0,0,0,1,1,1,PINK)
	mark = group(self)
	mark.scale = Vector3.ONE*.67
	halo(mark,Vector3(0,0,0.1),1.86,PINK,0.62)
	for i in 4:
		var a = i*PI/2
		box(mark,0.17*cos(a),0.17*sin(a),0,0.061,0.374,0.061,PINK).rotation.z = a
	ball(mark,0,0,0,0.16,0.16,0.16,"+fff3c0")
	for pos in [[0,72],[1,141],[0,211],[0,239],[2,287],[-1,362],[1,389],[2,422],[0,619],[-2,664],[1,708],[0,734],[0,771]]:
		var unit = Kite.new()
		add_child(unit)
		unit.dress(true)
		unit.rotation.y = PI
		enemies.append({"body":unit,"start":Vector3(pos[0],0,-pos[1]),"alive":true,"hp":2,"timer":0.0,"hurt":0.0})
	if not testing: conf.load(FILE)
	best = conf.get_value("job","best",0.0)
	reduced = conf.get_value("settings","steady",false)
	audio.muted = conf.get_value("settings","mute",false)
	if not testing: AudioServer.set_bus_mute(0,audio.muted)
	load_run()
	var layer = CanvasLayer.new()
	add_child(layer)
	ui = preload("res://game/hud.gd").new()
	ui.g = self
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spawn()
	visible = false
	if OS.has_feature("web") and not testing:
		RenderingServer.frame_post_draw.connect(reveal_title, CONNECT_ONE_SHOT)

func reveal_title():
	JavaScriptBridge.eval("window.kiteReady?.()", true)

func load_run():
	saved = clampi(conf.get_value("job","checkpoint",0),0,SAVES.size()-1)
	elapsed = conf.get_value("job","time",0.0)
	deaths = conf.get_value("job","fails",0)
	trick = conf.get_value("job","slide",false)
	punched = conf.get_value("job","punch",false)
	tokens = conf.get_value("job","kos",0)

func persist(done=false):
	conf.set_value("settings","steady",reduced)
	conf.set_value("settings","mute",audio.muted)
	conf.set_value("job","best",best)
	conf.set_value("job","checkpoint",0 if done else saved)
	conf.set_value("job","time",0.0 if done else elapsed)
	conf.set_value("job","fails",0 if done else deaths)
	conf.set_value("job","slide",trick and not done)
	conf.set_value("job","punch",punched and not done)
	conf.set_value("job","kos",0 if done else tokens)
	if not testing: conf.save(FILE)

func begin(fresh):
	if fresh:
		saved = 0
		elapsed = 0
		deaths = 0
		tokens = 0
		punched = false
		trick = false
	spawn()
	persist()
	mode = "run"
	visible = true
	audio.play("shift")
	if not audio.muted: audio.rain.play()
	tell("JOB 01    /    RAIN CHECK" if not saved else "CHECKPOINT RESTORED",1.8)

func spawn():
	s = SAVES[saved]
	x = 0.0
	for roof_data in ROUTE:
		if s>=roof_data[0] and s<=roof_data[1]: x = roof_data[2]
	y = 0
	vel = Vector2.ZERO
	vy = 0
	aim = Vector2.ZERO
	yaw = 0
	pitch = 0
	peek = false
	left_down = false
	ground = true
	grace = 0.1
	buffer = 0
	wall = 0
	wall_used = 0
	low = 0
	burst = 0
	regen = 0
	rope = 0
	hook_cd = 0
	charge = 2
	hearts = 3
	landing = 0
	safe = 0
	stun = 0
	slash = 0
	queued = 0
	parry = 0
	hit_flash = 0
	retry = 0
	shot = 0
	gun_id = -1
	lock = 0
	beam.visible = false
	holder = -1
	curse = 0
	cooldown = 0
	cast = 0
	fist = -1
	arm.position.z = 0
	reset_rail(s)
	signs[0].text = "FREE  PRIZE"
	for i in GATES.size(): gates[i] = float(s>GATES[i])
	for mob in enemies:
		mob.alive = -mob.start.z>s
		mob.body.position = mob.start
		mob.hp = 2
		mob.body.visible = false
		mob.hurt = 0
		mob.timer = 0
	for f in fx: f[0].queue_free()
	fx.clear()
	hero.position = Vector3(x,y,-s)
	hero.rotation.y = 0
	keys.clear()
	if ui: ui.release()
	animate(s,time,gates)
	follow(1.0)

func fail(reason):
	deaths += 1
	spawn()
	audio.play("alarm",0.7)
	tell(reason+"    /    RETRY",1.6)
	persist()

func pause_run():
	left_down = false
	peek = false
	keys.clear()
	ui.release()
	if mode=="run":
		mode = "pause"
		persist()
	elif mode=="pause":
		mode = "run"
	audio.rain.stream_paused = mode!="run"

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run": pause_run()

func _input(e):
	if not ui: return
	if e is InputEventMouse and e.device==InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventScreenDrag:
		ui.touch(e)
	elif e is InputEventKey and not e.echo:
		if e.keycode==KEY_C:
			peek = e.pressed and mode=="run"
		elif not e.pressed: return
		elif e.keycode in [KEY_ESCAPE,KEY_P]: pause_run()
		elif mode!="run":
			if e.keycode in [KEY_ENTER,KEY_SPACE]: ui.primary()
		elif e.keycode==KEY_V: center_view()
		elif e.keycode in [KEY_SPACE,KEY_SHIFT,KEY_Q,KEY_E,KEY_F,KEY_J]:
			keys[e.keycode] = true
	elif e is InputEventMouseButton:
		if not e.pressed:
			if e.button_index==MOUSE_BUTTON_LEFT:
				if left_down and drag_amount<6 and mode=="run": keys[KEY_J] = true
				left_down = false
		elif mode!="run" or ui.menu_hit(e.position):
			if e.button_index==MOUSE_BUTTON_LEFT: ui.click(e.position)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			left_down = true
			drag_amount = 0
		elif e.button_index==MOUSE_BUTTON_RIGHT: keys[KEY_F] = true
		elif e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom = maxf(2.55,zoom-0.42)
		elif e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(7,zoom+0.42)
	elif e is InputEventMouseMotion and mode=="run":
		if e.button_mask & MOUSE_BUTTON_MASK_MIDDLE: look(e.relative)
		elif left_down and e.button_mask & MOUSE_BUTTON_MASK_LEFT:
			drag_amount += e.relative.length()
			if drag_amount>=6: look(e.relative)

func center_view():
	aim = Vector2.ZERO
	peek = false
	zoom = 4.15

func look(v):
	if peek: return
	aim.x = wrapf(aim.x-v.x*0.006,-PI,PI)
	aim.y = clampf(aim.y+v.y*0.004,-0.31,0.88)

func relative_move(d):
	# Rear peek leaves the runner's course untouched.
	return d.rotated(aim.x).limit_length()

func drive():
	var d = ui.stick
	for pair in [[KEY_D,KEY_RIGHT],[KEY_A,KEY_LEFT],[KEY_W,KEY_UP],[KEY_S,KEY_DOWN]]:
		if Input.is_key_pressed(pair[0]) or Input.is_key_pressed(pair[1]):
			match pair[0]:
				KEY_D: d.x += 1
				KEY_A: d.x -= 1
				KEY_W: d.y += 1
				KEY_S: d.y -= 1
	return relative_move(d)

func tell(msg,duration=1.2):
	note = msg
	note_time = duration

func spark(pos,tint,amount=10):
	for i in amount:
		var n = box(self,pos.x,pos.y,pos.z,0.079,0.08,0.22,tint)
		var v = Vector3(randf_range(-5,5),randf_range(1,6),randf_range(-5,5))
		fx.append([n,v,randf_range(0.2,0.55)])

func hurt(knock=1):
	if safe>0 or burst>0: return
	hearts -= 1
	safe = 1.55
	stun = 0.26
	hit_flash = 0.43
	shake = 0.21
	vel = Vector2(0,-5*knock)
	vy = 2.6
	ground = false
	spark(hero.position+UP,PINK)
	audio.play("hit")

func floor_here(px,d):
	for a in ROUTE:
		if d>=a[0] and d<=a[1] and absf(px-a[2])<=a[3]*0.5: return true
	if d>=109 and d<=118 and absf(px+4.1)<=1.35: return true
	for i in [1,3]:
		if gates[i]>=1 and d>=GATES[i]+4 and d<=GATES[i]+18 and absf(px)<=3.5: return true
	return false

func hook_index():
	for i in HOOKS.size():
		var dist = -HOOKS[i].z-s
		if dist>0 and hero.position.distance_to(HOOKS[i])<=18 and hook_cd<=0 and rope<=0: return i
	return -1

func movement(dt,d):
	if keys.has(KEY_SPACE): buffer = 0.12
	if keys.has(KEY_E) and hook_index()!=-1:
		anchor = HOOKS[hook_index()]-UP*4+Vector3.FORWARD*3
		origin = hero.position
		rope = 0.67
		hook_cd = 1
		audio.play("dash")
	if rope>0:
		rope = maxf(0,rope-dt)
		var u = 1-rope/0.67
		var pos = origin.lerp(anchor,u)+UP*3.1*sin(PI*u)
		x = pos.x
		y = pos.y
		s = -pos.z
		vy = 0
		ground = rope==0
		vel = Vector2(0,7.8)
		if buffer<=0: return
		rope = 0
		grace = 0.1
	var on_wall = not ground and s>102 and s<119 and x>=4.11 and y> -0.35 and d.y>0 and wall_used<1.1
	wall = float(on_wall)
	if on_wall:
		wall_used += dt
		vy = maxf(vy,-0.25)
		x = minf(5.1,x+dt*4)
	if ground:
		grace = 0.1
		wall_used = 0
	if stun<=0:
		if keys.has(KEY_SHIFT) and charge>0 and burst<=0:
			if charge==2: regen = 2
			charge -= 1
			burst = 0.22
			vel = (d.normalized() if d.length()>0.1 else relative_move(Vector2(0,1)))*19.09
			if ground: low = 0.26
			audio.play("dash")
			spark(hero.position+UP*0.45,MINT,5)
		if low>0 and (Input.is_key_pressed(KEY_SHIFT) or ui.holding) and ground:
			low = 0.21
		if buffer>0 and (grace>0 or on_wall):
			vy = 8.4
			grace = 0
			buffer = 0
			low = 0
			ground = false
			if on_wall:
				wall_used = 1.1
				vel.x = -7
				vy = 7
			audio.play("leap")
		if burst<=0:
			var pace = 5.4 if d.y<0 else 7.8
			vel = vel.limit_length(8.2).move_toward(d*pace,dt*(36 if ground else 19))
	x += vel.x*dt
	s = clampf(s+vel.y*dt,0,END+1)
	if s>102 and s<121: x = minf(5.1,x)
	for i in GATES.size():
		if gates[i]<0.97 and s>GATES[i]-1.1:
			s = GATES[i]-1.1
			vel.y = 0
	vy -= 22*dt
	var prev = y
	y += vy*dt
	ground = y<=0 and prev>=-0.015 and vy<=0 and floor_here(x,s)
	if ground:
		if vy < -4:
			landing = 1
			audio.play("step",0.72)
			spark(Vector3(x,0,-s),MINT,4)
		vy = 0
		y = 0
		if vel.length()>1 and step_timer<=0 and low<=0:
			audio.play("step",randf_range(0.85,1.12))
			step_timer = 0.2
	if charge<2 and regen<=0:
		charge += 1
		regen = 2
	hero.position = Vector3(x,y,-s)

func host():
	for i in GATES.size():
		if gates[i]==0 and hero.position.distance_to(targets[i].global_position)<=22: return i
	return -1

func unlock(i):
	gates[i] = 0.01
	shake = 0.18
	beam.visible = false
	spark(targets[i].global_position,GOLD,22)
	audio.play("clear")
	tell("SHOT REDIRECTED    /    "+("BRIDGE DOWN" if i%2 else "LOCK BROKEN"))

func turret(dt):
	beam.visible = false
	if holder>=0 and curse<=0.75 and not return_cue:
		return_cue = true
		audio.play("tick",1.61)
	if curse<=0 and holder!=-1:
		holder = -1
		cooldown = 1.25
		if parry>0.5:
			cooldown = 0
			safe = 2
			tell("PERFECT RETURN    /    SHIELD")
			audio.play("clear")
		else: audio.play("tick",0.68)
	var id = host()
	if keys.has(KEY_F) and holder==-1 and cooldown<=0:
		if id>=0:
			holder = id
			curse = 4
			return_cue = false
			cast = 0.34
			audio.play("shift")
			spark(targets[id].global_position,PINK)
		else: tell("MOVE WITHIN 22 M OF A HOST",0.91)
	var target = targets[holder].global_position if holder>=0 else hero.position
	mark.position = target+UP*((1.21 if holder>=0 else (1.32 if low>0 else 2.38))+sin(time*6)*0.07)
	mark.rotation = Vector3(0,yaw,PI/4)
	if shot>0:
		shot = maxf(0,shot-dt)
		var src = guns[gun_id].global_position
		var tip = src.lerp(point,1-shot/0.24)
		link(beam,tip,tip+(src-point)*0.16,0.104)
		beam.visible = true
		if shot==0:
			if point.distance_to(targets[gun_id].global_position)<0.5:
				unlock(gun_id)
			elif point.distance_to(hero.position+UP)<1.32:
				if parry>0.5:
					unlock(gun_id)
					tell("PERFECT DEFLECT")
				else: hurt()
			spark(point,PINK)
			lock = -0.9
		return
	if id<0:
		gun_id = -1
		return
	if gun_id!=id:
		gun_id = id
		lock = -0.72
		audio.play("alarm")
	lock += dt
	if lock<0: return
	if lock>=1.1:
		shot = 0.24
		point = target if holder==id else hero.position+UP
		audio.play("cut")
	else:
		var destination = target if holder==id else hero.position+UP
		link(beam,guns[id].global_position,destination,0.019+lock*0.037)
		beam.visible = true

func down(mob):
	mob.alive = false
	mob.body.visible = false
	tokens += 1
	spark(mob.body.position+UP,GOLD,14)
	audio.play("hit",1.8)

func fight(dt):
	if keys.has(KEY_J): queued = 0.12
	var attack = queued>0 and slash<=0.025 and stun<=0
	if attack:
		slash = 0.295
		combo = (combo+1)%3
		queued = 0
		audio.play("cut",1+0.14*combo)
		for j in range(-6,7):
			var a = j*0.19-hero.rotation.y
			var node = box(self,x+1.83*sin(a),y+1+j*0.045,-s-1.83*cos(a),0.34,0.049,0.047,MINT)
			node.rotation.y = -a
			fx.append([node,Vector3(0,0.6,-1),0.119])
	for m in enemies:
		var unit = m.body
		var gap = -unit.position.z-s
		unit.visible = m.alive and gap<53 and gap> -35
		if not unit.visible: continue
		var to = hero.position-unit.position
		to.y = 0
		var dist = to.length()
		m.hurt = maxf(0,m.hurt-dt)
		m.timer -= dt
		if attack and dist<2.72 and y<1.85:
			m.hp -= 2 if combo==0 else 1
			m.hurt = 0.36
			m.timer = 0
			spark(unit.position+UP,MINT)
			shake = 0.065
			audio.play("hit",1.45)
			if m.hp<=0:
				down(m)
				continue
		var chase = dist<14 and dist>1.37 and m.hurt<=0 and m.timer<=0
		if chase:
			var dst = unit.position+to.normalized()*dt*(8.8 if gap<0 else 3.73)
			if floor_here(dst.x,-dst.z): unit.position = dst
		if dist<1.86 and m.timer<=0 and m.hurt<=0:
			m.timer = 1.35
			audio.play("tick",0.67)
		if m.timer<0.92 and m.timer>=0.92-dt and dist<2.32 and y<1.42 and m.hurt<=0:
			if parry>0.5:
				down(m)
				tell("COUNTER")
				continue
			if low<=0: hurt()
		unit.rotation.y = atan2(-to.x,-to.z)
		unit.pose(dt,float(chase),0,false,false,0,float(m.timer>0.74 and m.timer<1.06),float(m.timer>1.05),m.hurt*2,0,0)

func glove(dt):
	if s<225 or s>265: return
	if fist<0 and s>=PUNCH-16 and s<PUNCH and absf(x)<3.4:
		fist = 0
		signs[0].text = "NICE  TRY!"
		audio.play("alarm")
	if fist<0: return
	fist += dt
	arm.position.z = 9*clampf((fist-1.1)*8,0,1)*clampf((2.36-fist)*2.7,0,1)
	if fist>1.1 and fist<2.2:
		for m in enemies:
			var p = m.body.position
			if m.alive and absf(p.x)<3.13 and -p.z>PUNCH-arm.position.z-1.3 and -p.z<PUNCH+1:
				down(m)
				tell("GRIN    /    WRONG GUY!",1.7)
		if absf(x)<3.16 and s>PUNCH-arm.position.z-1.35 and s<PUNCH+1.1:
			if not punched:
				trick = low>0
				punched = true
				if trick:
					tell("TRICK    /    UNDER THE FIRST PUNCH")
					audio.play("clear")
			if low<=0 and safe<=0:
				burst = 0
				hurt(2)
				tell("GRIN    /    ENJOY YOUR PRIZE!")
	if fist>3.1:
		fist = -1
		signs[0].text = "FREE  PRIZE"

func follow(dt):
	var f = 1.0-exp(-dt*20)
	yaw = lerp_angle(yaw,aim.x,f)
	pitch = lerpf(pitch,aim.y,f)
	var a = yaw+(PI if peek else 0.0)
	var right = Vector3(cos(a),0,-sin(a))
	var rear = Vector3(sin(a),0,cos(a))
	var center = Vector3(x,1.28+clampf(y,-1,4)*0.71,-s)
	var tilt = 0.24+pitch
	var offset = (rear*cos(tilt)+UP*sin(tilt))*zoom
	var shoulder = right*(0.46*minf(1,zoom/4.0))
	var target = center+shoulder
	var desired = target+offset
	# Keep the near plane in front of the locked slabs, tram and wall.
	for i in GATES.size():
		var stop = -GATES[i]+0.82
		if gates[i]<0.8 and desired.z<stop and center.z>stop:
			desired = center.lerp(desired,(center.z-stop)/(center.z-desired.z))
	desired.z = maxf(desired.z,-END-2.85)
	if desired.z< -102 and desired.z> -123 and desired.x>5.21:
		desired.x = 5.21
	var clearance = (desired-center).length()
	if clearance<1.46:
		desired.x += clampf(right.x*(1.53-clearance),-1.35,1.35)
		if s>=102 and s<=122: desired.x = minf(5.21,desired.x)
		desired.y = maxf(desired.y,center.y+1.48)
	desired.y = maxf(0.29,desired.y)
	if not reduced and shake>0: desired.x += sin(time*99)*shake*0.43
	cam.position = desired
	var focus = target+UP*(0.47*cos(tilt))
	if (desired-center).length()<2.5:
		focus = center+UP*0.16
	if desired.distance_to(focus)>0.04:
		cam.look_at(focus,UP)
	cam.fov = lerpf(cam.fov,62+float(burst>0 and not reduced)*7,f)
	shadow.position = Vector3(x,0.028,-s)
	shadow.visible = floor_here(x,s)
	hero.visible = safe<=0 or int(time*14)%3!=0

func _physics_process(dt):
	if mode!="run": return
	tick(dt,drive())

func tick(dt,d):
	time += dt
	elapsed += dt
	if Input.is_key_pressed(KEY_R):
		retry += dt
		if retry>=0.5: fail("RESTART")
	else: retry = 0
	for k in [&"grace",&"buffer",&"low",&"burst",&"regen",&"hook_cd",&"slash",&"queued",&"parry",&"stun",&"safe",&"hit_flash",&"shake",&"curse",&"cooldown",&"cast",&"step_timer",&"note_time"]:
		set(k,maxf(0,get(k)-dt))
	landing = maxf(0,landing-dt*6)
	if keys.has(KEY_Q) and parry<=0:
		parry = 0.68
		audio.play("tick",1.23)
	for i in gates.size():
		if gates[i]>0: gates[i] = minf(1,gates[i]+dt*1.54)
	var previous = s
	movement(dt,d)
	scan_crossing(previous)
	if rail_hit(dt):
		fail("TRAIN STRIKE")
		return
	animate(s,time,gates)
	turret(dt)
	fight(dt)
	glove(dt)
	keys.clear()
	if hearts<=0 or y< -3.6:
		fail("LOST SIGNAL" if hearts<=0 else "ROOF MISSED")
		return
	if saved+1<SAVES.size() and s>=SAVES[saved+1] and ground:
		saved += 1
		hearts = 3
		persist()
		audio.play("tick")
		if note_time<=0: tell("CHECKPOINT   /   "+str(SAVES[saved])+" M",0.98)
	if s>=END and ground and absf(x)<=2.1:
		mode = "clear"
		if best==0 or elapsed<best: best = elapsed
		persist(true)
		audio.play("clear")
		audio.rain.stop()
	for j in range(fx.size()-1,-1,-1):
		var part = fx[j]
		part[1].y -= dt*12
		part[0].position += part[1]*dt
		part[2] -= dt
		if part[2]<=0:
			part[0].queue_free()
			fx.remove_at(j)
	var swing = sin(PI*slash/0.295)*(-1 if combo==1 else 1)
	hero.rotation.y = lerp_angle(hero.rotation.y,atan2(-vel.x,vel.y) if vel.length()>0.4 else hero.rotation.y,minf(1,dt*12))
	hero.pose(dt,minf(1,vel.length()/7.8),vel.x/8,not ground,low>0,wall,swing,float(parry>0.5),stun*3,cast*3,landing)
	follow(dt)

func scan_crossing(previous):
	for i in SCANS.size():
		var a = SCANS[i]
		if absf(s-a[0])<31:
			scanner_lights[i].scale.y = 0.076+sin(13*time)*0.029
		if previous>=a[0] or s<a[0] or x*a[2]>2.88: continue
		if y>a[1] or (a[1]>1 and low>0):
			spark(hero.position+UP*0.29,MINT,6)
			audio.play("tick",1.28)
		elif safe<=0 and burst<=0:
			hurt()
			tell("SLIDE OR SIDESTEP" if a[1]>1 else "JUMP OR SIDESTEP")
			# Leave the courier beyond the barrier after a glancing hit.
			vel.y = 1.5



func rail_hint():
	if wave_index>=WAVES.size(): return "Clear track   /   Head for the far roof"
	if train_distance<0: return "Watch for red rails"
	return ["LEFT TRACK CLEAR","CENTRE TRACK CLEAR","RIGHT TRACK CLEAR"][WAVES[wave_index][1]+1]

func rail_hit(dt):
	if wave_index>=WAVES.size() or (train_distance<0 and s<WAVES[wave_index][0]): return false
	var start = WAVES[wave_index][0]
	var lane = WAVES[wave_index][1]
	if train_distance<0:
		train_distance = 48.0
		audio.play("alarm",0.75)
	train_distance -= dt*18
	var gap = start+train_distance-s
	for i in 3:
		rolling[i].visible = i!=lane+1
		rolling[i].position = Vector3((i-1)*4,0,-start-train_distance)
		warnings[i].visible = i!=lane+1 and gap>0 and sin(time*17)>-0.62
		warnings[i].position = Vector3((i-1)*4,0,-start)
	if gap<=0.25 and gap>=-8.4 and absf(x-lane*4)>1.95: return true
	if gap< -14:
		wave_index += 1
		train_distance = -1
		for n in rolling+warnings: n.visible = false
		audio.play("dash")
	return false
