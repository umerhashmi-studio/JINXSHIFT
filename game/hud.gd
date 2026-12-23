extends Control

const TITLE = preload("res://art/rain.webp")
const FONT = preload("res://art/BarlowCondensed_700Bold.ttf")
const IT = preload("res://art/BarlowCondensed_700Bold_Italic.ttf")
const CORAL = Color("ff4e50")
const CYAN = Color("5cf6d4")
const GOLD = Color("ffbd5a")
const WHITE = Color("f5fafc")
const NAVY = Color("091528")
const PALE = Color("abbfd6")
const DARK = Color("061123dc")
var g
var stick = Vector2.ZERO
var holding = false
var finger = -1
var slide = -1
var look_id = -1
var rear_id = -1
var base = Vector2.ZERO
var phone = DisplayServer.is_touchscreen_available()
var clock = 0.0

func release():
	stick = Vector2.ZERO
	finger = -1
	slide = -1
	look_id = -1
	rear_id = -1
	g.peek = false
	holding = false

func buttons():
	var v = size
	return [[v-Vector2(92,114),63,"JUMP",KEY_SPACE],[v-Vector2(231,87),54,"DASH",KEY_SHIFT],[v-Vector2(102,249),51,"CUT",KEY_J],[v-Vector2(230,221),59,"MARK",KEY_F],[v-Vector2(349,140),46,"HOOK",KEY_E],[v-Vector2(330,305),42,"PARRY",KEY_Q]]

func touch(e):
	phone = true
	var p = e.position
	if e is InputEventScreenDrag:
		if e.index==finger:
			stick = ((p-base)*Vector2(1,-1)/85).limit_length()
		elif e.index==look_id: g.look(e.relative)
	elif not e.pressed:
		if look_id==e.index: look_id = -1
		if rear_id==e.index:
			g.peek = false
			rear_id = -1
		if finger==e.index:
			finger = -1
			stick = Vector2.ZERO
		if slide==e.index:
			slide = -1
			holding = false
	elif g.mode!="run" or menu_hit(p):
		click(p)
	elif p.distance_to(Vector2(size.x-79,154))<48:
		rear_id = e.index
		g.peek = true
	elif p.distance_to(Vector2(size.x-184,154))<48:
		g.center_view()
	elif p.x<size.x*0.42:
		base = p
		finger = e.index
	else:
		for b in buttons():
			if b[0].distance_to(p)<b[1]+9:
				g.keys[b[3]] = true
				if b[3]==KEY_SHIFT:
					holding = true
					slide = e.index
				return
		if look_id==-1: look_id = e.index

func _process(dt):
	clock += dt
	queue_redraw()

func txt(x,y,t,px=25,c=WHITE,f=FONT,center=false):
	if center: x -= f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(f,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)

func bar(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func stripe(x,y,w,h,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x+11,y),Vector2(x+w+11,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func timer(t):
	return "%02d:%02d.%02d"%[int(t)/60,int(t)%60,int(t*100)%100]

func primary():
	match g.mode:
		"pause": g.pause_run()
		"title": g.begin(g.saved==0)
		"clear": g.begin(true)

func menu_hit(p):
	return p.x>size.x-90 and p.y<86

func click(p):
	if g.mode=="run":
		if menu_hit(p): g.pause_run()
		return
	var y = size.y*0.5
	if Rect2(74,y+67,295,73).has_point(p): primary()
	elif Rect2(386,y+67,181,73).has_point(p):
		if g.mode=="pause":
			g.pause_run()
			g.fail("CHECKPOINT")
		elif g.mode=="clear":
			g.mode = "title"
			g.visible = false
			g.load_run()
		elif g.saved>0: g.begin(true)
	elif p.y>size.y-84 and p.x>size.x-390:
		if p.x>size.x-210: g.reduced = not g.reduced
		else:
			g.audio.muted = not g.audio.muted
			AudioServer.set_bus_mute(0,g.audio.muted)
			if not g.audio.muted and not g.audio.rain.playing: g.audio.rain.play()
		g.persist(g.mode=="clear")

func menu():
	var y = size.y*0.5
	if g.mode=="title":
		var k = maxf(size.x/TITLE.get_width(),size.y/TITLE.get_height())
		var dims = TITLE.get_size()*k
		draw_texture_rect(TITLE,Rect2((size-dims)/2,dims),false)
		for i in 120:
			bar(i*size.x/120,0,size.x/120+0.3,size.y,Color(0.009,0.03,0.077,0.96*clampf(1.3-i/48.0,0,1)))
	else:
		bar(0,0,size.x,size.y,Color("030b1adc"))
	bar(83,y-221,45,4,CYAN)
	txt(142,y-211,"MIDNIGHT COURIER    /    JOB  01",23,CYAN,IT)
	if g.mode=="title":
		txt(68,y-68,"JINX",149,WHITE,IT)
		txt(68+IT.get_string_size("JINX",HORIZONTAL_ALIGNMENT_LEFT,-1,149).x,y-68,"SHIFT",149,CORAL,IT)
		txt(80,y-9,"RAIN CHECK",48,WHITE,IT)
		txt(81,y+32,"Pass the curse. Beat the city.",27,PALE)
	elif g.mode=="pause":
		txt(72,y-77,"PAUSED",128,WHITE,IT)
		txt(82,y-12,"RAIN CHECK    /    %03d M    /    "%g.s+timer(g.elapsed),30)
		txt(82,y+31,"Swipe to look   /   Hold REAR to check behind" if phone else "Drag to look     /     C   Rear view     /     V   Reset     /     Hold R   Retry",23,PALE)
	else:
		txt(72,y-80,"DELIVERED",117,WHITE,IT)
		txt(82,y-27,timer(g.elapsed)+"     /     %d KOs     /     %d RETRIES"%[g.tokens,g.deaths],29,CYAN)
		for i in 3:
			txt(83+i*194,y+28,["01   CLEAR","02   NO RETRIES","03   LOW BLOW"][i],23,GOLD if [true,g.deaths==0,g.trick][i] else PALE)
	var action = "CONTINUE" if g.saved>0 else "START RUN"
	var alt = "NEW RUN" if g.saved>0 else ""
	if g.mode=="pause":
		action = "RESUME"
		alt = "RETRY"
	if g.mode=="clear":
		action = "RUN AGAIN"
		alt = "TITLE"
	stripe(76,y+69,278,69,CORAL)
	txt(107,y+116,action,35,WHITE,IT)
	for n in 2:
		var p = Vector2(302+n*11+sin(clock*4)*3,y+103)
		draw_polyline(PackedVector2Array([p+Vector2(-7,-9),p,p+Vector2(-7,9)]),WHITE,3,true)
	if alt:
		stripe(386,y+69,167,69,DARK)
		txt(470,y+112,alt,26,WHITE,IT,true)
	if g.best>0: txt(82,y+185,"PERSONAL BEST    "+timer(g.best),24,GOLD)
	bar(0,size.y-80,size.x,80,Color("040e1ded"))
	if phone:
		txt(75,size.y-32,"LEFT STICK   Move     /     SWIPE   Look     /     HOLD DASH   Slide",21,WHITE)
	else:
		txt(73,size.y-47,"WASD   Move      SPACE   Jump      SHIFT   Dash / slide      F   Mark      J   Cut      Q   Parry      E   Hook",20,WHITE)
		txt(73,size.y-19,"DRAG   Look around      WHEEL   Zoom      HOLD C   Rear view      V   Reset view",19,PALE)
	txt(size.x-293,size.y-32,"SOUND   "+("OFF" if g.audio.muted else "ON"),21,CYAN,FONT,true)
	txt(size.x-117,size.y-32,"MOTION   "+("LOW" if g.reduced else "FULL"),21,CYAN,FONT,true)

func hint():
	if g.holder>=0 and g.gates[g.holder]==0: return "CURSE PASSED    /    Let the turret fire"
	if g.host()>=0: return "MARK    /    Transfer to the drone" if phone else "F  or  RMB    /    Pass the curse to the drone"
	if g.rope>0: return "SKY HOOK    /    Jump to release"
	if g.hook_index()>=0: return "HOOK    /    Cross the gap" if phone else "E    /    Grapple the amber hook"
	if g.s<8: return "Swipe to look    /    Reach the drone" if phone else "WASD    Move     /     Drag to look     /     Hold C    Rear view"
	if g.s>220 and g.s<254: return "Hold DASH to slide  /  or go left" if phone else "Hold SHIFT to slide  /  or take the left lane"
	if g.s>=440 and g.s<590:
		return g.rail_hint()
	if g.s>88 and g.s<118: return "Left footbridge   /   Jump beside the right wall"
	if (g.s>304 and g.s<326) or (g.s>651 and g.s<670): return "Follow the amber hook"
	for a in g.ROUTE:
		if a[1]>g.s and a[1]-g.s<10 and a[1] not in [173,745,798]:
			return "JUMP    /    At the gold edge" if phone else "SPACE    /    Jump at the gold edge"
	for a in g.SCANS:
		if 0<a[0]-g.s and a[0]-g.s<12:
			if g.x*a[2]>2.88: return "Safe lane   /   Keep moving"
			if a[1]>1: return "Hold DASH to slide under gold" if phone else "Hold SHIFT to slide under gold"
			return "Jump over the red laser" if phone else "SPACE    /    Jump over the red laser"
	for m in g.enemies:
		if m.alive and m.body.position.distance_to(g.hero.position)<11:
			return "CUT  /  PARRY  /  DASH" if phone else "J  or  LMB    Slash      Q    Parry      SHIFT    Dash"
	if g.s>759: return "Enter the centre door of the night express"
	if g.s>173 and g.s<187 or g.s>745 and g.s<759: return "Cross the lowered bridge"
	return "Follow the mint arrows"

func hud():
	var w = size.x
	var mid = w*0.5
	var h = size.y
	stripe(23,23,252,86,DARK)
	txt(49,54,"KITE",24,WHITE,IT)
	txt(244,54,"%03d M"%g.s,21,PALE,FONT,true)
	for i in 3: stripe(45+i*69,66,63,13,CORAL if i<g.hearts else Color("394657"))
	for i in 2: stripe(42+i*103,86,96,6,CYAN if i<g.charge else Color("394657"))
	stripe(w-321,23,207,66,DARK)
	txt(w-214,68,timer(g.elapsed),34,WHITE,IT,true)
	stripe(w-93,23,57,66,DARK)
	for i in 2: bar(w-71+i*13,46,6,22,WHITE)
	var part = 0 if g.s<193 else (1 if g.s<443 else 2)
	var job = ["01    /    STORM LOCK","02    /    PRIZE DISTRICT","03    /    LAST TRAIN"][part]
	if 440<=g.s and g.s<598: job = "03    /    RUSH HOUR"
	txt(mid+1,47,job,24,NAVY,IT,true)
	txt(mid,45,job,24,WHITE,IT,true)
	bar(mid-150,57,300,4,DARK)
	bar(mid-150,57,300*g.s/g.END,4,CYAN)
	for m in g.enemies:
		if not m.body.visible or g.cam.is_position_behind(m.body.position): continue
		var p = g.cam.unproject_position(m.body.position+Vector3.UP*2.16)
		if m.timer>0.9: txt(p.x,p.y,"!",44,GOLD,IT,true)
		else: bar(p.x-13,p.y,13*m.hp,4,CORAL)
	var id = g.host()
	if id>=0:
		var pos = g.targets[id].global_position
		if not g.cam.is_position_behind(pos):
			var pt = g.cam.unproject_position(pos)
			var color = CYAN if g.holder>=0 else CORAL
			draw_arc(pt,44+3*sin(clock*5),0,TAU,44,color,2,true)
			txt(pt.x,pt.y-56,"HOST" if g.holder<0 else "LOCKED",22,color,IT,true)
	if g.curse>0:
		if not g.cam.is_position_behind(g.mark.global_position):
			var center = g.cam.unproject_position(g.mark.global_position)
			for j in 4:
				var angle = -PI/2+j*PI/2
				draw_arc(center,28,angle+0.1,angle+PI/2-0.1,10,CYAN if j<ceil(g.curse) else DARK,3,true)
		stripe(26,118,195,48,DARK)
		txt(51,150,"SHIFT   /   %.2f"%g.curse,25,GOLD if g.curse<0.75 else CYAN)
	if g.parry>0.5:
		var here = g.cam.unproject_position(g.hero.position+Vector3.UP)
		draw_arc(here,107,-PI,0,48,CYAN,5,true)
	if g.note_time>0:
		var wid = FONT.get_string_size(g.note,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+52
		stripe(mid-wid*0.5-5,84,wid,46,DARK)
		txt(mid,115,g.note,23,CYAN,FONT,true)
	var msg = hint()
	if g.peek: msg = "REAR VIEW"
	elif absf(g.aim.x)>0.8: msg = "RESET    /    Face the route" if phone else "V    /    Face the route"
	var mw = FONT.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+48
	var line = h-(117 if phone else 79)
	stripe(mid-mw*0.5-5,line,mw,50,DARK)
	txt(mid,line+34,msg,25,GOLD if g.fist>=0 or g.hook_index()>=0 else WHITE,FONT,true)
	if phone:
		for i in 2:
			var center = Vector2(w-79-105*i,154)
			draw_circle(center,42,DARK)
			draw_arc(center,42,0,TAU,40,CYAN if i or not g.peek else CORAL,2,true)
			txt(center.x,center.y+7,"RESET" if i else "REAR",19,WHITE,IT,true)
		var a = base if finger>=0 else Vector2(145,h-146)
		draw_circle(a,91,Color("0a183788"))
		draw_arc(a,91,0,TAU,56,PALE,2,true)
		draw_circle(a+stick*Vector2(71,-71),41,Color("dbfaffb5"))
		for b in buttons():
			draw_circle(b[0],b[1],DARK)
			draw_arc(b[0],b[1],0,TAU,42,CORAL if b[3]==KEY_F else CYAN,2,true)
			txt(b[0].x,b[0].y+8,b[2],22,WHITE,IT,true)
	if g.hit_flash>0: bar(0,0,w,h,Color(1,0.14,0.15,g.hit_flash*0.66))

func _draw():
	if g.mode!="run": menu()
	if not g.reduced:
		for j in (75 if phone else 137):
			var q = Vector2(fposmod(j*371.6-clock*143,size.x),fposmod(j*j*19.13+clock*(543+j%4*69),size.y))
			draw_line(q,q+Vector2(-4,18+j%14),Color(0.65,0.86,1,0.21),1,true)
	if g.mode=="run": hud()
