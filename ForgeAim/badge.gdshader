shader_type canvas_item;
void fragment() {
	vec4 pixel = texture(TEXTURE, UV);
	float brightness = max(pixel.r, max(pixel.g, pixel.b));
	COLOR = vec4(pixel.rgb, smoothstep(0.145, 0.225, brightness));
}
