// Grosse Stadt aus Kacheln. Drei Ebenen: A Daecher zu, B vorderstes Haus offen, C auch das Haus dahinter offen.
uniform sampler2DArray s_a : filter_linear, repeat_disable;   // Farbe, Alpha = Kennung (Wasser 200, Licht 100)
uniform sampler2DArray s_b : filter_linear, repeat_disable;   // Farbe, Alpha = 255 - Hausnummer
uniform sampler2DArray s_t : filter_nearest, repeat_disable;  // Tiefe von A (r, g) und B (b, a)
uniform sampler2DArray s_c : filter_linear, repeat_disable;   // gerade Plaetze: Farbe und Hausnummer, ungerade: Tiefe
uniform sampler2D s_platz : filter_nearest, repeat_disable;   // je Kachel: r = Platz + 1, g = Platz in s_c + 1
uniform sampler2D s_lage : filter_nearest, repeat_disable;    // offene Haeuser und Sichtloch um die Spielfigur
uniform sampler2D s_vor : filter_linear, repeat_disable;      // grobes Bild, solange eine Kachel laedt
uniform vec2 s_mass = vec2(10240.0, 6144.0);
int s_nummer(vec4 v){ return 255 - int(v.a * 255.0 + 0.5); }
float s_tief(float h, float l){ float v = floor(h * 255.0 + 0.5) * 255.0 + floor(l * 255.0 + 0.5) - 1.0; return v < 0.5 ? -999.0 : (v - 1.0) / 20.0 - 140.0; }
float s_offen(int id, vec4 o){ return id == 0 ? 0.0 : max(id == int(o.x + 0.5) ? o.y : 0.0, id == int(o.z + 0.5) ? o.w : 0.0); }
void stadtbild(vec2 w, out vec3 farbe, out float tief, out float kennung){
	ivec2 k = ivec2(floor(w / 508.0)); vec2 pl = texelFetch(s_platz, clamp(k, ivec2(0), textureSize(s_platz, 0) - 1), 0).rg * 255.0;
	tief = -999.0; kennung = 0.0;
	if (pl.r < 0.5 || w.x < 0.0 || w.y < 0.0) { farbe = texture(s_vor, w / s_mass).rgb; return; }
	vec2 uv = (w - vec2(k) * 508.0 + 2.0) / 512.0; int z = int(pl.r + 0.5) - 1; ivec3 px = ivec3(ivec2(uv * 512.0), z);
	farbe = texture(s_a, vec3(uv, float(z))).rgb;
	float ke = texelFetch(s_a, px, 0).a; kennung = ke > 0.9 ? 0.0 : (ke > 0.6 ? 1.0 : 0.5);
	vec4 t = texelFetch(s_t, px, 0); tief = s_tief(t.r, t.g);
	int id = s_nummer(texelFetch(s_b, px, 0));
	if (id > 0) {
		vec4 o = texelFetch(s_lage, ivec2(0, 0), 0), e = texelFetch(s_lage, ivec2(1, 0), 0);
		float ei = e.z * (1.0 - smoothstep(0.66, 1.0, length((w - e.xy) * vec2(1.0, 1.12)) / 250.0));
		int cz = int(pl.g + 0.5) - 1, ib = 0; if (cz >= 0) ib = s_nummer(texelFetch(s_c, ivec3(px.xy, cz * 2), 0));
		float g2 = s_offen(ib, o), g = max(max(s_offen(id, o), g2), tief > e.w + 0.4 ? ei : 0.0);
		if (g > 0.0) {
			vec3 b = texture(s_b, vec3(uv, float(z))).rgb; float tb = s_tief(t.b, t.a);
			if (ib > 0) {
				if (tb > e.w + 0.4) g2 = max(g2, ei);
				vec4 d = texelFetch(s_c, ivec3(px.xy, cz * 2 + 1), 0);
				b = mix(b, texture(s_c, vec3(uv, float(cz * 2))).rgb, g2); if (g2 > 0.5) tb = s_tief(d.r, d.g);
			}
			farbe = mix(farbe, b, g); if (g > 0.5) { tief = tb; kennung = 0.0; }
		}
	}
}
