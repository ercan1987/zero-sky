shader_type canvas_item;
// Luftbild von Berlin, darueber alles, was noch niemand gesehen hat, als ziehender Aschedunst
uniform sampler2D maske : filter_linear, repeat_disable;
uniform sampler2D rauschen : filter_linear_mipmap, repeat_enable;
uniform vec2 guertel; uniform float guertel_r = 0.0; uniform float guertel_an = 1.0;
void fragment() {
	vec2 p = UV * vec2(3200.0, 1800.0);
	vec3 c = texture(TEXTURE, UV).rgb;
	float n = texture(rauschen, UV * vec2(3.2, 1.8) + TIME * vec2(.006, .002)).r, m = texture(rauschen, UV * vec2(7.0, 4.0) - TIME * vec2(.009, .004)).r;
	c *= .93 + .14 * texture(rauschen, UV * vec2(1.6, .9) + TIME * vec2(.011, .0)).r;
	// Stoerfeld: feine Ringe, die nach innen laufen
	float d = distance(p, guertel);
	if (guertel_an > .0) {
		float in_r = smoothstep(guertel_r + 6.0, guertel_r - 30.0, d); float w = sin(d * .22 + TIME * 3.0 + m * 6.0);
		c = mix(c, c * vec3(.55, .45, .75), in_r * .55); c += vec3(.9, .12, .5) * in_r * smoothstep(.93, 1.0, w) * (.15 + .4 * step(.82, fract(TIME * 1.7 + n * 3.0)));
		c += vec3(1.0, .18, .55) * smoothstep(5.0, .0, abs(d - guertel_r + (m - .5) * 14.0)) * .75;
	}
	float s = texture(maske, UV).r; float k = smoothstep(.34, .70, s + (m - .5) * .5 + (n - .5) * .25);
	vec3 asche = mix(vec3(.040, .050, .064), vec3(.205, .215, .232), smoothstep(.25, .8, n * .6 + m * .4));
	vec2 g = abs(fract(p / 200.0 - .5) - .5) * 200.0; asche += vec3(.02, .05, .06) * smoothstep(1.6, .0, min(g.x, g.y));
	c = mix(asche, c, k); c += vec3(.10, .32, .36) * smoothstep(.0, .5, k) * smoothstep(1.0, .5, k) * .22;
	COLOR = vec4(c, 1.0);
}
