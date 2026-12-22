shader_type canvas_item;
// Karte mit ziehenden Wolkenschatten und optionaler Flut (Titel und Schlussbilder).
uniform sampler2D tiefe : filter_nearest, repeat_disable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform float pegel = 0.0;
uniform float wolken = 0.16;
void fragment(){
	vec3 c = texture(TEXTURE, UV).rgb;
	float w = texture(rauschen, UV * vec2(1.6, 1.0) * 0.55 + vec2(TIME * 0.006, TIME * 0.003)).r;
	c *= 1.0 - wolken * smoothstep(0.42, 0.80, w);
	if (pegel > 0.001) {
		float h = texture(tiefe, UV).b * 255.0 / 18.0;
		vec2 q = UV * vec2(16.0, 20.0);
		float n = texture(rauschen, q * 0.35 + vec2(TIME * 0.02, -TIME * 0.013)).r + texture(rauschen, q * 0.6 - vec2(TIME * 0.017, TIME * 0.021)).r;
		float l = pegel * 4.0 + (n - 1.0) * 0.25;
		float d = l - h;
		if (d > 0.0) {
			vec3 tief = mix(vec3(0.16, 0.50, 0.50), vec3(0.03, 0.20, 0.27), clamp(d / 2.6, 0.0, 1.0));
			float glanz = pow(clamp(1.0 - abs(n - 1.0) * 7.0, 0.0, 1.0), 2.5) * 0.42;
			vec3 wasser = mix(c * vec3(0.55, 0.85, 0.85), tief, clamp(0.35 + d * 0.42, 0.0, 0.93)) + glanz * vec3(0.45, 0.42, 0.36);
			float schaum = smoothstep(0.16, 0.02, d) * step(0.05, h);
			c = mix(wasser, vec3(0.95, 0.97, 0.94), schaum * 0.8);
		}
	}
	COLOR = vec4(c, 1.0);
}
