class_name Blickmenue extends Schild
## Rechtsklick: Beschreibung und alles, was man hier tun kann.
static func zeige(hud: Hud, k: Karte, w: Variant, z: Vector2i, wo: Vector2) -> Blickmenue:
	var t: Array = Blick.figur(k, w) if w is Figur else (Blick.ding(k, w) if w is String else ([w.anzeigename(), "Fundstück", Ausbau.TOVE[w.ding][1] if Ausbau.TOVE.has(w.ding) else str(Daten.GEGENSTAENDE[w.ding].txt)] if w is Fund else Blick.feld(k, z)))
	var m := Blickmenue.new(); m.add_theme_stylebox_override("panel", Schild.neu(18).get_theme_stylebox("panel")); hud.add_child(m); m.z_index = 5
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); v.custom_minimum_size.x = 370; m.add_child(v)
	v.add_child(Stil.text(t[0], 25, Stil.SALZ, Stil.schwer, true))
	if t[1] != "": v.add_child(Stil.text(t[1], 19, Stil.WASSER, null, true))
	if t[2] != "": v.add_child(Stil.text(t[2], 19, Color("c9d5df"), Stil.schrift, true))
	for a in Blick.taten(k, w, z, hud):
		var b := Stil.knopf(a[1], func(): hud.blick_zu(); a[2].call(), 21); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.disabled = not a[3]; b.custom_minimum_size.y = 40; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		for s in ["normal", "hover", "pressed", "disabled"]: var sb: StyleBoxFlat = Stil.thema.get_stylebox(s, "Button").duplicate(); sb.content_margin_left = 50; b.add_theme_stylebox_override(s, sb)
		var i := Control.new(); i.mouse_filter = MOUSE_FILTER_IGNORE; i.position = Vector2(13, 7); i.draw.connect(func(): Aktionsknopf.zeichne(i, a[0], Stil.GRAU if not a[3] else (Stil.KORALLE if a[0] in ["normal", "gezielt"] else Stil.WASSER))); b.add_child(i); v.add_child(b)
	m.position = wo + Vector2(18, 8); m._einpassen.call_deferred(wo)
	return m

func _einpassen(wo: Vector2) -> void:
	reset_size(); await get_tree().process_frame
	if not is_inside_tree(): return
	reset_size(); var g: Vector2 = get_parent().size; var p := wo + Vector2(18, 8)
	if p.x + size.x > g.x - 10: p.x = wo.x - size.x - 18
	position = p.clamp(Vector2(10, 10), (g - size - Vector2(10, 10)).max(Vector2(10, 10)))
