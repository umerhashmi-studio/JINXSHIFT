shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
void fragment(){
	vec2 p = (UV - vec2(.5))*2.;
	float d = dot(p,p);
	float a = 1.-smoothstep(.03,1.,d);
	ALBEDO=vec3(.005,.009,.021);
	ALPHA=.81*a*a;
}
