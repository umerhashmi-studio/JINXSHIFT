shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 dye : source_color;
uniform float edge = 0.16;
void fragment(){
	vec3 n=FRONT_FACING? NORMAL:-NORMAL;
	float rim=pow(1.-abs(dot(normalize(n),VIEW)),3.);
	float weave=.94+.06*sin(UV.y*345.+sin(UV.x*173.));
	ALBEDO=dye.rgb*weave;
	ROUGHNESS=.71;
	EMISSION=(dye.rgb*.47+vec3(.094,.21,.38))*rim*edge*2.3;
}
