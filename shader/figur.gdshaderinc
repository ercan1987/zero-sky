// Verdeckt Figuren pixelgenau mit der Tiefeninformation der vorgerenderten Karte.
#ifdef STADT
#include "stadt.gdshaderinc"
#else
uniform sampler2D tiefe : filter_nearest, repeat_disable;
#endif
uniform float schluessel = 0.0;
uniform vec4 licht : source_color = vec4(1.0);
uniform vec4 saum : source_color = vec4(0.0);
uniform float durchblick = 0.0;
uniform float hell = 0.0; // neue Figuren: Schatten aufhellen, kalte Lichtkante von oben, damit sie sich vom Boden loesen
uniform float fein = 1.0;   // Aufloesung des Bildes gegenueber der Karte
uniform float vormal = 0.0; // Farbe ist schon mit der Deckung malgenommen (3D-Figur)
uniform float tot = 0.0;      // Leichen verlieren Farbe
varying vec2 welt;
void vertex(){ welt = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment(){
	vec4 c = texture(TEXTURE, UV); vec2 tp = TEXTURE_PIXEL_SIZE * fein;
	if (vormal > 0.5) { vec2 h = TEXTURE_PIXEL_SIZE * 0.5; c = (texture(TEXTURE, UV + h) + texture(TEXTURE, UV - h) + texture(TEXTURE, UV + vec2(h.x, -h.y)) + texture(TEXTURE, UV + vec2(-h.x, h.y))) * 0.25; c.rgb /= max(c.a, 0.004); }
#ifdef STADT
	vec3 bf; float bt; float bk; stadtbild(welt, bf, bt, bk);
	bool verdeckt = bt > schluessel + 0.4;
#else
	vec4 t = texture(tiefe, welt / vec2(3200.0, 2000.0));
	float roh = floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5);
	bool verdeckt = roh > 0.5 && (roh / 512.0 - 60.0) > schluessel + 0.4;
#endif
	if (hell > 0.0) {
		float g = dot(c.rgb, vec3(0.3, 0.59, 0.11));
		vec3 h = pow(max(mix(vec3(g), c.rgb, 1.38), vec3(0.0)), vec3(0.92)) * 1.16;
		float o = texture(TEXTURE, UV + tp * vec2(-1.6, -1.6)).a, r = texture(TEXTURE, UV + tp * vec2(1.6, -1.0)).a;
		h += (vec3(0.08, 0.13, 0.15) * (1.0 - o) + vec3(0.09, 0.05, 0.07) * (1.0 - r)) * step(0.9, c.a);
		c.rgb = mix(c.rgb, h, hell * step(0.03, g));
	}
	if (tot > 0.0) { float g = dot(c.rgb, vec3(0.3, 0.59, 0.11)); c.rgb = mix(c.rgb, mix(vec3(g), c.rgb, 0.45) * vec3(0.80, 0.84, 0.86), tot); }
	c.rgb *= licht.rgb;
	if (saum.a > 0.0) {
		float a = c.a; vec2 p = tp * 1.5; float m = 0.0;
		m = max(m, texture(TEXTURE, UV + vec2(p.x, 0.0)).a); m = max(m, texture(TEXTURE, UV - vec2(p.x, 0.0)).a);
		m = max(m, texture(TEXTURE, UV + vec2(0.0, p.y)).a); m = max(m, texture(TEXTURE, UV - vec2(0.0, p.y)).a);
		if (a < 0.85 && m > 0.9) c = saum;
	}
	if (verdeckt) { c = vec4(0.55, 0.9, 0.87, c.a > 0.85 ? durchblick : 0.0); }
	COLOR = c;
}
