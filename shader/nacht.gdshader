shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform vec3 nacht = vec3(.19, .24, .37);
uniform vec3 licht[8];
uniform int anzahl = 0;
uniform vec2 masse = vec2(1600., 900.);
uniform float blitz = 0.;
void fragment() {
	vec2 p = UV * masse; float h = 0.;
	for (int i = 0; i < anzahl; i++) { vec2 d = (p - licht[i].xy) * vec2(1., 1.5); float r = max(licht[i].z, 1.); h = max(h, 1. - smoothstep(.12, 1., length(d) / r)); }
	float rand = 1. - .35 * smoothstep(.45, 1.1, length((UV - .5) * vec2(1.4, 1.)));
	vec3 c = mix(nacht * rand, vec3(.96, .95, .90), h * .92);
	COLOR = vec4(mix(c, vec3(1.35, 1.3, 1.2), clamp(blitz * 1.6, 0., 1.)), 1.);
}
