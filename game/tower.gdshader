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
	vec2 uv=vec2(mix(pos.x,pos.z,step(n.z,n.x)),pos.y)*vec2(.78,.51);
	vec2 f=fract(uv);
	float b=hash(floor(uv));
	float grill=step(.085,fract(f.x*4.))*step(.052,fract(f.y*3.));
	float light=smoothstep(.07,.22,f.y)*(1.-smoothstep(.74,.83,f.y));
	float frame=step(.12,f.x)*step(.12,f.y)*step(f.y,.815);
	vec3 lit=mix(vec3(.07,.34,.43),vec3(.99,.49,.19),step(.8,b));
	vec3 dark=mix(vec3(.018,.039,.086),vec3(.065,.115,.15),step(n.z,n.x));
	ALBEDO=dark+vec3(.026,.037,.058)*step(f.y,.075)+grill*frame*lit*light*step(.46,b)*(.15+.57*b);
}
