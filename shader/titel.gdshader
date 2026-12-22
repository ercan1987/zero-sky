shader_type canvas_item;
// Neonschrift mit gelegentlichem Aussetzer und Versatz
void fragment(){
	float t = TIME;
	float z = floor(UV.y * 26.0);
	float s = step(0.93, fract(sin(floor(t * 2.3) * 12.9) * 43758.5));
	float v = (fract(sin(z * 7.1 + floor(t * 16.0)) * 4375.5) - 0.5) * 0.02 * s;
	vec2 o = vec2(0.0035 + 0.006 * s, 0.0);
	float r = texture(TEXTURE, UV + vec2(v, 0.0) - o).a, g = texture(TEXTURE, UV + vec2(v, 0.0)).a, b = texture(TEXTURE, UV + vec2(v, 0.0) + o).a;
	vec3 c = vec3(1.0, 0.18, 0.53) * r + vec3(0.14, 0.88, 1.0) * b;
	c = mix(c, vec3(0.97, 0.98, 1.0), g * 0.92);
	COLOR = vec4(c, max(max(r, g), b));
}
