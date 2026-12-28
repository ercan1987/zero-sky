class_name Sprechblase extends PanelContainer
## Was jemand im Vorbeigehen sagt: haengt ueber dem Kopf und geht mit.
var f: Figur
var _l: Label
var _da := 0.0
var _dauer := 3.0
var _zipfel := Control.new()

static func neu(wer: Figur, t: String) -> Sprechblase:
	var b := Sprechblase.new(); b.f = wer; b.mouse_filter = MOUSE_FILTER_IGNORE; b.z_index = 60
	var st := StyleBoxFlat.new(); st.bg_color = Color(Stil.TINTE, .92); st.border_color = Color(Stil.SALZ, .55); st.set_border_width_all(2); st.set_corner_radius_all(9); st.content_margin_left = 14; st.content_margin_right = 14; st.content_margin_top = 7; st.content_margin_bottom = 9; b.add_theme_stylebox_override("panel", st)
	t = t.strip_edges().trim_prefix("»").trim_suffix("«"); b._l = Stil.text(t, 23, Stil.SALZ, null, true); b._l.mouse_filter = MOUSE_FILTER_IGNORE
	var br := Stil.schrift.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x; b._l.custom_minimum_size.x = clampf(br + 6, 40, 330); b._l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(b._l)
	b._dauer = clampf(1.8 + t.length() * .062, 2.4, 11.0); b._zipfel.top_level = false; b._zipfel.mouse_filter = MOUSE_FILTER_IGNORE; b.modulate.a = 0; return b

func _process(dt: float) -> void:
	if not is_instance_valid(f) or f.tot or not f.visible: queue_free(); return
	_da += dt; reset_size()
	var zoom: float = f.karte.kamera.zoom.x; scale = Vector2.ONE / maxf(zoom, .01) # auf dem Schirm immer gleich gross
	position = f.scheitel() + Vector2(-size.x * scale.x / 2, -(size.y + 16) * scale.y)
	var c: Vector2 = f.karte.kamera.get_screen_center_position(); var h: Vector2 = get_viewport_rect().size / zoom / 2 - Vector2(12, 12) * scale.x # am Rand bleibt sie lesbar
	if f.karte.im_bild(f.position, 60): position.x = clampf(position.x, c.x - h.x, c.x + h.x - size.x * scale.x); position.y = maxf(position.y, c.y - h.y)
	modulate.a = clampf(minf(_da * 6, (_dauer - _da) * 3), 0, 1) * (0.0 if f.verborgen else 1.0); queue_redraw()
	if _da > _dauer: queue_free()

func _draw() -> void:
	var x := clampf((f.scheitel().x - position.x) / scale.x, 20, size.x - 20) if is_instance_valid(f) else size.x / 2; var y := size.y - 2
	draw_colored_polygon(PackedVector2Array([Vector2(x - 9, y), Vector2(x + 9, y), Vector2(x, y + 13)]), Color(Stil.TINTE, .92)); draw_polyline(PackedVector2Array([Vector2(x - 9, y), Vector2(x, y + 13), Vector2(x + 9, y)]), Color(Stil.SALZ, .55), 2, true)
