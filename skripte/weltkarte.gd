class_name Weltkarte extends Control
## Die Welt als Punktbild: Stadt waehlen, dann mit dem Kormoran los.
var haupt: Node
var _wahl := ""
var _b: Button
var _i: Label
var _s: Control
var _t := 0.0
static var _land: PackedVector2Array

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	if _land.is_empty():
		var l: Array = JSON.parse_string(FileAccess.get_file_as_string("res://karten/welt.json"))
		for i in range(0, l.size(), 2): _land.append(Vector2(l[i], l[i + 1]))
	var g := ColorRect.new(); g.color = Stil.TINTE; g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(g)
	_s = Control.new(); _s.anchor_left = .5; _s.anchor_right = .5; _s.anchor_top = .5; _s.anchor_bottom = .5; _s.offset_left = -800; _s.offset_top = -450; _s.offset_right = 800; _s.offset_bottom = 450; add_child(_s); _s.draw.connect(_male)
	for o: String in Daten.REIHE:
		var b := Button.new(); b.flat = true; b.focus_mode = FOCUS_NONE; b.position = Daten.ORTE[o].pos - Vector2(38, 38); b.size = Vector2(76, 84); b.mouse_default_cursor_shape = CURSOR_POINTING_HAND; b.tooltip_text = Daten.ORTE[o].n; b.pressed.connect(func(): _waehle(o)); _s.add_child(b)
	if Haus.erreichbar(): var hb := Button.new(); hb.flat = true; hb.focus_mode = FOCUS_NONE; hb.position = Daten.ORTE.hausstille.pos - Vector2(44, 44); hb.size = Vector2(88, 92); hb.mouse_default_cursor_shape = CURSOR_POINTING_HAND; hb.tooltip_text = "Haus Stille"; hb.pressed.connect(func(): _waehle("hausstille")); _s.add_child(hb)
	var t := Stil.text("Die Welt", 54, Stil.SALZ, Stil.schwer); t.position = Vector2(60, 34); _s.add_child(t)
	var u := Stil.text("Sechzig Meter mehr Meer. Elf Stationen. %d von 10 entschieden." % Spiel.entschieden(), 24, Stil.WASSER, Stil.schrift); u.position = Vector2(64, 104); _s.add_child(u)
	var k := Schild.neu(22); k.position = Vector2(48, 870); k.grow_vertical = GROW_DIRECTION_BEGIN; k.custom_minimum_size = Vector2(390, 0); _s.add_child(k)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); k.add_child(v)
	_i = Stil.text("Wohin fliegen wir?", 24, Stil.SALZ, null, true); _i.custom_minimum_size = Vector2(340, 130); v.add_child(_i)
	_b = Stil.knopf("Abheben", func(): haupt.reise(_wahl), 28); _b.disabled = true; v.add_child(_b)
	if haupt.karte: v.add_child(Stil.knopf("Hier bleiben", func(): haupt.schliesse(), 22))
	else: v.add_child(Stil.knopf("Zum Titel", func(): await haupt._zu(); haupt.titel(), 22))

func _stand(o: String) -> String:
	if Spiel.f(o + "_offen"): return "Station %d: FREI" % Daten.ORTE[o].nr
	if Spiel.f(o + "_zu"): return "Station %d: HALTEN" % Daten.ORTE[o].nr
	return "Station %d: noch offen" % Daten.ORTE[o].nr if Spiel.quest(o) > 0 else "Station %d: unbekannt" % Daten.ORTE[o].nr

func _waehle(o: String) -> void:
	Ton.fx("klick", -10); _wahl = o if o != Daten.heimat(Spiel.ort) else ""
	if o == "hausstille":
		var wer := Crew.dabei().map(func(i): return Crew.NAMEN[i]); _i.text = "Haus Stille\nHier endet jede Leitung.\n%s\nFreiwillige an den Pulten: %d von 11\n%s" % ["Es kommen mit: " + ", ".join(wer) if not wer.is_empty() else "Es kommt niemand mit.", Haus.freiwillige(), "Du bist hier." if _wahl == "" else "Flug: %d Stunden" % Spiel.reisezeit(Spiel.ort, o)]
		_b.disabled = _wahl == ""; _s.queue_redraw(); return
	var d: Dictionary = Daten.ORTE[o]
	_i.text = "%s\n%s\n%s\nRuf: %s\n%s" % [d.n, d.u, _stand(o), Spiel.rufwort(o), "Du bist hier." if o == Daten.heimat(Spiel.ort) else "Flug: %d Stunden" % Spiel.reisezeit(Spiel.ort, o)]
	_b.disabled = _wahl == ""; _s.queue_redraw()

func laedt(mb: float) -> void:
	_b.disabled = true; _i.text = "Der Kormoran nimmt Anlauf …\n%s lädt: %.1f MB" % [Daten.ORTE[_wahl].n, mb]

func fehler(t: String) -> void:
	_i.text = t; _b.disabled = false

func _process(dt: float) -> void:
	_t += dt
	if int(_t * 12) != int((_t - dt) * 12): _s.queue_redraw()

func _pos(o: String) -> Vector2:
	return Daten.ORTE[o].pos if Daten.STAEDTE.has(o) or o == "hausstille" else Daten.karte_punkt(Daten.BERLIN)

func _male() -> void:
	for y in range(140, 900, 60): _s.draw_line(Vector2(0, y), Vector2(1600, y), Color(Stil.WASSER, .045), 1)
	for x in range(0, 1601, 80): _s.draw_line(Vector2(x, 140), Vector2(x, 880), Color(Stil.WASSER, .045), 1)
	var lauf := fposmod(_t * 150, 2100) - 250
	for p in _land:
		var d := absf(p.x - lauf); _s.draw_rect(Rect2(p - Vector2(1.7, 1.7), Vector2(3.4, 3.4)), Color(Stil.WASSER, .26 + .42 * maxf(0, 1 - d / 130.0)))
	var hier := _pos(Daten.heimat(Spiel.ort))
	if _wahl != "":
		var z := _pos(_wahl); var pk := PackedVector2Array(); var hoch := minf(130, hier.distance_to(z) * .22)
		for i in 41: var q := i / 40.0; pk.append(hier.lerp(z, q) - Vector2(0, sin(q * PI) * hoch))
		for i in 40:
			if (i + int(_t * 8)) % 4 < 2: _s.draw_line(pk[i], pk[i + 1], Stil.SENF, 3, true)
	if Haus.erreichbar(): # ein weisses Achteck, und von dort zu jeder Station ein Faden
		var hp: Vector2 = Daten.ORTE.hausstille.pos; var hc := Stil.SENF if _wahl == "hausstille" else Stil.SALZ
		for o: String in ["berlin"] + Daten.REIHE: _s.draw_line(hp, _pos(o), Color(Stil.SALZ, .10 + .05 * sin(_t * 1.3 + _pos(o).x)), 1.5, true)
		_s.draw_circle(hp, 17, Stil.TINTE); _s.draw_arc(hp, 17, PI / 8, TAU + PI / 8, 9, hc, 4, true); _s.draw_circle(hp, 5, hc)
		if Spiel.ort == "hausstille": _s.draw_colored_polygon(PackedVector2Array([hp + Vector2(0, -24), hp + Vector2(-9, -40), hp + Vector2(9, -40)]), Stil.SENF)
		var hn := Stil.fett.get_string_size("Haus Stille", 0, -1, 23).x; _s.draw_string_outline(Stil.fett, hp + Vector2(-hn / 2, 44), "Haus Stille", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, 8, Stil.TINTE); _s.draw_string(Stil.fett, hp + Vector2(-hn / 2, 44), "Haus Stille", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, hc)
	for o: String in ["berlin"] + Daten.REIHE:
		var p := _pos(o); var auf := Spiel.f(o + "_offen"); var zu := Spiel.f(o + "_zu")
		var c := Stil.SENF if o == _wahl else (Stil.WASSER if auf else (Stil.GRAU if zu else Stil.KORALLE))
		_s.draw_circle(p, 13, Stil.TINTE); _s.draw_arc(p, 13, 0, TAU, 28, c, 3, true)
		if auf: _s.draw_circle(p, 6, c)
		elif zu: _s.draw_line(p - Vector2(6, 0), p + Vector2(6, 0), c, 4)
		else: _s.draw_arc(p, 13 + 14 * fposmod(_t * .7 + p.x * .01, 1), 0, TAU, 28, Color(c, .6 * (1 - fposmod(_t * .7 + p.x * .01, 1))), 2, true)
		if o == Daten.heimat(Spiel.ort): _s.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -20), p + Vector2(-9, -36), p + Vector2(9, -36)]), Stil.SENF)
		var t: String = "Berlin" if o == "berlin" else Daten.ORTE[o].n; var br := Stil.fett.get_string_size(t, 0, -1, 23).x
		# Schrift dorthin, wo kein Nachbar sitzt
		var v: Vector2 = {"london": Vector2(-br - 20, -4), "paris": Vector2(-br - 20, 20), "berlin": Vector2(18, -8), "istanbul": Vector2(20, 2), "kairo": Vector2(-br - 20, 16), "dubai": Vector2(-br - 20, 12)}.get(o, Vector2(-br / 2, 38))
		_s.draw_string_outline(Stil.fett, p + v, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, 8, Stil.TINTE); _s.draw_string(Stil.fett, p + v, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, c if o == _wahl else Stil.SALZ)
