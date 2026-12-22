class_name Fenster extends Control
## Grundlage fuer mittige Fenster: abgedunkelter Hintergrund, Schild mit Titel und Schliessen-Knopf.
var haupt: Node
var inhalt := VBoxContainer.new()

func baue(titel: String, gr: Vector2, schliessbar := true) -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var d := ColorRect.new(); d.color = Color(Stil.TINTE, .55); d.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(d)
	var c := CenterContainer.new(); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(c)
	var s := Schild.neu(30); s.custom_minimum_size = gr; c.add_child(s)
	inhalt.add_theme_constant_override("separation", 14); s.add_child(inhalt)
	var h := HBoxContainer.new(); inhalt.add_child(h)
	var t := Stil.text(titel, 38, Stil.SALZ, Stil.schwer); t.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(t)
	if schliessbar:
		var k := Stil.knopf("Schließen", func(): haupt.schliesse()); k.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(k)

func rolle(gr: Vector2) -> VBoxContainer:
	var r := ScrollContainer.new(); r.custom_minimum_size = gr; r.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 8); r.add_child(v)
	r.set_meta("v", v); return v

static func leere(n: Node) -> void:
	for k in n.get_children(): n.remove_child(k); k.queue_free()

func zeile(ding: String, n: int, rechts: String, f: Callable) -> Button:
	var b := Stil.knopf("", f); b.custom_minimum_size = Vector2(0, 58)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(PRESET_FULL_RECT); h.offset_left = 8; h.offset_right = -14; h.mouse_filter = MOUSE_FILTER_IGNORE; h.add_theme_constant_override("separation", 12); b.add_child(h)
	h.add_child(Stil.bild("res://icons/%s.png" % ding, 50))
	var t := Stil.text(Daten.GEGENSTAENDE[ding].n + (" ×%d" % n if n > 1 else ""), 23); t.size_flags_horizontal = SIZE_EXPAND_FILL; t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; t.size_flags_vertical = SIZE_FILL; h.add_child(t)
	if rechts != "":
		var r := Stil.text(rechts, 23, Stil.SENF, Stil.eng_fett); r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; r.size_flags_vertical = SIZE_FILL; h.add_child(r)
	return b
