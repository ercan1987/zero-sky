shader_type canvas_item;
// Grosse Stadt: setzt die Kacheln zusammen, oeffnet Haeuser, Wasser wabert, dazu der gemeinsame Himmel.
#include "stadt.gdshaderinc"
#include "himmel.gdshaderinc"
void fragment(){
	vec2 w = UV * s_mass; float t = TIME; vec3 c; float ti; float ke; stadtbild(w, c, ti, ke);
	vec2 u = w / vec2(3200.0, 2000.0);
	if (ke > 0.95) {
		vec2 q = u * vec2(16.0, 10.0);
		float a = texture(rauschen, q * vec2(0.55, 1.5) + vec2(t * 0.018, t * 0.03)).r - 0.5;
		float b = texture(rauschen, q * vec2(1.3, 3.1) - vec2(t * 0.025, t * 0.021)).r - 0.5;
		vec3 c2; float t2; float k2; stadtbild(w + vec2(a * 0.9 + b * 0.5, a * 0.35) * 0.0065 * vec2(3200.0, 2000.0), c2, t2, k2);
		if (k2 > 0.95) c = c2;
	}
	COLOR = vec4(himmel(c, ke, u, t), 1.0);
}
