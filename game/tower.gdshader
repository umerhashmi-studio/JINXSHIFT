shader_type spatial;
render_mode unshaded;
varying vec3 pos;
varying vec3 n;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=abs((MODEL_MATRIX*vec4(NORMAL,0.)).xyz);
}
float hash(vec2 p){return fract(sin(dot(p,vec2(23.7,91.47)))*13758.54);}
void fragment(){
	vec2 uv=vec2(pos.x*step(n.x,n.z)+pos.z*step(n.z,n.x),pos.y)*vec2(.84,.72);
	float b=hash(floor(uv));
	vec2 f=fract(uv);
	float win=step(0.16,f.x)*step(.33,f.y)*step(f.y,.81)*step(.69,b);
	vec3 lit=mix(vec3(.16,.49,.74),vec3(1.,.57,.24),step(.91,b));
	float mullion=step(.05,fract(f.x*3.))*step(.03,fract(f.y*2.));
	ALBEDO=vec3(.025,.047,.098)+vec3(.03,.057,.09)*step(n.z,n.x)+vec3(.027,.036,.058)*step(f.y,.17)+mullion*win*lit*(.35+.65*b);
}
