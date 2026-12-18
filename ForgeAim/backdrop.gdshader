shader_type canvas_item;
void fragment(){
	vec2 p=UV;
	vec3 col=mix(vec3(0.037,0.077,0.116),vec3(0.122,0.205,0.252),p.x);
	float axis=p.x+0.38*p.y;
	col+=vec3(0.04,0.073,0.089)*step(0.77,axis);
	col+=vec3(0.03,0.052,0.063)*step(0.85,axis);
	col*=1.0-0.45*step(1.09,axis);
	col+=vec3(0.11,0.14,0.14)*exp(-abs(axis-0.77)*620.0);
	col+=vec3(0.35,0.038,0.058)*step(1.29,axis);
	col+=vec3(0.46,0.046,0.056)*step(1.315,axis);
	col*=0.75+0.25*sin(p.y*3.14);
	COLOR=vec4(col,1.);
}
