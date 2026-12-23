shader_type canvas_item;
// Karte: Wasser wabert, Neon flackert, Nebel zieht. "sonne" oeffnet in Schlussbildern den Himmel.
uniform sampler2D tiefe : filter_nearest, repeat_disable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform float nebel = 0.3;
uniform float sonne = 0.0;
// -1 Schirm haelt, 1 losgelassen: nur Helligkeit und Farbe, der Himmel bleibt bedeckt
uniform float stand = 0.0;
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
	float n1 = texture(rauschen, UV * vec2(1.2, 1.0) * 0.6 + vec2(t * 0.007, t * 0.002)).r;
	float n2 = texture(rauschen, UV * vec2(2.1, 1.7) + vec2(-t * 0.010, t * 0.004)).r;
	if (m.b > 0.02 && m.b < 0.9) {
		vec2 z = floor(UV * vec2(24.0, 15.0));
		float h = fract(sin(dot(z, vec2(12.98, 78.23))) * 43758.5);
		float f = h > 0.82 ? step(0.35, fract(sin(floor(t * 13.0 + h * 90.0)) * 4375.5)) * 0.55 + 0.45 : 0.94 + 0.06 * sin(t * 5.0 + h * 60.0);
		c *= f;
	}
	float d = smoothstep(0.40, 0.75, n1 * 0.65 + n2 * 0.35);
	vec3 grau = vec3(0.34, 0.42, 0.50);
	c = mix(c, grau, nebel * d * (1.0 - sonne * 0.85));
	if (stand > 0.0) c = mix(c, pow(c, vec3(0.86)) * vec3(1.07, 1.05, 1.02) + vec3(0.012, 0.012, 0.010), stand);
	else if (stand < 0.0) c = mix(c, pow(c, vec3(1.10)) * vec3(0.84, 0.88, 0.95), -stand);
	if (sonne > 0.001) {
		float l = dot(c, vec3(0.3, 0.59, 0.11));
		float loch = smoothstep(0.62 - sonne * 0.45, 0.74 - sonne * 0.35, texture(rauschen, UV * vec2(0.9, 0.7) + vec2(t * 0.004, 0.0)).r * 0.7 + n2 * 0.3);
		float strahl = smoothstep(0.45, 0.8, texture(rauschen, vec2((UV.x + UV.y * 0.55) * 1.6 + t * 0.003, 0.3)).r);
		vec3 warm = pow(c, vec3(0.62)) * vec3(1.42, 1.20, 0.92) + vec3(0.10, 0.065, 0.02);
		if (m.b > 0.95) { float g = pow(clamp(1.0 - abs(n2 + texture(rauschen, UV * vec2(18.0, 26.0) + t * 0.02).r - 1.0) * 5.0, 0.0, 1.0), 3.0); warm += vec3(1.0, 0.82, 0.5) * g * 0.34; warm = mix(warm, vec3(0.20, 0.46, 0.50) * (0.6 + l * 2.0) + g * 0.25, 0.45); }
		c = mix(c, warm, sonne * mix(0.55, 1.0, loch));
		c += vec3(1.0, 0.80, 0.48) * strahl * sonne * 0.20 * (1.0 - UV.y * 0.5);
	}
	COLOR = vec4(c, 1.0);
}
