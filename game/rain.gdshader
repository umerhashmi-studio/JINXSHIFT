shader_type spatial;
render_mode unshaded;
uniform sampler2D port : source_color, repeat_disable, filter_linear_mipmap;
uniform sampler2D slate : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 pos;
varying vec3 local;
varying vec3 size;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	local=VERTEX;
	size=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
}
float hash(vec2 p){
	vec3 r=fract(vec3(p.x,p.y,p.x)*vec3(.1031,.1030,.0973));
	r+=dot(r,r.yzx+33.33);
	return fract((r.x+r.y)*r.z);
}
void fragment(){
	vec2 p=pos.xz;
	vec3 view=normalize(CAMERA_POSITION_WORLD-pos);
	float grain=texture(slate,p*.182).g;
	float fleck=texture(slate,p*.63).r;
	float drizzle=texture(slate,p*vec2(.31,1.43)+TIME*vec2(.003,.04)).g;
	float height=sin(p.x*1.4+sin(p.y*.81))+cos(p.y*1.61+sin(p.x*1.01));
	float pool=smoothstep(-.8,1.2,height+fleck*1.7-.65);
	vec2 cell=p*1.7;
	float seed=hash(floor(cell));
	float age=fract(TIME*1.54+seed*13.);
	float radius=length(fract(cell)-.5);
	float ring=exp(-abs(radius-age*.46)*68.)*(1.-age)*step(.66,seed);
	float warp=(drizzle-.34)*(.085-pool*.06)+ring*.16;
	vec3 r=reflect(-view,normalize(vec3(warp,1.,warp*.56)));
	float angle=atan(r.x,-r.z);
	float u=.5+.5*(1.-abs(2.*abs(angle)/PI-1.))*sign(angle);
	vec3 env=textureLod(port,vec2(u+warp*.14,clamp(.66-r.y*.75+warp,.02,.95)),1.4+2.1*(1.-pool)).rgb;
	float wet=.37+.46*pool;
	float fres=pow(1.-max(0.,view.y),2.);
	vec3 base=vec3(.128,.223,.332)*grain*grain;
	vec3 reflected=env*(.29+.54*fres);
	// Reflect the nearest row of hanging lanterns, including their horizontal parallax.
	float x=local.x*size.x;
	float z=local.z*size.z;
	float wander=(fleck-.34)*.55+warp*9.;
	float lamp=round((z+size.z*.5-4.+r.z*4.)/13.)*13.+4.-size.z*.5;
	float lampGap=abs(z-lamp+r.z*4.);
	float offset=abs(abs(x+r.x*3.6+wander)-size.x*.5);
	float flare=exp(-offset*2.5)*exp(-lampGap*.32);
	float rail=exp(-abs(abs(x+wander)-size.x*.435)*1.5);
	vec3 tint=x<0.?vec3(1.,.29,.065):vec3(.085,.8,.76);
	reflected+=tint*(flare*1.65+rail*.22)*(.6+drizzle);
	float stain=sin(p.x*1.56+cos(p.y*.5));
	reflected+=vec3(.59,.07,.14)*exp(-abs(x-1.44+3.*r.x+wander)*1.83)*(.37+.14*stain);
	vec3 c=base+reflected*wet+ring*.16;
	ALBEDO=c*smoothstep(.065,.325,grain)+vec3(.009,.017,.037);
}
