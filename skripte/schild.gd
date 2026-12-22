class_name Schild extends PanelContainer
## Emailleschild: gefuellte Platte mit eingerueckter Salzlinie und vier Schrauben.
@export var rand := 22
var farbe := Stil.EMAILLE

static func neu(r := 22, c := Stil.EMAILLE) -> Schild:
	var s := Schild.new()
	s.rand = r; s.farbe = c
	var sb := StyleBoxEmpty.new()
	sb.set_content_margin_all(r); s.add_theme_stylebox_override("panel", sb)
	s.theme = Stil.thema
	return s

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var sb := Stil.kasten(farbe, 12); sb.shadow_color = Color(0, 0, 0, .35); sb.shadow_size = 10; sb.shadow_offset = Vector2(0, 4)
	draw_style_box(sb, r)
	var li := StyleBoxFlat.new(); li.draw_center = false; li.border_color = Color(Stil.SALZ, .8); li.set_border_width_all(2); li.set_corner_radius_all(8)
	draw_style_box(li, r.grow(-7))
	if size.y > 90:
		for p in [Vector2(15, 15), Vector2(size.x - 15, 15), Vector2(15, size.y - 15), size - Vector2(15, 15)]:
			draw_circle(p, 3.2, Color(Stil.SALZ, .55)); draw_line(p - Vector2(2, 2), p + Vector2(2, 2), farbe.darkened(.3), 1.2)
