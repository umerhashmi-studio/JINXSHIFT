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
	for frame in 9000:
		var goal = 0.0
		if g.s>93 and g.s<121: goal = -4.1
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
		for lip in [52,81,146,221,265,295,370,396,437,483,557]:
			if g.ground and lip-g.s>0 and lip-g.s<0.91:
				g.keys[KEY_SPACE] = true
				jumped += 1
		for m in g.enemies:
			if m.alive and g.hero.position.distance_to(m.body.position)<2.64: g.keys[KEY_J] = true
		g.tick(STEP,direction)
		if g.mode=="clear" or g.deaths>0: break
	print("Time ",g.elapsed," distance ",g.s," saved ",g.saved," hits ",g.tokens," falls ",g.deaths)
	check(g.mode=="clear" and g.s>=620 and not g.deaths,"Finish with ordinary movement and no retries")
	check(g.trick,"Slide under the first punch")
	check(g.saved==12 and hooks==2 and jumped==11,"All checkpoints, hooks and jumps")
	check(g.elapsed>60,"At least a minute on this line")
	g.load_run()
	check(g.saved==0 and g.best>0,"Completion resets continue and keeps best time")
	quit(errors)
