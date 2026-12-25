// Blut auf dem Boden. Bild: R = Ankunft (0 zuerst), G = Dicke, B = Deckung. Eckfarbe: rgb = Farbe, a = wie weit es geflossen ist.
#ifdef STADT
#include "stadt.gdshaderinc"
#else
uniform sampler2D tiefe : filter_nearest, repeat_disable;
#endif
uniform float hoehe = 2000.0;
varying vec2 welt; varying vec4 farbe;
void vertex(){ welt = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; farbe = COLOR; }
void fragment(){
	vec3 m = texture(TEXTURE, UV).rgb; vec2 e = TEXTURE_PIXEL_SIZE * 3.0;
	float t = m.r, p = farbe.a, a = smoothstep(p, p - 0.05, t) * m.b;
	float s = welt.y / 24.0 - hoehe / 48.0;
#ifdef STADT
	vec3 bf; float bt; float bk; stadtbild(welt, bf, bt, bk); bool verdeckt = bt > s + 0.4;
#else
	vec4 q = texture(tiefe, welt / vec2(3200.0, 2000.0)); float roh = floor(q.r * 255.0 + 0.5) * 256.0 + floor(q.g * 255.0 + 0.5);
	vec3 bf = vec3(0.3); bool verdeckt = roh > 0.5 && (roh / 512.0 - 60.0) > s + 0.4;
#endif
	// Dicke dort, wo es am laengsten steht; Rand duenn und heller, ganz aussen ein dunkler Saum
	float d = clamp((p - t) * 2.4, 0.0, 1.0) * (0.55 + 0.45 * m.g);
	vec3 c = mix(farbe.rgb * 1.35, farbe.rgb * 0.36, smoothstep(0.05, 0.62, d));
	c *= 1.0 - 0.45 * smoothstep(p - 0.10, p - 0.015, t);
	// Glanz vom bedeckten Himmel auf der gewoelbten Kante
	vec2 n = vec2(texture(TEXTURE, UV + vec2(e.x, 0.0)).r - texture(TEXTURE, UV - vec2(e.x, 0.0)).r, texture(TEXTURE, UV + vec2(0.0, e.y)).r - texture(TEXTURE, UV - vec2(0.0, e.y)).r);
	float g = clamp(dot(n, vec2(0.5, 0.85)) * 9.0, 0.0, 1.0);
	c += vec3(0.62, 0.68, 0.70) * g * g * 0.30 * smoothstep(0.02, 0.25, d);
	float grund = dot(bf, vec3(0.33)); c *= 0.80 + 0.5 * grund;                 // der Boden scheint durch
	COLOR = vec4(c, verdeckt ? 0.0 : a * mix(0.74, 0.95, smoothstep(0.0, 0.35, d)));
}
