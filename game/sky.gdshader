shader_type sky;
float rnd(vec2 p){return fract(sin(dot(p,vec2(19.13,37.46)))*17751.11);}
float noise(vec2 p){
	vec2 a=floor(p);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(rnd(a),rnd(a+vec2(1,0)),f.x),mix(rnd(a+vec2(0,1)),rnd(a+vec2(1)),f.x),f.y);
}
void sky(){
	vec2 st=EYEDIR.xy;
	float moon=length(EYEDIR-normalize(vec3(.34,.224,-1.)));
	vec2 p=st*vec2(6.,15.);
	float cloud=noise(p)*.54+noise(p*2.9)*.29+noise(p*9.)*.17;
	vec3 sky=mix(vec3(.13,.31,.49),vec3(.012,.03,.092),smoothstep(-.06,.38,st.y+cloud*.12));
	sky+=vec3(.21,.39,.58)*exp(-moon*6.);
	sky+=vec3(.66,.83,.96)*(1.-smoothstep(.067,.069,moon));
	COLOR=sky*(.49+cloud*.78)+vec3(.043,.064,.107)*cloud;
}
