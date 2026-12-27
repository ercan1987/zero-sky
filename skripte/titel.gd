class_name Titel extends Control
var haupt: Node
var _z: Label
var _t := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	var p := Panorama.new(); add_child(p); p.zeige("alex", 0.0)
	var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = PackedColorArray([Color(Stil.TINTE, .94), Color(Stil.TINTE, .0)]); gr.offsets = PackedFloat32Array([.10, .66]); gt.gradient = gr; g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); g.mouse_filter = MOUSE_FILTER_IGNORE; add_child(g)
	var v := VBoxContainer.new(); v.anchor_top = .5; v.anchor_bottom = .5; v.offset_left = 100; v.grow_vertical = GROW_DIRECTION_BOTH; v.add_theme_constant_override("separation", 10); add_child(v)
	_z = Stil.text("167:59:58", 34, Stil.KORALLE, Stil.eng_fett); v.add_child(_z)
	var vp := SubViewport.new(); vp.size = Vector2i(1000, 190); vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(vp)
	var l := Stil.text("ZERO SKY", 168, Color.WHITE, Stil.schwer); l.position = Vector2(12, -18); vp.add_child(l)
	var t := TextureRect.new(); t.texture = vp.get_texture(); t.custom_minimum_size = Vector2(1000, 190); t.mouse_filter = MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new(); m.shader = load("res://shader/titel.gdshader"); t.material = m; v.add_child(t)
	v.add_child(Stil.text("Berlin, 2097. Du bist gerade vom Himmel gefallen.", 28, Stil.WASSER, Stil.schrift))
	var a := Control.new(); a.custom_minimum_size.y = 18; v.add_child(a)
	var n := Stil.knopf("Neues Spiel", func(): haupt.erstelle(), 32); n.custom_minimum_size = Vector2(340, 62); n.size_flags_horizontal = SIZE_SHRINK_BEGIN; n.add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.12), 10)); n.add_theme_stylebox_override("hover", Stil.kasten(Stil.KORALLE, 10)); v.add_child(n)
	if Spiel.welt_offen(): # erst wenn Berlin einmal entschieden wurde
		var k2 := Stil.knopf("Gleich in die Welt (Kapitel 2)", func(): haupt.erstelle(true), 24); k2.custom_minimum_size = Vector2(340, 52); k2.size_flags_horizontal = SIZE_SHRINK_BEGIN; k2.tooltip_text = "Überspringt Berlin. Du startest auf Stufe 5 mit Ausrüstung und Kira."; v.add_child(k2)
	if Spiel.gibt_stand():
		var w := Stil.knopf("Weiterspielen", func(): haupt.weiter(), 28); w.custom_minimum_size = Vector2(340, 56); w.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(w)
	var sk := Menue.stimmknopf(20); sk.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(sk)
	Pakete.hole_alex(Ton); Pakete.hole_stimmen(Ton)

func _process(dt: float) -> void:
	_t += dt; var s := 604798 - int(_t); _z.text = "%03d:%02d:%02d" % [s / 3600, s / 60 % 60, s % 60]
