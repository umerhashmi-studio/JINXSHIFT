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
	var coat = "60213b" if enemy else "222d50"
	var sash = "ff9a25" if enemy else RED
	ball(trunk,0,0.26,0,0.53,0.7,0.35,coat)
	piece(trunk,UP*0.34,Vector3(0.45,0.48,0.34),INK,"taper").rotation.z = PI
	for i in 3:
		ball(trunk,0,0.16+i*0.084,0.025,0.44+0.045*i,0.17,0.36,ARMOR)
	ball(hips,0,0,0,0.48,0.37,0.37,INK)
	ball(trunk,0,0.06,0,0.52,0.14,0.42,sash)
	box(trunk,-0.1,0.065,0.21,0.085,0.086,0.04,"d89a45")
	hood = group(trunk,UP*0.75)
	ball(hood,0,0,0,0.48,0.52,0.49,coat)
	ball(hood,0,0.018,0.06,0.45,0.48,0.48,coat)
	ball(hood,0,-0.024,-0.15,0.38,0.36,0.24,"070c19")
	ball(trunk,0,0.56,0.01,0.58,0.24,0.52,sash).rotation.z = 0.17
	ball(trunk,0,0.62,0.02,0.54,0.18,0.51,sash).rotation.z = -0.13
	for side in [-1,1]:
		box(hood,side*0.079,0,-0.263,0.103,0.027,0.02,GOLD if enemy else MINT).rotation.z = side*0.25
		var hip = group(hips,Vector3(side*0.125,0,0))
		var knee = group(hip,-UP*0.406)
		var foot = group(knee,-UP*0.416)
		ball(hip,0,-0.19,0,0.265,0.59,0.29,coat)
		ball(hip,0,-0.31,0.003,0.24,0.32,0.265,coat)
		piece(knee,-UP*0.215,Vector3(0.205,0.408,0.204),INK,"taper").rotation.z = PI
		ball(knee,0,0,-0.064,0.212,0.206,0.152,ARMOR)
		for j in 3:
			piece(knee,-UP*(0.09+0.072*j),Vector3(0.214-0.015*j,0.045,0.21-0.015*j),ARMOR,"tube").rotation.x = side*0.12
		ball(foot,0,-0.028,-0.053,0.19,0.169,0.346,INK)
		ball(foot,0,-0.079,-0.055,0.19,0.078,0.35,EDGE)
		legs.append([hip,knee,foot])
		var shoulder = group(trunk,Vector3(side*0.278,0.458,0))
		var elbow = group(shoulder,-UP*0.326)
		var palm = group(elbow,-UP*0.31)
		ball(shoulder,0,-0.145,0,0.188,0.451,0.217,coat)
		ball(shoulder,side*0.038,-0.048,0.018,0.258,0.259,0.312,WHITE if side<0 else ARMOR)
		ball(shoulder,side*0.032,-0.128,0.012,0.221,0.11,0.28,"b29168" if side<0 else INK)
		ball(elbow,0,-0.15,0,0.17,0.411,0.182,INK)
		piece(elbow,-UP*0.153,Vector3(0.155,0.22,0.176),ARMOR,"taper").rotation.z = PI
		ball(elbow,0,-0.25,0,0.159,0.066,0.167,sash)
		ball(palm,0,-0.028,0,0.15,0.195,0.16,INK)
		arms.append([shoulder,elbow])
		if side>0:
			sword = group(palm)
			rod(sword,UP*-0.21,UP*0.18,0.047,INK)
			rod(sword,UP*0.155,UP*0.184,0.178,"f7b359")
			box(sword,0,0.69,0,0.032,1.036,0.069,"dceaff")
			box(sword,0,0.69,-0.035,0.021,1.04,0.013,GOLD if enemy else MINT)
		else:
			for strip in 2:
				var trail = []
				for j in 9:
					trail.append(box(self,0,0,0,1,1,1,sash if strip else "fa3541"))
				wings.append(trail)
	rod(trunk,Vector3(-0.54,-0.36,0.206),Vector3(0.385,0.547,0.21),0.09,INK)
	rod(trunk,Vector3(0.32,0.48,0.21),Vector3(0.36,0.525,0.21),0.101,"ffb449")

func pose(dt,pace,turn,air,low,wall,cut,block,stun,cast,landing):
	clock += dt
	stride = lerpf(stride,clampf(pace,0,1),minf(dt*14,1))
	phase += dt*(6+pace*10) if pace>0.05 else 0.0
	var step = sin(phase)*stride
	crouch = move_toward(crouch,float(low),dt*12)
	lean = lerpf(lean,turn,minf(dt*9,1))
	hips.position.y = 0.913+0.061*abs(step)+0.012*sin(clock*3)-0.53*crouch-0.136*landing
	trunk.rotation = Vector3(-0.1-0.48*stride+1.21*crouch+0.53*stun-0.26*landing,-step*0.3+cut*1.1,-lean*0.21-wall*0.61)
	hood.rotation.x = -trunk.rotation.x*0.72
	for i in 2:
		var k = i*2-1
		var a = k*step*0.94+0.2+landing*0.56
		var b = -0.35-maxf(0,-k*cos(phase))*stride*1.27-landing*0.95
		if air:
			a = 0.57+k*0.73
			b = -1.12+k*0.21
		a = lerpf(a,1.56,crouch)
		b = lerpf(b,-0.36-i*1.51,crouch)
		legs[i][0].rotation = Vector3(a,0,k*(0.09+0.18*crouch))
		legs[i][1].rotation.x = b
		legs[i][2].rotation.x = -(a+b)*0.76
		arms[i][0].rotation = Vector3(-step*k*0.95-0.23+block*1.16+cast*(1-i)*1.8+cut*i*1.66,0,k*(0.22+float(air)*0.76+absf(cut)*0.73))
		arms[i][1].rotation.x = 0.47+stride*0.56+block*0.64
	sword.rotation = Vector3(-1.96+block*1.66+absf(cut)*1.48,0,-0.49+block*1.71+cut)
	for i in wings.size():
		var start = trunk.transform*Vector3(-0.119,0.59,0.205)+hips.position
		var prev = start
		for j in 9:
			var f = (j+1)/9.0
			var at = start+Vector3(-f*(0.63-i*0.38+sin(clock*6-f*4)*0.26+lean*0.36),f*(-0.87+stride*0.99)+0.135*sin(f*6-clock*9+i)*f,f*(0.56+0.97*stride-i*0.21))
			link(wings[i][j],prev,at,(0.176-0.086*f)*(1-i*0.26),0.037)
			prev = at
