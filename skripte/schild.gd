class_name Schild extends PanelContainer
## Glasplatte mit angeschnittenen Ecken, Neonkante und feinen Abtastlinien.
@export var rand := 22
var farbe := Stil.EMAILLE
var kante := Stil.WASSER

static func neu(r := 22, c := Stil.EMAILLE) -> Schild:
	var s := Schild.new()
	s.rand = r; s.farbe = c
	var sb := StyleBoxEmpty.new()
	sb.set_content_margin_all(r); s.add_theme_stylebox_override("panel", sb)
	s.theme = Stil.thema
	return s

func _draw() -> void:
	var k := minf(26, size.y * .22); var w := size.x; var h := size.y
	var p := PackedVector2Array([Vector2(0, 0), Vector2(w - k, 0), Vector2(w, k), Vector2(w, h), Vector2(k, h), Vector2(0, h - k)])
	var sch := PackedVector2Array()
	for q in p: sch.append(q + Vector2(0, 6))
	draw_colored_polygon(sch, Color(0, 0, 0, .4))
	draw_colored_polygon(p, Color(farbe, .94))
	for y in range(4, int(h), 4): draw_line(Vector2(maxf(0, k - (h - y)), y), Vector2(w - maxf(0, k - y), y), Color(1, 1, 1, .014), 1)
	p.append(p[0])
	draw_polyline(p, Color(kante, .16), 7, true); draw_polyline(p, Color(kante, .85), 1.6, true)
	draw_line(Vector2(0, 0), Vector2(minf(90, w * .3), 0), Stil.KORALLE, 4); draw_line(Vector2(w, h), Vector2(w - minf(90, w * .3), h), Stil.KORALLE, 4)
