shader_type spatial;
render_mode unshaded;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(mod(p,1000.),vec2(31.7,74.13)))*4375.5);}
void fragment(){
	vec2 p=pos.xz;
	vec2 st=p*vec2(0.75,0.47);
	vec2 cell=fract(st);
	float seam=smoothstep(0.,0.017,min(cell.x,cell.y));
	float rip=hash(floor(p*vec2(9.,66.)))*0.63+hash(floor(p*vec2(35.,54.)))*0.37;
	float ripple=sin(24.*p.x+sin(p.y*35.+TIME))*0.08;
	float x=p.x+(rip-0.5)*2.+ripple;
	float pool=0.34+0.66*smoothstep(-0.4,0.9,sin(p.x*1.5+sin(p.y*0.9))+cos(p.y*1.6)+rip);
	vec3 sheen=vec3(.105,.23,.36)*(1.+sin(x*4.6)*.45);
	sheen+=vec3(.04,.65,.55)*exp(-abs(abs(x)-4.8)*1.42);
	sheen+=vec3(.96,.26,.16)*exp(-abs(x+3.5)*2.3)*(.55+.45*sin(p.y*0.6));
	sheen+=vec3(.5,.13,.35)*exp(-abs(x-1.6)*2.4);
	ALBEDO=seam*(vec3(.041,.072,.14)+pool*sheen*(rip+0.11))*(.79+.21*hash(floor(st)));
}
