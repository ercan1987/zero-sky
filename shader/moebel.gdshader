shader_type canvas_item;
// Umriss eines Moebels: die Maske kommt mit einem Viertel der Kartenaufloesung und wird hier geglaettet
uniform vec4 farbe : source_color = vec4(1.0, .8, .3, 1.0);
uniform float staerke = 0.0;
uniform float fuellung = 0.0;
uniform sampler2D maske : filter_linear, repeat_disable;
void fragment() {
	vec2 s = 1.0 / vec2(textureSize(maske, 0));
	float v = texture(maske, UV).r * .4;
	for (int i = 0; i < 4; i++) { vec2 d = vec2(i < 2 ? (i == 0 ? 1.0 : -1.0) : 0.0, i < 2 ? 0.0 : (i == 2 ? 1.0 : -1.0)); v += texture(maske, UV + d * s * .7).r * .15; }
	float rand = smoothstep(.12, .42, v) * (1.0 - smoothstep(.52, .86, v));
	float drin = smoothstep(.45, .8, v);
	COLOR = vec4(farbe.rgb * (rand > .4 ? 1.15 : 1.0), clamp(rand * staerke + drin * fuellung, 0.0, 1.0));
}
