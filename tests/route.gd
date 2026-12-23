extends SceneTree
var errors = 0
var g
const STEP = 1.0/60.0

func _initialize():
	call_deferred("run")

func check(ok,title):
	print("OK " if ok else "FAIL ",title)
	if not ok: errors += 1

func run():
	g = load("res://Rain.tscn").instantiate()
	g.testing = true
	root.add_child(g)
	g.set_physics_process(false)
	g.audio.muted = true
	g.begin(true)
	for j in 240:
		g.tick(STEP,Vector2(0,1))
		if g.shot>0: break
	check(g.shot>0,"Turret committed its shot")
	var locked = g.point
	g.keys[KEY_F] = true
	g.tick(STEP,Vector2.ZERO)
	check(g.point==locked and g.curse>0,"A late transfer does not steer a fired shot")
	for j in 170: g.tick(STEP,Vector2.ZERO)
	check(g.gates[0]>0,"Following shot breaks lock")
	g.begin(true)
	g.keys[KEY_SHIFT] = true
	for j in 13: g.tick(STEP,Vector2(0,1))
	check(absf(g.s-4.2)<0.15 and g.charge==1,"Dash covers 4.2 m")
	g.begin(true)
	for j in 660: g.tick(STEP,Vector2(0,1))
	check(g.deaths>0 and g.saved==0,"Falling restores the first roof")
	g.begin(true)
	var hooks = 0
	var jumped = 0
	var used_slide = false
	var slides = {}
	for frame in 9000:
		var goal = 0.0
		if g.s>93 and g.s<121: goal = -4.1
		for wave in g.WAVES:
			if wave[0]<=g.s and g.s<wave[0]+24: goal = wave[1]*4.0
		var direction = Vector2(clampf((goal-g.x)*0.65,-1,1),1).normalized()
		if g.host()>=0 and g.curse<=0: g.keys[KEY_F] = true
		if g.hook_index()>=0:
			g.keys[KEY_E] = true
			hooks += 1
		if g.s>242 and not used_slide:
			g.keys[KEY_SHIFT] = true
			g.ui.holding = true
			used_slide = true
		elif g.s>255: g.ui.holding = false
		for a in g.SCANS:
			if a[1]>1 and a[0]-g.s<3.1 and a[0]>g.s and not slides.has(a[0]):
				slides[a[0]] = true
				g.keys[KEY_SHIFT] = true
			if a[1]<1 and a[0]-g.s<2.6 and a[0]>g.s and g.ground:
				g.keys[KEY_SPACE] = true
		for lip in [52,81,146,221,265,295,370,396,437,597,643,717]:
			if g.ground and lip-g.s>0 and lip-g.s<0.91:
				g.keys[KEY_SPACE] = true
				jumped += 1
		for m in g.enemies:
			if m.alive and g.hero.position.distance_to(m.body.position)<2.64: g.keys[KEY_J] = true
		g.tick(STEP,direction)
		if g.mode=="clear" or g.deaths>0: break
	print("Time ",g.elapsed," distance ",g.s," saved ",g.saved," hits ",g.tokens," falls ",g.deaths)
	check(g.mode=="clear" and g.s>=780 and not g.deaths,"Finish with ordinary movement and no retries")
	check(g.trick,"Slide under the first punch")
	check(g.saved==14 and hooks==2 and jumped==12,"All checkpoints, hooks and jumps")
	check(g.elapsed>90,"At least 90 seconds on this line")
	g.load_run()
	check(g.saved==0 and g.best>0,"Completion resets continue and keeps best time")
	g.begin(true)
	g.saved = 1
	g.spawn()
	g.s = 106.7
	g.x = 4.53
	g.vel = Vector2(0,7.8)
	g.keys[KEY_SPACE] = true
	for j in 41: g.tick(STEP,Vector2(0,1))
	check(g.wall>0 and g.y>0,"Contact keeps the right wall run alive")
	g.keys[KEY_SPACE] = true
	g.tick(STEP,Vector2(0,1))
	check(g.vy>5 and g.vel.x<0,"Wall kick pushes off the surface")
	g.begin(true)
	g.saved = 8
	g.spawn()
	for j in 180: g.tick(STEP,Vector2(0,1))
	check(g.deaths==1 and g.saved==8 and g.s<450,"Unsafe train lane returns to the local checkpoint")
	g.begin(true)
	g.saved = 3
	g.spawn()
	g.s = 236.7
	g.vel = Vector2(0,7.8)
	for j in 88: g.tick(STEP,Vector2(0,1))
	check(g.punched and not g.trick and g.hearts<3,"Walking into the prize punch costs health")
	g.begin(true)
	g.s = 12
	g.keys[KEY_F] = true
	for j in 245:
		if j==235: g.keys[KEY_Q] = true
		g.tick(STEP,Vector2.ZERO)
	check(g.safe>1 and g.cooldown==0,"Parry at expiry grants a shield")
	g.begin(true)
	g.saved = 5
	g.persist()
	g.saved = 0
	g.load_run()
	g.spawn()
	check(g.saved==5 and g.s==309 and g.gates[1]==1 and g.hearts==3,"Continue restores an unlocked route")
	g.begin(true)
	g.look(Vector2(-PI/0.006,48))
	for j in 100: g.follow(STEP)
	check(g.cam.position.z < -3 and absf(g.aim.y-.192)<.001,"Orbit reaches 180 degrees and keeps pitch")
	check(g.relative_move(Vector2.UP).y>.99,"Orbit rotates the input axes")
	g.look(Vector2(-PI/0.006,-48))
	for j in 100: g.follow(STEP)
	check(g.cam.position.z>3 and g.aim.length()<.001,"A full revolution returns to the route")
	var event = InputEventKey.new()
	event.keycode = KEY_C
	event.pressed = true
	g._input(event)
	g.follow(STEP)
	check(g.cam.position.z< -3 and g.relative_move(Vector2.DOWN).y>.99,"Hold C looks back without changing movement")
	event.pressed = false
	g._input(event)
	g.follow(STEP)
	check(g.cam.position.z>3,"Release C restores forward view")
	var press = InputEventMouseButton.new()
	press.position = Vector2(460,245)
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	g._input(press)
	var drag = InputEventMouseMotion.new()
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	drag.relative = Vector2(266,0)
	g._input(drag)
	press.pressed = false
	g._input(press)
	check(not g.keys.has(KEY_J) and g.aim.x< -1.5,"Mouse drag does not cut")
	press.pressed = true
	g._input(press)
	press.pressed = false
	g._input(press)
	check(g.keys.has(KEY_J),"Mouse click still cuts")
	event.pressed = true
	event.keycode = KEY_V
	g._input(event)
	check(g.aim.is_zero_approx(),"V resets the orbit")
	g.ui.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	g.ui.size = Vector2(1280,720)
	finger(0,Vector2(152,550),true)
	finger(1,Vector2(695,225),true)
	var swipe = InputEventScreenDrag.new()
	swipe.index = 1
	swipe.relative = Vector2(180,23)
	g._input(swipe)
	finger(1,Vector2(875,248),false)
	check(g.ui.finger==0 and g.aim.x< -1 and g.ui.look_id==-1,"One thumb runs while the other looks around")
	finger(1,Vector2(1096,154),true)
	finger(1,Vector2(1096,154),false)
	finger(2,Vector2(1201,154),true)
	check(g.aim.is_zero_approx() and g.peek,"Touch reset and rear view")
	finger(2,Vector2(1201,154),false)
	finger(0,Vector2(152,550),false)
	check(not g.peek and g.ui.finger==-1,"Touch release restores the view")
	g.pause_run()
	finger(1,Vector2(730,320),true)
	g._input(swipe)
	check(g.aim.is_zero_approx(),"A swipe during pause cannot turn the camera")
	quit(errors)

func finger(id,pos,down):
	var e = InputEventScreenTouch.new()
	e.index = id
	e.position = pos
	e.pressed = down
	g._input(e)
