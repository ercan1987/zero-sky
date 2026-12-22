shader_type canvas_item;
// Verdeckt Figuren pixelgenau mit der Tiefeninformation der vorgerenderten Karte.
uniform sampler2D tiefe : filter_nearest, repeat_disable;
uniform float schluessel = 0.0;
uniform vec4 licht : source_color = vec4(1.0);
uniform vec4 saum : source_color = vec4(0.0);
uniform float durchblick = 0.0;
varying vec2 welt;
void vertex(){ welt = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }
void fragment(){
	vec4 c = texture(TEXTURE, UV);
	vec4 t = texture(tiefe, welt / vec2(3200.0, 2000.0));
	float roh = floor(t.r * 255.0 + 0.5) * 256.0 + floor(t.g * 255.0 + 0.5);
	bool verdeckt = roh > 0.5 && (roh / 512.0 - 60.0) > schluessel + 0.4;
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
