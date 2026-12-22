class_name Hud extends Control
## Anzeige im Spiel: Lebenszelle, Waffe und Angriffsart, Aktionsbalken, Windrose, Meldungen.
var haupt: Node
var karte: Karte
var _log: VBoxContainer
var _leiste: Schild
var _waffe: TextureRect
var _wn: Label
var _wd: Label
var _arten := {}
var _ende: Button
var _tage: Label
var _schl: Button
var _tag: Label
var _namen: Control
var _ort: Control

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; theme = Stil.thema
	_namen = Control.new(); _namen.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _namen.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_namen); _namen.draw.connect(_male_namen)
	_log = VBoxContainer.new(); _log.position = Vector2(26, 22); _log.custom_minimum_size.x = 560; _log.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_log)
	_leiste = Schild.neu(18); _leiste.anchor_left = .5; _leiste.anchor_right = .5; _leiste.anchor_top = 1; _leiste.anchor_bottom = 1
	_leiste.offset_left = -505; _leiste.offset_right = 505; _leiste.offset_top = -138; _leiste.offset_bottom = -16; add_child(_leiste)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); _leiste.add_child(h)
	var pegel := Control.new(); pegel.custom_minimum_size = Vector2(190, 84); pegel.draw.connect(_male_pegel.bind(pegel)); h.add_child(pegel); Spiel.geaendert.connect(pegel.queue_redraw); pegel.name = "Pegel"
	_waffe = Stil.bild("", 84); h.add_child(_waffe)
	var v := VBoxContainer.new(); v.custom_minimum_size.x = 196; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 0); h.add_child(v)
	_wn = Stil.text("", 25, Stil.SALZ, Stil.fett); _wd = Stil.text("", 20, Stil.WASSER); v.add_child(_wn); v.add_child(_wd)
	var g := VBoxContainer.new(); g.alignment = BoxContainer.ALIGNMENT_CENTER; g.add_theme_constant_override("separation", 6); h.add_child(g)
	var az := HBoxContainer.new(); az.add_theme_constant_override("separation", 6); g.add_child(az)
	for a: String in Kampf.ARTEN:
		var b := Stil.knopf(Kampf.ARTEN[a][0], func(): waehle_art(a), 20); _arten[a] = b; az.add_child(b)
	_arten.normal.tooltip_text = "Kosten der Waffe (Taste 1)"; _arten.gezielt.tooltip_text = "+25 % Treffer, mehr kritische Treffer, +2 AP (Taste 2)"; _arten.laehmen.tooltip_text = "−10 % Treffer, +1 AP. Das Ziel verliert 3 AP (Taste 3)"; _arten.hacken.tooltip_text = "4 AP, braucht keine Waffe. Überlastet Drohnen und Implantate (Taste 4)"
	var bz := HBoxContainer.new(); bz.add_theme_constant_override("separation", 6); g.add_child(bz)
	bz.add_child(Stil.knopf("Tasche", func(): haupt._umschalten("Tasche", func(): return Tasche.neu(haupt)), 20))
	bz.add_child(Stil.knopf("Werte", func(): haupt._umschalten("Bogen", func(): return Bogen.neu(haupt)), 20))
	bz.add_child(Stil.knopf("Aufträge", func(): haupt._umschalten("Journal", func(): return Journal.neu(haupt)), 20))
	_schl = Stil.knopf("Schleichen", schleichen, 20)
	_ende = Stil.knopf("Zug\nbeenden", func(): karte.kampf.beende_zug(), 22); _ende.add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.12))); _ende.add_theme_stylebox_override("hover", Stil.kasten(Stil.KORALLE)); _ende.custom_minimum_size = Vector2(104, 0)
	h.add_child(_schl); h.add_child(_ende)
	_schl.custom_minimum_size = Vector2(104, 0)
	var ap := Control.new(); ap.name = "AP"; ap.anchor_left = .5; ap.anchor_right = .5; ap.anchor_top = 1; ap.anchor_bottom = 1; ap.offset_left = -520; ap.offset_right = 520; ap.offset_top = -202; ap.offset_bottom = -158; ap.mouse_filter = MOUSE_FILTER_IGNORE; ap.draw.connect(_male_ap.bind(ap)); add_child(ap)
	var r := Schild.neu(16); r.anchor_left = 1; r.anchor_right = 1; r.offset_left = -236; r.offset_right = -20; r.offset_top = 18; r.name = "Ecke"; add_child(r)
	var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 2); r.add_child(rv)
	_tage = Stil.text("", 27, Stil.KORALLE, Stil.eng_fett); _tage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rv.add_child(_tage)
	var wr := Control.new(); wr.name = "Wind"; wr.custom_minimum_size = Vector2(180, 142); wr.draw.connect(_male_wind.bind(wr)); rv.add_child(wr)
	rv.add_child(Stil.knopf("Menü", func(): haupt.oeffne(Menue.neu(haupt)), 20))
	_tag = Stil.text("", 23, Stil.SALZ, Stil.eng_fett); _tag.add_theme_stylebox_override("normal", Stil.kasten(Color(Stil.TINTE, .9), 5, 10, 3)); _tag.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_tag); _tag.visible = false
	Spiel.meldung.connect(melde); Spiel.geaendert.connect(frisch)

func binde(k: Karte) -> void:
	karte = k
	for s in [k.kampf.gestartet, k.kampf.zug_gewechselt]: s.connect(frisch)
	k.kampf.beendet.connect(func(_s): frisch())
	k.kampf.gestartet.connect(func(): ortsschild("Kampf", "Achte auf den Wind"))
	Fenster.leere(_log); frisch()

func frisch() -> void:
	if karte == null or not is_instance_valid(karte): return
	var w: Dictionary = Daten.GEGENSTAENDE[Spiel.waffe]
	_waffe.texture = load("res://icons/%s.png" % Spiel.waffe) if Spiel.waffe != "faust" else null
	_wn.text = w.n
	var k := karte.kampf
	if k.aktiv and k.art == "hacken": _wn.text = "Cortexlink"; _wd.text = "Hacken %d · %d AP\nReichweite %d" % [Spiel.fert("hacken"), Kampf.HACK_AP, Kampf.HACK_RW]
	else: _wd.text = "%d–%d Schaden · %d AP" % [w.s[0], w.s[1], k.angriff_ap() if k.aktiv else int(w.ap)]
	if w.has("mun") and not (k.aktiv and k.art == "hacken"): _wd.text += "\n%s: %d" % [Daten.GEGENSTAENDE[w.mun].n, int(Spiel.inv.get(w.mun, 0))]
	for a in _arten:
		_arten[a].disabled = not k.aktiv
		_arten[a].add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.1) if k.aktiv and k.art == a else Stil.EMAILLE_HELL, 6, 14, 7))
	_ende.visible = k.aktiv; _ende.disabled = k.am_zug != karte.strippe
	_schl.visible = not k.aktiv; _schl.text = "Schleichen\n%s" % ("an" if Spiel.schleicht else "aus")
	_tage.text = "Zähler  %03d h" % maxi(0, Spiel.stunden)
	get_node("Ecke").find_child("Wind", true, false).visible = k.aktiv
	get_node("Ecke").reset_size.call_deferred()

func waehle_art(a: String) -> void:
	if karte.kampf.aktiv: karte.kampf.art = a; Ton.fx("klick", -10); frisch()

func schleichen() -> void:
	if karte.kampf.aktiv: return
	Spiel.schleicht = not Spiel.schleicht; frisch()

func melde(t: String, c := Stil.SALZ) -> void:
	var l := Stil.text(t, 22, c, null, true); l.custom_minimum_size.x = 560
	l.add_theme_stylebox_override("normal", Stil.kasten(Color(Stil.TINTE, .78), 5, 12, 4)); l.mouse_filter = MOUSE_FILTER_IGNORE
	_log.add_child(l)
	while _log.get_child_count() > 7:
		var a := _log.get_child(0); _log.remove_child(a); a.queue_free()
	var tw := l.create_tween(); tw.tween_interval(7.0); tw.tween_property(l, "modulate:a", 0.0, 1.0); tw.tween_callback(l.queue_free)

func ortsschild(a: String, b: String) -> void:
	if is_instance_valid(_ort): _ort.queue_free()
	var s := Schild.neu(26); s.anchor_left = .5; s.anchor_right = .5; s.anchor_top = .16; s.anchor_bottom = .16; s.grow_horizontal = GROW_DIRECTION_BOTH; s.mouse_filter = MOUSE_FILTER_IGNORE; _ort = s; add_child(s)
	var v := VBoxContainer.new(); s.add_child(v)
	for t in [Stil.text(a, 50, Stil.SALZ, Stil.schwer), Stil.text(b, 24, Stil.WASSER)]: t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	s.modulate.a = 0; var tw := s.create_tween(); tw.tween_property(s, "modulate:a", 1.0, .4); tw.tween_interval(1.5); tw.tween_property(s, "modulate:a", 0.0, .6); tw.tween_callback(s.queue_free)

func _process(_dt: float) -> void:
	if not visible or not is_instance_valid(karte): return
	get_node("AP").queue_redraw()
	var w := get_node("Ecke").find_child("Wind", true, false)
	if w.visible: w.queue_redraw()
	_namen.queue_redraw()
	var s = karte.schwebt
	if s == null or haupt.offen() or (s is Figur and not is_instance_valid(s)): _tag.visible = false; return
	var t := ""
	if s is String: t = karte.ding_name(s)
	else:
		t = s.anzeigename()
		if s.tot: t += " (durchsuchen)"
		elif karte.kampf.aktiv and s.feindlich and karte.kampf.am_zug == karte.strippe:
			var g := karte.kampf.warum_nicht(s)
			t += "\n%d / %d Leben\n" % [s.hp, s.hp_max] + ("%d %% Treffer · %d AP" % [karte.kampf.chance(karte.strippe, s), karte.kampf.angriff_ap()] if g == "" else g)
			var wi := karte.kampf.windwert(karte.strippe.zelle, s.zelle)
			if g == "" and karte.kampf.art != "hacken" and int(Daten.GEGENSTAENDE[Spiel.waffe].rw) > 2:
				if wi != 0: t += "\nWind %+d %%" % wi
				if karte.kampf.deckung(karte.strippe.zelle, s.zelle): t += "\nDeckung −18 %"
	_tag.text = t; _tag.visible = true; _tag.reset_size(); _tag.position = (get_local_mouse_position() + Vector2(22, 14)).min(size - _tag.size - Vector2(8, 8))

func _male_namen() -> void:
	if not is_instance_valid(karte): return
	var tr := karte.get_viewport().get_canvas_transform()
	if karte.kampf.aktiv:
		for f in karte.figuren:
			if f.tot or not (f in karte.kampf.reihe) or not f.visible: continue
			var p := tr * (f.position + Vector2(0, -200 if f.id == "drohne" else -140)); var c := Stil.KORALLE if f.feindlich else Stil.WASSER
			_namen.draw_rect(Rect2(p - Vector2(33, 0), Vector2(66, 9)), Color(Stil.TINTE, .9)); _namen.draw_rect(Rect2(p - Vector2(31, -2), Vector2(62.0 * clampf(float(f.hp) / f.hp_max, 0, 1), 5)), c)
	elif karte.zeige_alles:
		for m in karte.alle_dinge(): _schildchen(tr * (karte.mitte(karte.marken[m]) + Vector2(0, -40)), karte.ding_name(m), Stil.SENF)
		for f in karte.figuren:
			if f != karte.strippe and (not f.tot or not f.beute.is_empty()): _schildchen(tr * (f.position + Vector2(0, -135)), f.anzeigename(), Stil.KORALLE if f.feindlich else Stil.SALZ)

func _schildchen(p: Vector2, t: String, c: Color) -> void:
	var b := Stil.eng_fett.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	_namen.draw_style_box(Stil.kasten(Color(Stil.TINTE, .86), 4), Rect2(p - Vector2(b / 2 + 8, 20), Vector2(b + 16, 27))); _namen.draw_string(Stil.eng_fett, p - Vector2(b / 2, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, c)

func _male_pegel(c: Control) -> void:
	# Lebenspunkte als Akkuzelle aus Segmenten
	var mx := Spiel.max_hp(); var q := clampf(float(Spiel.hp) / mx, 0, 1); var fa := Stil.WASSER if q > .3 else Stil.KORALLE
	c.draw_rect(Rect2(20, 0, 20, 6), Color(Stil.SALZ, .8)); c.draw_rect(Rect2(4, 7, 52, 76), Color(Stil.SALZ, .8), false, 2)
	for i in 8:
		var an := q * 8 > i; c.draw_rect(Rect2(9, 74 - i * 8.7, 42, 6.2), Color(fa, minf(1, q * 8 - i) * .9 + .1) if an else Color(1, 1, 1, .06))
	c.draw_string(Stil.eng_fett, Vector2(74, 36), str(Spiel.hp), HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Stil.SALZ)
	c.draw_string(Stil.eng, Vector2(76, 58), "von %d Leben" % mx, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Stil.GRAU)
	c.draw_string(Stil.eng, Vector2(76, 80), "%d Watt" % Spiel.geld, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Stil.SENF)

func _male_ap(c: Control) -> void:
	if not karte.kampf.aktiv: return
	var f := karte.kampf.am_zug
	if f == null: return
	if f != karte.strippe:
		var t := "%s ist am Zug" % f.anzeigename(); var b := Stil.fett.get_string_size(t, 0, -1, 26).x
		c.draw_style_box(Stil.kasten(Color(Stil.TINTE, .85)), Rect2(520 - b / 2 - 14, 2, b + 28, 38)); c.draw_string(Stil.fett, Vector2(520 - b / 2, 30), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Stil.SALZ); return
	var n := Spiel.max_ap(); var x0 := 520 - n * 19.0
	var kost := karte.kampf.reichweite.get(karte.zelle_bei(karte.get_global_mouse_position()), 0) as int
	if karte.schwebt is Figur and is_instance_valid(karte.schwebt) and karte.schwebt.feindlich: kost = karte.kampf.angriff_ap()
	for i in n:
		var x := x0 + i * 38; var an := i < f.ap; var weg := an and i >= f.ap - kost
		var po := PackedVector2Array([Vector2(x + 9, 10), Vector2(x + 34, 10), Vector2(x + 25, 34), Vector2(x, 34)]); var fa := (Stil.KORALLE if weg else Stil.WASSER) if an else Color(Stil.TINTE, .8)
		c.draw_colored_polygon(po, fa); po.append(po[0]); c.draw_polyline(po, Color(fa, .35) if an else Color(Stil.GRAU, .5), 4 if an else 1.5, true)

func _male_wind(c: Control) -> void:
	var m := Vector2(90, 62); var k := karte.kampf
	c.draw_circle(m, 54, Stil.TINTE); c.draw_arc(m, 54, 0, TAU, 48, Stil.SALZ, 2, true)
	for i in 8: c.draw_line(m + Vector2.from_angle(i * PI / 4) * 46, m + Vector2.from_angle(i * PI / 4) * 52, Color(Stil.SALZ, .7), 2)
	var v := Vector2.from_angle(k.wind_r * PI / 4 + sin(Time.get_ticks_msec() * .003) * .05); var q := v.orthogonal()
	if k.wind_s > 0:
		var fa: Color = [Stil.GRAU, Stil.WASSER, Stil.SENF, Stil.KORALLE][k.wind_s]
		c.draw_colored_polygon(PackedVector2Array([m + v * 42, m + v * 8 + q * 13, m - v * 34 + q * 5, m - v * 34 - q * 5, m + v * 8 - q * 13]), fa)
	else: c.draw_circle(m, 8, Stil.GRAU)
	var t: String = ["Windstill", "Brise", "Wind", "Sturm"][k.wind_s] + ("" if k.wind_s == 0 else " nach " + Kampf.WIND[k.wind_r]); var b := Stil.eng.get_string_size(t, 0, -1, 20).x
	c.draw_string(Stil.eng, Vector2(90 - b / 2, 137), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Stil.SALZ)
