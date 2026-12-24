shader_type canvas_item;
// Kleine Karte (ein Bild): Wasser wabert, dazu der gemeinsame Himmel.
uniform sampler2D tiefe : filter_nearest, repeat_disable;
#include "himmel.gdshaderinc"
void fragment(){
	vec3 m = texture(tiefe, UV).rgb;
	vec2 uv = UV; float t = TIME;
	if (m.b > 0.95) {
		vec2 q = UV * vec2(16.0, 10.0);
		float a = texture(rauschen, q * vec2(0.55, 1.5) + vec2(t * 0.018, t * 0.03)).r - 0.5;
		float b = texture(rauschen, q * vec2(1.3, 3.1) - vec2(t * 0.025, t * 0.021)).r - 0.5;
		vec2 v = UV + vec2(a * 0.9 + b * 0.5, a * 0.35) * 0.0065;
		if (texture(tiefe, v).b > 0.95) uv = v;
	}
	vec3 c = texture(TEXTURE, uv).rgb;
	COLOR = vec4(himmel(c, m.b, UV, t), 1.0);
}
