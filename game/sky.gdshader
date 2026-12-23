shader_type sky;
uniform sampler2D port : source_color, filter_linear, repeat_disable;
void sky(){
	float angle = atan(EYEDIR.x, -EYEDIR.z)+.342;
	// Reflect about the side joins. Forward and rear each have a skyline.
	float u = .5+asin(sin(angle))/PI;
	float v = .486-asin(clamp(EYEDIR.y,-1.,1.));
	vec3 c = texture(port,vec2(u,clamp(v,0.004,.996))).rgb;
	c = mix(c,vec3(.016,.046,.104),smoothstep(.86,1.04,v));
	c = mix(c,vec3(.009,.02,.06),1.-smoothstep(-.02,.145,v));
	COLOR = c;
}
