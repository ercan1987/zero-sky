// Spielfigur in 3D: Knochen, Gesichtsregler und Statur im Punktprogramm, dasselbe Licht wie bei den vorgerechneten Figuren (werkzeuge/figuren/blitz.c).
uniform int art = 0;               // 0 Stoff mit Bild, 1 Farbe je Punkt, 2 Haut, 3 Auge, 4 Braue, 5 Haar, 6 Boden
uniform bool am_kopf = false;
uniform bool nur_tiefe = false;    // fuer die Schattenkarte
uniform highp sampler2D knochen : filter_nearest, repeat_disable;
uniform highp sampler2D form_d : filter_nearest, repeat_disable;
uniform highp sampler2D form_n : filter_nearest, repeat_disable;
uniform float bild_a = 0.0;
uniform float bild_b = 0.0;
uniform float misch = 0.0;
uniform float statur = 0.0;
uniform float groesse = 1.0;
uniform float ohne_tank = 9.0;     // unter Kleidung verschwindet der Tornister des Anzugs
uniform vec3 versatz = vec3(0.0);  // Rucksack ueber dickem Panzer
uniform vec3 kopf = vec3(0.0);
uniform int kopfknochen = 0;
uniform sampler2D bild : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bild2 : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float bild_misch = 0.0;
uniform sampler2D relief : filter_linear_mipmap, repeat_disable;
uniform sampler2D ebene1 : filter_linear_mipmap, repeat_disable;
uniform sampler2D ebene2 : filter_linear_mipmap, repeat_disable;
uniform sampler2D ebene3 : filter_linear_mipmap, repeat_disable;
uniform float dreck = 1.0;
uniform vec3 brand = vec3(0.0);    // Gesicht, Hals und Arm, Russ
uniform vec3 narben = vec3(0.0);
uniform vec3 hautton = vec3(1.0);
uniform float rotton = 0.35;
uniform vec4 ton = vec4(1.0, 1.0, 1.0, 0.0); // Umfaerben: Farbe und Staerke
uniform vec3 haarfarbe = vec3(0.05);
uniform vec3 brauenfarbe = vec3(0.05);
uniform vec3 bartfarbe = vec3(0.05);
uniform float haarboden = 0.0;
uniform float bartboden = 0.0;
uniform float grau = 0.0;
uniform highp sampler2D haar_p : filter_nearest, repeat_disable;
uniform highp sampler2D haar_a : filter_nearest, repeat_disable;
uniform highp sampler2D haar_e : filter_nearest, repeat_disable;
uniform int haar_n = 0;
uniform float haar_dicke = 1.0;
uniform float haar_min = 0.0;      // Mindestbreite in Bildpunkten
uniform float haar_hut = 9.0;      // Straehnen oberhalb dieser Hoehe verschwinden unter der Muetze
uniform highp sampler2D schatten : filter_nearest, repeat_disable;
uniform highp mat4 schatten_m;
uniform float schatten_an = 0.0;
uniform float schatten_weich = 0.03;
uniform float bias_ = 0.35;
uniform vec4 blitz = vec4(0.0);    // Ort des Muendungsfeuers, Staerke
uniform vec3 blitzfarbe = vec3(1.0);
uniform float hell = 1.0;
uniform float verschleiss = 0.0;   // Kleidung und Panzer: Kratzer, Staub und Gewebe, gerechnet aus der Lage am Koerper
varying highp vec3 wn;
varying highp vec3 wp;
varying highp vec3 np;
varying vec3 ht;
varying float weg;
ivec2 px(int i, int b) { return ivec2(i % b, i / b); }
vec4 anker(sampler2D t, vec4 a) {
	float w1 = floor(a.w / 4096.0), w2 = a.w - w1 * 4096.0; w1 /= 4095.0; w2 /= 4095.0;
	return texelFetch(t, px(int(a.x + 0.5), 160), 0) * (1.0 - w1 - w2) + texelFetch(t, px(int(a.y + 0.5), 160), 0) * w1 + texelFetch(t, px(int(a.z + 0.5), 160), 0) * w2;
}
mat4 gelenk(int b, int z) {
	vec4 x = texelFetch(knochen, ivec2(b * 3, z), 0), y = texelFetch(knochen, ivec2(b * 3 + 1, z), 0), w = texelFetch(knochen, ivec2(b * 3 + 2, z), 0);
	return transpose(mat4(x, y, w, vec4(0.0, 0.0, 0.0, 1.0)));
}
mat4 gelenkm(int b) {
	mat4 m = gelenk(b, int(bild_a));
	if (misch > 0.001) m = m * (1.0 - misch) + gelenk(b, int(bild_b)) * misch;
	return m;
}
vec3 g3(vec3 p) { return vec3(p.x, p.z, -p.y); }
void vertex() {
	vec3 p = VERTEX, n = NORMAL; weg = 0.0; mat4 M; np = p;
	if (art == 6) { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = vec3(0.0, 1.0, 0.0); }
	else {
		if (art == 5) {
			int s = int(p.x + 0.5), k = int(p.y + 0.5); float seite = p.z;
			if (s >= haar_n) { weg = 1.0; p = vec3(0.0); s = 0; }
			ivec2 gr = textureSize(haar_p, 0); int i = s * 6 + k;
			vec4 q = texelFetch(haar_p, px(i, gr.x), 0); vec3 v = texelFetch(haar_p, px(s * 6 + max(k - 1, 0), gr.x), 0).xyz, h = texelFetch(haar_p, px(s * 6 + min(k + 1, 5), gr.x), 0).xyz;
			ivec2 ag = textureSize(haar_a, 0); vec4 a = texelFetch(haar_a, px(s, ag.x), 0), e = texelFetch(haar_e, px(s, ag.x), 0);
			vec3 d = anker(form_d, a).xyz; if (e.z > haar_hut || (haar_hut < 8.0 && texelFetch(haar_p, px(s * 6, gr.x), 0).y < -0.020 && texelFetch(haar_p, px(s * 6, gr.x), 0).z > 0.045)) weg = 1.0;
			p = q.xyz + kopf + d; M = gelenkm(kopfknochen); vec3 t = normalize(mat3(M) * (h - v));
			vec4 w = MODEL_MATRIX * vec4(g3((M * vec4(p, 1.0)).xyz) * groesse, 1.0); vec3 tw = normalize(mat3(MODEL_MATRIX) * g3(t));
			vec4 vp = VIEW_MATRIX * w; vec3 tv = normalize(mat3(VIEW_MATRIX) * tw + vec3(1e-5)); vec2 sn = normalize(vec2(-tv.y, tv.x) + vec2(1e-5));
			float br = q.w * haar_dicke * (1.0 - 0.6 * float(k) / 5.0); float zz = PROJECTION_MATRIX[3][3] > 0.5 ? 1.0 : -vp.z; br = max(br, haar_min * zz / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y));
			vp.xy += sn * br * seite; if (weg > 0.5) vp.xyz = vec3(0.0, 0.0, 100.0);
			float grz = e.y > 0.5 || fract(e.x * 91.7) < grau ? 1.0 : 0.0;
			vec3 f = mix(haarfarbe, vec3(0.36, 0.35, 0.33), grz) * (1.0 + e.x); float sp = float(k) / 5.0;
			COLOR = vec4(f, mix(0.30, 1.0, smoothstep(0.0, 0.8, sp))); wp = w.xyz; ht = tw; wn = normalize(w.xyz - (MODEL_MATRIX * vec4(g3((M * vec4(kopf + vec3(0.0, 0.01, 0.07), 1.0)).xyz) * groesse, 1.0)).xyz);
			VERTEX = (inverse(MODELVIEW_MATRIX) * vp).xyz;
		} else {
			if (am_kopf) { p += anker(form_d, CUSTOM1).xyz; n = normalize(n + anker(form_n, CUSTOM1).xyz); }
			if ((np.y > ohne_tank && np.z > 0.20) || np.y > ohne_tank + 0.045) weg = 1.0;
			vec4 q = CUSTOM0; p += versatz; p += (vec3(mod(q.z, 4096.0), floor(q.z / 4096.0), q.w) / 4095.0 * 0.1 - 0.05) * statur;
			vec3 ix = vec3(mod(q.x, 256.0), mod(floor(q.x / 256.0), 256.0), floor(q.x / 65536.0)), w = vec3(mod(q.y, 256.0), mod(floor(q.y / 256.0), 256.0), floor(q.y / 65536.0)) / 255.0;
			M = gelenkm(int(ix.x + 0.5)) * w.x; if (w.y > 0.001) M += gelenkm(int(ix.y + 0.5)) * w.y; if (w.z > 0.001) M += gelenkm(int(ix.z + 0.5)) * w.z;
			VERTEX = g3((M * vec4(p, 1.0)).xyz) * groesse; NORMAL = g3(normalize(mat3(M) * n));
			wn = normalize(mat3(MODEL_MATRIX) * NORMAL); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		}
	}
}
float tiefe(vec3 t) { t = (t * 255.0 - 100.0) / 127.0; float g = (floor(t.r * 16.0 - t.g + 0.5) + t.g) / 16.0; return (floor(g * 256.0 - t.b + 0.5) + t.b) / 256.0; }
float licht_da(vec3 p, vec3 n, float weich, vec2 fc) {
	if (schatten_an < 0.5) return 1.0;
	vec4 q = schatten_m * vec4(p + n * 0.012, 1.0); vec2 u = q.xy * 0.5 + 0.5; u.y = 1.0 - u.y; float z = q.z; if (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) return 1.0;
	float s = 0.0, dr = fract(sin(dot(floor(fc), vec2(12.99, 78.23))) * 43758.5) * 6.28;
	for (int i = 0; i < 12; i++) { float r = sqrt((float(i) + 0.5) / 12.0) * weich, w = float(i) * 2.4 + dr; vec4 t = texture(schatten, u + vec2(cos(w), sin(w)) * r); float d = t.a > 0.5 ? tiefe(t.rgb) : 1.0; s += step(z - 0.0008 - r * bias_, d); }
	return s / 12.0;
}
vec3 ls(vec3 c) { return pow(max(c, vec3(0.0)), vec3(2.2)); }
float zu3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float ra3(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(zu3(i), zu3(i + vec3(1, 0, 0)), f.x), mix(zu3(i + vec3(0, 1, 0)), zu3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(zu3(i + vec3(0, 0, 1)), zu3(i + vec3(1, 0, 1)), f.x), mix(zu3(i + vec3(0, 1, 1)), zu3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
float fb3(vec3 p) { return ra3(p) * 0.5 + ra3(p * 2.1 + 7.0) * 0.28 + ra3(p * 4.3 + 3.0) * 0.22; }
float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }
// Der Browser-Renderer schickt die Farbe am Ende durch sRGB->linear (Naeherung)->sRGB. Das hier hebt den Fehler in den Tiefen auf.
vec3 aus(vec3 c) { c = clamp(c, 0.0, 1.0); vec3 z = pow((c + 0.055) / 1.055, vec3(2.4)), x = c + 0.012; for (int i = 0; i < 3; i++) x -= (x * (x * (x * 0.305306011 + 0.682171111) + 0.012522878) - z) / (x * (x * 0.915918 + 1.364342) + 0.012522878); return clamp(x, 0.0, 1.0); }
void fragment() {
	if (weg > 0.01) discard;
	if (nur_tiefe) {
		if (art == 0 && texture(bild, UV).a < 0.5) discard;
		if (art == 3 || art == 4) discard;
		float z = clamp((schatten_m * vec4(wp, 1.0)).z, 0.0, 0.9999); ALBEDO = aus((vec3(z, fract(z * 16.0), fract(z * 256.0)) * 127.0 + 100.0) / 255.0);
	} else if (art == 6) {
		float a = 0.62 * (1.0 - licht_da(wp, vec3(0.0, 1.0, 0.0), schatten_weich * 4.0, FRAGCOORD.xy)); float r = length(wp.xz * vec2(1.0, 1.15)); a = 1.0 - (1.0 - a) * (1.0 - 0.55 * exp(-r * r * 9.0)); ALBEDO = vec3(0.0); 
#ifdef BODEN
		ALPHA = a * smoothstep(1.35, 0.7, r);
#endif

	} else {
		vec3 n = normalize(wn), v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz), c; float ao = mix(0.22, 1.0, pow(COLOR.a, 0.75)), ra = clamp(UV2.x, 0.12, 1.0), me = UV2.y, glut = 0.0, nass = 0.0, duenn = 0.0;
		if (art == 0) {
			vec4 t = texture(bild, UV); if (t.a < 0.5) discard; c = ls(t.rgb);
			vec3 dx = dFdx(wp), dy = dFdy(wp); vec2 u = vec2(UV.x, -UV.y), ux = dFdx(u), uy = dFdy(u); vec3 px_ = cross(dy, n), py_ = cross(n, dx); vec3 T = px_ * ux.x + py_ * uy.x, B = px_ * ux.y + py_ * uy.y; float im = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12));
			vec3 m = texture(relief, UV).xyz * 2.0 - 1.0; if (dot(n, v) < 0.0) { n = -n; } n = normalize(T * im * m.x * 1.3 + B * im * m.y * 1.3 + n * max(m.z, 0.2));
		} else if (art == 1) { c = ls(COLOR.rgb); if (me > 1.5) { glut = 2.6; me = 0.0; }
			else if (verschleiss > 0.0 && ra > 0.15) {
				vec3 q = np + 5.0; float fe = clamp(1.0 - length(dFdx(np)) / 0.006, 0.0, 1.0), ho = 0.0; float grob = fb3(q * 16.0), feinr = fb3(q * 88.0 + 0.03 * grob), lauf = fb3(vec3(q.x * 70.0, q.y * 70.0, q.z * 7.0));
				if (ra > 0.80) { // Stoff
					float w = sin(q.x * 1100.0 + q.y * 700.0) * sin(q.z * 1250.0); c *= mix(1.0, 0.86 + 0.24 * w, fe * 0.8); ho = w * 0.0004 * fe; c *= 0.72 + 0.56 * feinr; c = mix(c, vec3(0.045, 0.036, 0.028), smoothstep(0.50, 0.74, grob) * 0.62 * verschleiss); c = mix(c, c * 1.5 + 0.02, smoothstep(0.62, 0.8, feinr) * 0.25);
				} else { // Lack und Metall: abgeplatzt, zerkratzt, Laufspuren
					float ab = smoothstep(0.50, 0.60, grob) * smoothstep(0.605, 0.655, feinr * 0.55 + grob * 0.45 + (1.0 - ao) * 0.32), kr = smoothstep(0.80, 0.86, ra3(vec3(q.x * 34.0 + q.z * 190.0, q.y * 30.0, q.z * 34.0 - q.x * 160.0))) * step(0.45, grob);
					vec3 nackt = mix(vec3(0.15, 0.145, 0.14), vec3(0.16, 0.065, 0.028), smoothstep(0.42, 0.62, lauf)); float weg_ = max(ab, kr * 0.7) * verschleiss * (me > 0.6 ? 0.45 : 0.92); c = mix(c * (0.80 + 0.36 * lauf), nackt, weg_); ho = -weg_ * 0.0012 + feinr * 0.0010; me = max(me, weg_ * 0.45); ra = mix(clamp(ra + (feinr - 0.5) * 0.35, 0.16, 1.0), 0.55, weg_);
					float dr = smoothstep(0.38, 0.80, lauf * 0.50 + fb3(q * 7.0) * 0.62); c = mix(c, vec3(0.050, 0.040, 0.030), dr * 0.66 * verschleiss); ra = mix(ra, 0.85, dr * 0.7); me *= 1.0 - dr * 0.5;
				}
				vec3 dx = dFdx(wp), dy = dFdy(wp); vec3 r1 = cross(dy, n), r2 = cross(n, dx); float de = dot(dx, r1); vec3 gr = sign(de) * (dFdx(ho) * r1 + dFdy(ho) * r2); n = normalize(abs(de) * n - gr * fe);
			} }
		else if (art == 2) {
			c = ls(mix(texture(bild, UV).rgb, texture(bild2, UV).rgb, bild_misch)); float g = lum(sqrt(c)); c *= hautton; vec3 e1 = texture(ebene1, UV).rgb, e2 = texture(ebene2, UV).rgb * brand, e3 = texture(ebene3, UV).rgb * narben; float hf = lum(hautton) * 0.8 + 0.2;
			c = mix(vec3(lum(c)), c, 0.80) * 0.94; c = mix(c, c * vec3(1.05, 0.52, 0.42), e1.g * rotton);
			c = mix(c, vec3(0.030, 0.019, 0.012), e1.r * 0.62 * dreck); c = mix(c, vec3(0.10, 0.014, 0.008), e1.b * 0.72 * dreck);
			float br = max(e2.r, e2.g); c = mix(c, mix(vec3(0.30, 0.055, 0.035), vec3(0.44, 0.17, 0.11), smoothstep(0.55, 0.95, br)) * mix(0.30, 1.0, hf), smoothstep(0.05, 0.3, br) * 0.88); nass = smoothstep(0.2, 0.6, br) * 0.5;
			c = mix(c, vec3(0.012, 0.0075, 0.0055), e2.b * 0.66);
			float na = max(e3.r, max(e3.g, e3.b)); c = mix(c, mix(vec3(0.33, 0.095, 0.070), vec3(0.55, 0.32, 0.25), smoothstep(0.5, 0.9, na)) * mix(0.6, 1.0, hf), smoothstep(0.1, 0.45, na) * 0.85);
			c = mix(c, vec3(0.045, 0.014, 0.009), (1.0 - smoothstep(0.3, 0.95, ao)) * 0.35);
			vec3 q = np - kopf; float hb = smoothstep(0.0, 0.014, q.z - 0.100 + 0.45 * max(0.0, q.y + 0.03) - 0.012 * g) * step(0.0, 0.03 + q.z); c = mix(c, haarfarbe * 0.55 + c * 0.06, hb * haarboden);
			float bb = smoothstep(0.004, -0.010, q.z - 0.004 - 0.55 * max(0.0, q.y + 0.055)) * smoothstep(-0.092, -0.074, q.z) * smoothstep(0.0, -0.02, q.y) * (1.0 - smoothstep(0.032, 0.024, abs(q.x)) * smoothstep(-0.052, -0.047, q.z) * smoothstep(-0.024, -0.028, q.z)) * (1.0 - smoothstep(0.030, 0.022, abs(q.x)) * smoothstep(-0.024, -0.019, q.z)); c = mix(c, bartfarbe * 0.9 + c * 0.2, bb * bartboden);
			// Poren und Narben als feines Relief
			float ho = g * 0.0045 - e1.b * 0.0012 * dreck + na * 0.0016 + br * 0.0022; vec3 dx = dFdx(wp), dy = dFdy(wp); vec3 r1 = cross(dy, n), r2 = cross(n, dx); float de = dot(dx, r1); vec3 gr = sign(de) * (dFdx(ho) * r1 + dFdy(ho) * r2); float f = clamp(1.0 - length(dx) / 0.004, 0.0, 1.0); n = normalize(abs(de) * n - gr * f * 0.9);
			ra = 0.46 + 0.22 * e1.r - 0.18 * nass; me = 0.0; duenn = 1.0;
		} else if (art == 3) { vec4 t = texture(bild, UV); if (t.a < 0.5) discard; c = ls(t.rgb) * vec3(0.72, 0.68, 0.62); ra = 0.13; ao = 0.72; }
		else if (art == 4) { vec4 t = texture(bild, UV); if (t.a < 0.35) discard; c = brauenfarbe * 0.9; ao = 0.9; }
		else { c = COLOR.rgb; }
		if (ton.a > 0.0 && art < 2) { float l = lum(c); c = mix(c, ton.rgb * l * 2.5, ton.a); }
		if (dot(n, v) < -0.15) n = -n;
		vec3 nb = vec3(n.x, -n.z, n.y), vb = vec3(v.x, -v.z, v.y);
		vec3 amb = mix(vec3(0.17, 0.15, 0.13), vec3(0.47, 0.59, 0.67), smoothstep(-0.7, 0.9, nb.z)) * ao;
		vec3 LO[3] = { normalize(vec3(-2.4, -2.2, 3.4)), normalize(vec3(2.6, 1.2, 1.6)), normalize(vec3(-1.6, 2.6, 1.4)) }; vec3 LF[3] = { vec3(3.05, 2.45, 1.80), vec3(0.45, 1.25, 1.42), vec3(1.25, 0.62, 0.80) };
		float sch = licht_da(wp, n, schatten_weich, FRAGCOORD.xy); vec3 li = amb, sp = vec3(0.0);
		for (int l = 0; l < 3; l++) {
			float da = l == 0 ? sch : smoothstep(0.25, 0.8, ao);
			if (art == 5) { vec3 t = normalize(vec3(ht.x, -ht.z, ht.y)); float tl = dot(t, LO[l]); float nl = smoothstep(-0.35, 0.65, dot(nb, LO[l])); li += LF[l] * da * nl * sqrt(max(0.0, 1.0 - tl * tl)) * 0.42; vec3 h = normalize(LO[l] + vb); float th = dot(t, h); sp += LF[l] * da * nl * pow(max(0.0, sqrt(max(0.0, 1.0 - th * th))), 60.0) * 0.045; continue; }
			float nl = dot(nb, LO[l]); if (duenn > 0.5) { li += LF[l] * da * vec3(0.16, 0.045, 0.02) * smoothstep(-0.35, 0.05, nl) * (1.0 - smoothstep(0.05, 0.45, nl)); }
			if (nl <= 0.0) continue; vec3 h = normalize(LO[l] + vb); float nh = max(dot(nb, h), 0.0), a2 = ra * ra * ra * ra + 0.02 * (art == 3 ? 0.02 : 1.0), dn = nh * nh * (a2 - 1.0) + 1.0, dd = min(a2 / (3.14159 * dn * dn), 40.0), fr = 0.04 + 0.96 * pow(1.0 - max(dot(h, vb), 0.0), 5.0);
			li += LF[l] * nl * da; sp += LF[l] * nl * da * dd * mix(vec3(fr), c, me) * 0.5;
		}
		if (blitz.w > 0.0) { vec3 d = blitz.xyz - wp; float r = length(d); li += blitzfarbe * blitz.w * max(dot(n, d / max(r, 0.01)), 0.0) / (0.06 + r * r); }
		vec3 o = glut > 0.0 ? c * glut : c * (1.0 - 0.75 * me) * li * (art == 5 ? 0.62 / 0.62 : 1.0) + sp + me * c * amb * 0.55;
		o = pow(clamp((1.0 - exp(-o)) * hell, 0.0, 1.0), vec3(1.0 / 2.2)); o = clamp(o + 0.22 * (o - 0.40) * (1.0 - abs(2.0 * o - 1.0)), 0.0, 1.0);
		ALBEDO = aus(o);
	}
}
