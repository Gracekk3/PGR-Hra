shader_type canvas_item;
uniform vec3 tint : source_color;
void fragment() {
	vec2 p = (UV-0.5)*vec2(1.86,1.0);
	float r = length(p);
	vec3 col = vec3(0.032,0.06,0.094) + tint*0.17*exp(-r*2.7);
	float wall = max(abs(p.x)*0.63,abs(p.y));
	float z = 1.0/max(0.26,wall);
	vec2 grid = mix(p*vec2(12.,12.),p*z*3.12,step(0.26,wall));
	vec2 edge = abs(fract(grid+0.5)-0.5);
	float line = min(min(edge.x,edge.y),abs(fract(z*2.08+0.5)-0.5));
	col += tint*0.115*(1.0-smoothstep(0.0,0.028,line));
	float border = abs(wall-0.26);
	col += tint*(0.39*exp(-border*230.0)+0.12*exp(-border*25.0));
	float rail = abs(abs(p.x)-abs(p.y)*1.48);
	col += tint*step(0.26,wall)*(0.82*exp(-rail*240.0)+0.19*exp(-rail*38.0));
	col *= 1.0-smoothstep(0.73,1.1,UV.y);
	COLOR = vec4(col,1.0);
}
