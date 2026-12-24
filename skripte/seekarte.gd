class_name Seekarte extends Control
## Stadtplan des versunkenen Berlin. Ort waehlen, dann ablegen.
var haupt: Node
var _wahl := ""
var _b: Button
var _i: Label
var _s: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	var g := ColorRect.new(); g.color = Stil.TINTE; g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(g)
	_s = Control.new(); _s.anchor_left = .5; _s.anchor_right = .5; _s.anchor_top = .5; _s.anchor_bottom = .5; _s.offset_left = -800; _s.offset_top = -450; _s.offset_right = 800; _s.offset_bottom = 450; add_child(_s); _s.draw.connect(_male)
	for o: String in _orte():
		var p: Vector2 = Daten.ORTE[o].pos
		var b := Button.new(); b.flat = true; b.focus_mode = FOCUS_NONE; b.position = p - Vector2(60, 60); b.size = Vector2(120, 120); b.mouse_default_cursor_shape = CURSOR_POINTING_HAND; b.pressed.connect(func(): _waehle(o)); _s.add_child(b)
	var t := Stil.text("Berlin", 54, Stil.SALZ, Stil.schwer); t.position = Vector2(70, 50); _s.add_child(t)
	var u := Stil.text("Das Wasser fällt. Vielerorts steht es noch.", 24, Stil.WASSER, Stil.schrift); u.position = Vector2(74, 122); _s.add_child(u)
	var k := Schild.neu(24); k.position = Vector2(1150, 40); k.custom_minimum_size = Vector2(410, 0); _s.add_child(k)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); k.add_child(v)
	_i = Stil.text("Wohin, Strippe?", 24, Stil.SALZ, null, true); _i.custom_minimum_size.x = 350; v.add_child(_i)
	_b = Stil.knopf("Ablegen", func(): haupt.reise(_wahl), 28); _b.disabled = true; v.add_child(_b)
	v.add_child(Stil.knopf("Hier bleiben", func(): haupt.schliesse(), 22))

func _waehle(o: String) -> void:
	Ton.fx("klick", -10); _wahl = o if o != Spiel.ort else ""
	var d: Dictionary = Daten.ORTE[o]
	if o == Spiel.ort: _i.text = "%s\nDu bist hier." % d.n
	else:
		var n := Spiel.reisezeit(Spiel.ort, o); _i.text = "%s\n%s\nFahrt: %d Stunden, Zähler danach %d" % [d.n, d.u, n, maxi(0, Spiel.stunden - n)]
	_b.disabled = _wahl == ""; _s.queue_redraw()

func _male() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	# versunkenes Strassennetz: Bloecke, manche noch beleuchtet
	for j in 30: for i in 52:
		var p := Vector2(20 + i * 31 + sin(j * .5) * 9, 150 + j * 25 + sin(i * .35) * 8); var g := Vector2(rng.randf_range(12, 25), rng.randf_range(9, 19))
		var mi := 1.0 - clampf((p - Vector2(860, 430)).length() / 820.0, 0, 1)
		if rng.randf() > .35 + mi * .75: continue
		var w := rng.randf(); _s.draw_rect(Rect2(p, g), Color(Stil.WASSER, .05 + .10 * mi)); _s.draw_rect(Rect2(p, g), Color(Stil.WASSER, .10 + .16 * mi), false, 1)
		if w > .93: _s.draw_rect(Rect2(p + g * .3, g * .4), Color([Stil.KORALLE, Stil.SENF, Stil.WASSER][rng.randi() % 3], .75))
	# alter Lauf der Spree
	var sp := Curve2D.new()
	for q in [[-20, 640, 90, -20], [180, 420, 70, -70], [360, 330, 80, 20], [540, 285, 70, -20], [690, 300, 60, 30], [880, 400, 70, 40], [1060, 505, 80, 30], [1255, 628, 80, 60], [1480, 780, 80, 40], [1640, 850, 40, 10]]: sp.add_point(Vector2(q[0], q[1]), -Vector2(q[2], q[3]), Vector2(q[2], q[3]))
	var pk := sp.tessellate(4)
	_s.draw_polyline(pk, Color(Stil.WASSER, .10), 34, true); _s.draw_polyline(pk, Color(Stil.WASSER, .20), 15, true); _s.draw_polyline(pk, Color(Stil.WASSER, .55), 1.5, true)
	for q in [["Mitte", 800, 330], ["Kreuzberg", 1010, 640], ["Charlottenburg", 330, 480], ["Grunewald", 130, 690], ["Tiergarten", 520, 520], ["Prenzlauer Berg", 1090, 265], ["Friedrichshain", 1240, 440], ["Neukölln", 1130, 780]]: _s.draw_string(Stil.kursiv, Vector2(q[1], q[2]), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(Stil.SALZ, .34))
	for q in [["Hamburg", 60, 200, -1], ["Dresden", 1340, 870, 1], ["Prag", 1470, 870, 1]]: _s.draw_string(Stil.eng, Vector2(q[1], q[2]), "%s: Kabel gekappt" % q[0] if q[3] < 0 else q[0] + (": Kabel gekappt" if q[0] == "Prag" else ","), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(Stil.KORALLE, .7))
	for k: String in Daten.WEGE:
		var a: Vector2 = Daten.ORTE[k.get_slice("-", 0)].pos; var b: Vector2 = Daten.ORTE[k.get_slice("-", 1)].pos
		var hell := _wahl != "" and k.contains(_wahl) and k.contains(Spiel.ort)
		_s.draw_dashed_line(a, b, Stil.SENF if hell else Color(Stil.SALZ, .35), 5 if hell else 2.5, 14)
	for o: String in _orte():
		var p: Vector2 = Daten.ORTE[o].pos; var c := Stil.SENF if o == _wahl else (Stil.KORALLE if o == Spiel.ort else Stil.SALZ)
		_s.draw_circle(p, 34, Stil.EMAILLE); _s.draw_arc(p, 34, 0, TAU, 40, c, 4, true)
		match o:
			"alex": _s.draw_arc(p + Vector2(0, 3), 14, 0, TAU, 28, c, 3, true); _s.draw_line(p + Vector2(-14, 3), p + Vector2(14, 3), c, 2); _s.draw_line(p + Vector2(8, -9), p + Vector2(20, -21), c, 3)
			"quadriga":
				for i in 5: _s.draw_line(p + Vector2(-16 + i * 8, -4), p + Vector2(-16 + i * 8, 15), c, 3)
				_s.draw_rect(Rect2(p + Vector2(-19, -10), Vector2(38, 6)), c); _s.draw_line(p + Vector2(0, -10), p + Vector2(0, -20), c, 3)
			"kuppel": _s.draw_arc(p + Vector2(0, 9), 18, PI, TAU, 24, c, 3, true); _s.draw_line(p + Vector2(-20, 9), p + Vector2(20, 9), c, 3); _s.draw_line(p + Vector2(0, 9), p + Vector2(0, -9), c, 2); _s.draw_arc(p + Vector2(0, 9), 9, PI, TAU, 16, c, 2, true)
			"oberbaum":
				for i in 2: _s.draw_colored_polygon(PackedVector2Array([p + Vector2(-15 + i * 20, 14), p + Vector2(-15 + i * 20, -6), p + Vector2(-10 + i * 20, -21), p + Vector2(-5 + i * 20, -6), p + Vector2(-5 + i * 20, 14)]), c)
				_s.draw_line(p + Vector2(-23, 5), p + Vector2(23, 5), c, 3)
			"teufelsberg": _s.draw_circle(p + Vector2(0, -9), 9, c); _s.draw_rect(Rect2(p + Vector2(-5, -2), Vector2(10, 18)), c); _s.draw_circle(p + Vector2(-16, 7), 6, c); _s.draw_circle(p + Vector2(16, 7), 6, c)
		var t: String = Daten.ORTE[o].n; var br := Stil.fett.get_string_size(t, 0, -1, 28).x
		_s.draw_string_outline(Stil.fett, p + Vector2(-br / 2, 68), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 8, Stil.TINTE); _s.draw_string(Stil.fett, p + Vector2(-br / 2, 68), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, c)

## Nur die Berliner Schauplaetze, nicht die Staedte der Welt
func _orte() -> Array: return Daten.ORTE.keys().filter(func(o): return o != "see" and not Daten.in_welt(o))
