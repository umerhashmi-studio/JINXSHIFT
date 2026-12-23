shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 glow : source_color;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float d = max(0., 1. - 2.*length(UV-vec2(.5)));
	ALBEDO = glow.rgb;
	ALPHA = d*d*d*glow.a;
}
