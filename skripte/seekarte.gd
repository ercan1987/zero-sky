class_name Seekarte extends Control
## Seekarte des trockenen Beckens. Klick auf einen Ort zeigt Reisezeit, zweiter Klick reist.
var haupt: Node
var _wahl := ""
var _b: Button
var _i: Label
var _s: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	var g := ColorRect.new(); g.color = Stil.TINTE; g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(g)
	_s = Control.new(); _s.anchor_left = .5; _s.anchor_right = .5; _s.anchor_top = .5; _s.anchor_bottom = .5; _s.offset_left = -800; _s.offset_top = -450; _s.offset_right = 800; _s.offset_bottom = 450; add_child(_s); _s.draw.connect(_male)
	for o: String in Daten.ORTE:
		var p: Vector2 = Daten.ORTE[o].pos
		var b := Button.new(); b.flat = true; b.focus_mode = FOCUS_NONE; b.position = p - Vector2(60, 60); b.size = Vector2(120, 120); b.mouse_default_cursor_shape = CURSOR_POINTING_HAND; b.pressed.connect(func(): _waehle(o)); _s.add_child(b)
	var t := Stil.text("Das trockene Becken", 54, Stil.SALZ, Stil.schwer); t.position = Vector2(70, 50); _s.add_child(t)
	var u := Stil.text("Tiefenlinien von vor vierzig Jahren", 24, Stil.WASSER, Stil.kursiv); u.position = Vector2(74, 122); _s.add_child(u)
	var k := Schild.neu(24); k.position = Vector2(1130, 640); k.custom_minimum_size = Vector2(410, 0); _s.add_child(k)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); k.add_child(v)
	_i = Stil.text("Wohin, Lotse?", 24, Stil.SALZ, null, true); _i.custom_minimum_size.x = 350; v.add_child(_i)
	_b = Stil.knopf("Reisen", func(): haupt.reise(_wahl), 28); _b.disabled = true; v.add_child(_b)
	v.add_child(Stil.knopf("Hier bleiben", func(): haupt.schliesse(), 22))

func _waehle(o: String) -> void:
	Ton.fx("klick", -10); _wahl = o if o != Spiel.ort else ""
	var d: Dictionary = Daten.ORTE[o]
	if o == Spiel.ort: _i.text = "%s\nDu bist hier." % d.n
	else:
		var n := Spiel.reisetage(Spiel.ort, o); _i.text = "%s\n%s\nReise: %d Tag%s" % [d.n, d.u, n, "e" if n > 1 else ""]
		if Spiel.f("wissen_flut") or Spiel.f("ida_code"): _i.text += ", danach noch %d" % maxi(0, Spiel.tage - n)
	_b.disabled = _wahl == ""; _s.queue_redraw()

func _male() -> void:
	var fn := FastNoiseLite.new(); fn.seed = 12; fn.frequency = .0021; fn.fractal_octaves = 3
	# Tiefenlinien (Marching Squares, 6 Stufen)
	var st := 20; var w := 80; var h := 45; var f := PackedFloat32Array(); f.resize((w + 1) * (h + 1))
	for j in h + 1: for i in w + 1: f[j * (w + 1) + i] = fn.get_noise_2d(i * st, j * st) - Vector2(i * st - 860, (j * st - 470) * 1.4).length() * .0006
	for l in 7:
		var q := -.62 + l * .14; var c := Stil.EMAILLE_HELL.lerp(Stil.WASSER, l / 9.0); c.a = .35 + .08 * l
		var pk := PackedVector2Array()
		for j in h: for i in w:
			var a := f[j * (w + 1) + i] - q; var b := f[j * (w + 1) + i + 1] - q; var d := f[(j + 1) * (w + 1) + i + 1] - q; var e := f[(j + 1) * (w + 1) + i] - q
			var o := Vector2(i * st, j * st); var s: Array[Vector2] = []
			if (a > 0) != (b > 0): s.append(o + Vector2(st * a / (a - b), 0))
			if (b > 0) != (d > 0): s.append(o + Vector2(st, st * b / (b - d)))
			if (e > 0) != (d > 0): s.append(o + Vector2(st * e / (e - d), st))
			if (a > 0) != (e > 0): s.append(o + Vector2(0, st * a / (a - e)))
			for m in range(0, s.size() - 1, 2): pk.append(s[m]); pk.append(s[m + 1])
		if pk.size() > 1: _s.draw_multiline(pk, c, 1.5 + (1 if l % 3 == 0 else 0))
	var rng := RandomNumberGenerator.new(); rng.seed = 5
	for i in 70:
		var p := Vector2(rng.randf_range(60, 1540), rng.randf_range(170, 860)); _s.draw_string(Stil.eng, p, str(int(38 + 60 * (fn.get_noise_2d(p.x, p.y) + .4))), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(Stil.WASSER, .4))
	# Sperrwerk
	var sw := PackedVector2Array([Vector2(960, 60), Vector2(1110, 130), Vector2(1260, 190), Vector2(1400, 215), Vector2(1590, 210)])
	_s.draw_polyline(sw, Stil.KORALLE, 6, true)
	for i in 24: 
		var p := sw[0].lerp(sw[4], i / 23.0); p.y = 60 + 155 * sin(minf(1, i / 17.0) * PI / 2); _s.draw_line(p + Vector2(0, -8), p + Vector2(4, 12), Stil.KORALLE, 3)
	_s.draw_string(Stil.kursiv, Vector2(1300, 130), "hinter dem Sperrwerk: ?" if not Spiel.f("wissen_flut") else "das Meer", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Stil.KORALLE)
	for k: String in Daten.WEGE:
		var a: Vector2 = Daten.ORTE[k.get_slice("-", 0)].pos; var b: Vector2 = Daten.ORTE[k.get_slice("-", 1)].pos
		var hell := _wahl != "" and k.contains(_wahl) and k.contains(Spiel.ort)
		_s.draw_dashed_line(a, b, Stil.SENF if hell else Color(Stil.SALZ, .35), 5 if hell else 2.5, 14)
	for o: String in Daten.ORTE:
		var p: Vector2 = Daten.ORTE[o].pos; var c := Stil.SENF if o == _wahl else (Stil.KORALLE if o == Spiel.ort else Stil.SALZ)
		_s.draw_circle(p, 34, Stil.EMAILLE); _s.draw_arc(p, 34, 0, TAU, 40, c, 4, true)
		match o:
			"kielholm": _s.draw_colored_polygon(PackedVector2Array([p + Vector2(-20, 0), p + Vector2(20, 0), p + Vector2(12, 13), p + Vector2(-14, 13)]), c); _s.draw_line(p, p + Vector2(0, -20), c, 3); _s.draw_colored_polygon(PackedVector2Array([p + Vector2(3, -19), p + Vector2(15, -5), p + Vector2(3, -5)]), c)
			"walfriedhof":
				for i in 5: _s.draw_arc(p + Vector2(-14 + i * 7, 12), 18 - absi(i - 2) * 3, -PI / 2 - .5, -.1, 10, c, 3, true)
			"riff":
				for i in 3: _s.draw_colored_polygon(PackedVector2Array([p + Vector2(-19 + i * 13, 13), p + Vector2(-12 + i * 13, -16 + absi(i - 1) * 8), p + Vector2(-6 + i * 13, 13)]), c)
			"turm": _s.draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 18), p + Vector2(-5, -10), p + Vector2(5, -10), p + Vector2(9, 18)]), c); _s.draw_circle(p + Vector2(0, -16), 5, c); _s.draw_line(p + Vector2(8, -17), p + Vector2(24, -22), c, 3); _s.draw_line(p + Vector2(-8, -17), p + Vector2(-24, -22), c, 3)
		var t: String = Daten.ORTE[o].n; var br := Stil.fett.get_string_size(t, 0, -1, 28).x
		_s.draw_string_outline(Stil.fett, p + Vector2(-br / 2, 68), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 8, Stil.TINTE); _s.draw_string(Stil.fett, p + Vector2(-br / 2, 68), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, c)
	# Windrose
	var m := Vector2(170, 740)
	for i in 8:
		var v := Vector2.from_angle(i * PI / 4 - PI / 2); var q := v.orthogonal(); var r := 74.0 if i % 2 == 0 else 46.0
		_s.draw_colored_polygon(PackedVector2Array([m, m + v * 16 + q * 10, m + v * r]), Color(Stil.SALZ, .9)); _s.draw_colored_polygon(PackedVector2Array([m, m + v * 16 - q * 10, m + v * r]), Color(Stil.EMAILLE_HELL, 1))
	_s.draw_string(Stil.fett, m + Vector2(-9, -84), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Stil.SALZ)
