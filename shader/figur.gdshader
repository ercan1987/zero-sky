shader_type canvas_item;
// Verdeckt Figuren pixelgenau mit der Tiefeninformation der vorgerenderten Karte.
uniform sampler2D tiefe : filter_nearest, repeat_disable;
uniform float schluessel = 0.0;
uniform vec4 licht : source_color = vec4(1.0);
uniform vec4 saum : source_color = vec4(0.0);
uniform float durchblick = 0.0;
uniform float hell = 0.0; // neue Figuren: Schatten aufhellen, kalte Lichtkante von oben, damit sie sich vom Boden loesen
varying vec2 welt;
void vertex(){ welt = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment(){
	vec4 c = texture(TEXTURE, UV);
	vec4 t = texture(tiefe, welt / vec2(3200.0, 2000.0));
	float roh = floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5);
	bool verdeckt = roh > 0.5 && (roh / 512.0 - 60.0) > schluessel + 0.4;
	if (hell > 0.0) {
		float g = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		vec3 h = pow(max(mix(vec3(g), c.rgb, 1.38), vec3(0.0)), vec3(0.92)) * 1.16;
		float o = texture(TEXTURE, UV + TEXTURE_PIXEL_SIZE * vec2(-1.6, -1.6)).a, r = texture(TEXTURE, UV + TEXTURE_PIXEL_SIZE * vec2(1.6, -1.0)).a;
		h += (vec3(0.08, 0.13, 0.15) * (1.0 - o) + vec3(0.09, 0.05, 0.07) * (1.0 - r)) * step(0.9, c.a);
		c.rgb = mix(c.rgb, h, hell * step(0.03, g));
	}
	c.rgb *= licht.rgb;
	if (saum.a > 0.0) {
		float a = c.a; vec2 p = TEXTURE_PIXEL_SIZE * 1.5; float m = 0.0;
		m = max(m, texture(TEXTURE, UV + vec2(p.x, 0.0)).a); m = max(m, texture(TEXTURE, UV - vec2(p.x, 0.0)).a);
		m = max(m, texture(TEXTURE, UV + vec2(0.0, p.y)).a); m = max(m, texture(TEXTURE, UV - vec2(0.0, p.y)).a);
		if (a < 0.85 && m > 0.9) c = saum;
	}
	if (verdeckt) { c = vec4(0.55, 0.9, 0.87, c.a > 0.85 ? durchblick : 0.0); }
	COLOR = c;
}
