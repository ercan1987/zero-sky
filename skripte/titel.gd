class_name Titel extends Control
var haupt: Node

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	var p := Panorama.new(); add_child(p); p.zeige("turm", .95)
	# Das Meer zieht sich beim Start zurueck
	var tw := create_tween(); tw.tween_interval(1.2); tw.tween_property(p, "pegel", 0.0, 13.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = PackedColorArray([Color(Stil.TINTE, .92), Color(Stil.TINTE, .0)]); gr.offsets = PackedFloat32Array([.12, .72]); gt.gradient = gr; g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); g.mouse_filter = MOUSE_FILTER_IGNORE; add_child(g)
	var v := VBoxContainer.new(); v.anchor_top = .5; v.anchor_bottom = .5; v.offset_left = 110; v.grow_vertical = GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 12); add_child(v)
	for t in ["Nach", "der Ebbe"]:
		var l := Stil.text(t, 132, Stil.SALZ, Stil.schwer); l.add_theme_constant_override("line_spacing", 0); l.custom_minimum_size.y = 118; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; v.add_child(l)
	v.add_child(Stil.text("Ein Endzeit-Rollenspiel auf dem trockenen Meeresgrund", 28, Stil.WASSER, Stil.schrift))
	var a := Control.new(); a.custom_minimum_size.y = 22; v.add_child(a)
	var n := Stil.knopf("Neues Spiel", func(): haupt.erstelle(), 32); n.custom_minimum_size = Vector2(340, 62); n.size_flags_horizontal = SIZE_SHRINK_BEGIN; n.add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.1), 8)); n.add_theme_stylebox_override("hover", Stil.kasten(Stil.KORALLE, 8)); v.add_child(n)
	if Spiel.gibt_stand():
		var w := Stil.knopf("Weiterspielen", func(): haupt.weiter(), 28); w.custom_minimum_size = Vector2(340, 56); w.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(w)
