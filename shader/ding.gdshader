shader_type canvas_item;
// Leuchtrand um benutzbare Dinge. Textur: R = Objekt, G = Linie, B = Schein nach aussen.
uniform vec4 farbe : source_color = vec4(1.0, 0.7, 0.23, 1.0);
uniform float staerke = 0.0;
uniform float fuellung = 0.0;
void fragment(){
	vec3 m = texture(TEXTURE, UV).rgb;
	float puls = 0.86 + 0.14 * sin(TIME * 3.2);
	float a = max(m.g, m.b * 0.55) * staerke * puls;
	vec3 c = mix(farbe.rgb, vec3(1.0), m.g * 0.25 * staerke);
	COLOR = vec4(c, clamp(max(a, m.r * fuellung), 0.0, 1.0));
}
