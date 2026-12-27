class_name Tasche extends Fenster
## Drei Blaetter: was du traegst, die Werkbank und Toves Liste.
const BLAETTER := {"inhalt": "Inhalt", "werkbank": "Werkbank", "tove": "Für Tove"}
var _wahl := ""
var _blatt := "inhalt"
var _reiter := HBoxContainer.new()
var _flaeche := VBoxContainer.new()
static var _zuletzt := "inhalt"

static func neu(h: Node, blatt := "") -> Tasche:
	var f := Tasche.new(); f.haupt = h; f._blatt = blatt if blatt != "" else _zuletzt
	f.baue("Tasche", Vector2(1180, 690)); f.inhalt.get_child(0).get_child(0).size_flags_horizontal = SIZE_FILL
	f._reiter.add_theme_constant_override("separation", 8); f._reiter.size_flags_horizontal = SIZE_EXPAND_FILL; f._reiter.size_flags_vertical = SIZE_SHRINK_CENTER; var k: HBoxContainer = f.inhalt.get_child(0); k.add_theme_constant_override("separation", 26); k.add_child(f._reiter); k.move_child(f._reiter, 1)
	f.inhalt.add_child(f._flaeche); f._wahl = Spiel.waffe if Spiel.inv.has(Spiel.waffe) else ""
	f._zeige(); return f

func _zeige() -> void:
	leere(_reiter); leere(_flaeche); _zuletzt = _blatt
	for b: String in BLAETTER:
		var t: String = BLAETTER[b] + ("  %d/%d" % [Ausbau.tove_zahl(), Ausbau.TOVE.size()] if b == "tove" else ("  •" if b == "werkbank" and _geht_was() else ""))
		var k := Stil.knopf(t, func(): _blatt = b; _zeige(), 23)
		if b == _blatt: for s in ["normal", "hover"]: k.add_theme_stylebox_override(s, Stil.kasten(Stil.KORALLE.darkened(.2)))
		_reiter.add_child(k)
	match _blatt:
		"werkbank": _werkbank()
		"tove": _tove()
		_: _inhalt()

func _geht_was() -> bool:
	return Ausbau.TEILE.keys().any(func(t): return Ausbau.bezahlbar(t)) or (Spiel.waffe != "faust" and Ausbau.bezahlbar("w_" + Spiel.waffe))

func _inhalt() -> void:
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 28); _flaeche.add_child(hb)
	var ro := rolle(Vector2(690, 560)); hb.add_child(ro.get_parent()); var g := GridContainer.new(); g.columns = 6; g.add_theme_constant_override("h_separation", 9); g.add_theme_constant_override("v_separation", 9); ro.add_child(g)
	var liste: Array = Spiel.inv.keys(); liste.sort_custom(func(a, b): return _rang(a) < _rang(b))
	for d: String in liste:
		var b := Stil.knopf("", func(): _wahl = d; _zeige()); b.custom_minimum_size = Vector2(104, 104); b.tooltip_text = Daten.GEGENSTAENDE[d].n
		if d == _wahl: b.add_theme_stylebox_override("normal", Stil.kasten(Stil.EMAILLE_HELL.lightened(.12)))
		var t := Stil.bild(Daten.icon(d), 80); t.set_anchors_and_offsets_preset(PRESET_FULL_RECT); b.add_child(t)
		if int(Spiel.inv[d]) > 1: var n := Stil.text(str(int(Spiel.inv[d])), 21, Stil.SALZ, Stil.eng_fett); n.position = Vector2(9, 74); b.add_child(n)
		if d in [Spiel.waffe, Spiel.ruestung]: var p := ColorRect.new(); p.color = Stil.KORALLE; p.size = Vector2(13, 13); p.position = Vector2(84, 8); p.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(p)
		g.add_child(b)
	var v := VBoxContainer.new(); v.custom_minimum_size = Vector2(390, 0); v.add_theme_constant_override("separation", 10); hb.add_child(v)
	v.add_child(Stil.text("%d Watt" % Spiel.geld, 24, Stil.SENF, Stil.eng_fett))
	if _wahl == "" or not Spiel.inv.has(_wahl): v.add_child(Stil.text("Wähle einen Gegenstand.", 22, Stil.GRAU)); return
	var d: Dictionary = Daten.GEGENSTAENDE[_wahl]
	v.add_child(Stil.bild(Daten.icon(_wahl), 140)); v.add_child(Stil.text(d.n, 30, Stil.SALZ, Stil.fett, true))
	if d.art == "waffe":
		var s := Ausbau.stufe("w_" + _wahl); var mal := 1.0 + .12 * s
		v.add_child(Stil.text("Schaden %d bis %d · %d AP · Reichweite %d%s%s" % [int(d.s[0] * mal) + s, int(d.s[1] * mal) + s, d.ap, d.rw, " · " + Daten.GEGENSTAENDE[d.mun].n if d.has("mun") else "", " · Ausbau %d" % s if s > 0 else ""], 21, Stil.WASSER, null, true))
	v.add_child(Stil.text(d.get("txt", ""), 21, Stil.SALZ, Stil.schrift, true))
	var k: Kampf = haupt.karte.kampf
	match d.art:
		"waffe", "ruestung":
			var an: bool = _wahl in [Spiel.waffe, Spiel.ruestung]
			var b := Stil.knopf("Ablegen" if an else "Ausrüsten", func(): Spiel.ausruesten(_wahl); haupt.karte.kleide_an(); k.waffenwechsel(); _zeige(), 25)
			b.disabled = k.aktiv and (k.am_zug != haupt.karte.strippe or d.art == "ruestung"); v.add_child(b)
			if k.aktiv: v.add_child(Stil.text("Wechsel kostet 1 AP. Rüstung nur außerhalb des Kampfes.", 19, Stil.GRAU, null, true))
		"heilung":
			var b := Stil.knopf("Benutzen" + (" (2 AP)" if k.aktiv else ""), func():
				if k.aktiv: k.heile_im_kampf(_wahl)
				else: Spiel.heile(_wahl)
				_zeige(), 25)
			b.disabled = Spiel.hp >= Spiel.max_hp(); v.add_child(b)
		"material": v.add_child(Stil.knopf("Zur Werkbank", func(): _blatt = "werkbank"; _zeige(), 22))
	if Ausbau.ZERLEGT.has(_wahl) and not k.aktiv:
		var aus: Dictionary = Ausbau.ZERLEGT[_wahl]; var b := Stil.knopf("Zerlegen: " + ", ".join(aus.keys().map(func(m): return "%d %s" % [aus[m], Daten.GEGENSTAENDE[m].n])), func(): Ausbau.zerlege(_wahl); haupt.karte.kleide_an(); _zeige(), 20)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(b)

static func _rang(d: String) -> int: return ["waffe", "munition", "ruestung", "heilung", "material", "quest", "kram"].find(Daten.GEGENSTAENDE[d].art) * 100 + (Ausbau.MATERIAL.find(d) if d in Ausbau.MATERIAL else 0)

# --- Werkbank ----------------------------------------------------------------------------
func _werkbank() -> void:
	var m := HBoxContainer.new(); m.add_theme_constant_override("separation", 12); _flaeche.add_child(m)
	for d: String in Ausbau.MATERIAL:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.TINTE, .75), 5, 8, 2)); p.tooltip_text = Daten.GEGENSTAENDE[d].txt; m.add_child(p); var h := HBoxContainer.new(); h.mouse_filter = MOUSE_FILTER_IGNORE; p.add_child(h); h.add_child(Stil.bild(Daten.icon(d), 46))
		var t := Stil.text("%s\n%d" % [Daten.GEGENSTAENDE[d].n, int(Spiel.inv.get(d, 0))], 19, Stil.SALZ if Spiel.hat(d) else Stil.GRAU, Stil.eng_fett); t.custom_minimum_size.x = 98; h.add_child(t)
	var ro := rolle(Vector2(1120, 480)); _flaeche.add_child(ro.get_parent())
	for gr in [["anzug", "Dein Anzug"], ["waffe", "Deine Waffen"], ["boot", "Dein Boot"]]:
		if gr[0] == "boot" and Spiel.kapitel != 1: continue
		ro.add_child(Stil.text(gr[1], 25, Stil.WASSER, Stil.fett)); var l: Array = Ausbau.TEILE.keys().filter(func(t): return Ausbau.TEILE[t][1] == gr[0])
		if gr[0] == "waffe": l = Spiel.inv.keys().filter(func(d): return Daten.GEGENSTAENDE[d].art == "waffe").map(func(d): return "w_" + d)
		for t: String in l: ro.add_child(_teil(t))
	if haupt.karte.kampf.aktiv: _flaeche.add_child(Stil.text("Im Kampf hast du dafür keine Hand frei.", 20, Stil.KORALLE))

func _teil(t: String) -> Control:
	var s := Ausbau.stufe(t); var w := t.begins_with("w_"); var preis := Ausbau.preis(t); var name_: String = Daten.GEGENSTAENDE[t.substr(2)].n if w else Ausbau.TEILE[t][0]
	var wirkung: String = "+12 % Schaden, +4 % Treffer" if w else ("" if preis.is_empty() else Ausbau.TEILE[t][2][s][0]); if preis.is_empty(): wirkung = "Fertig ausgebaut" + ("" if w else ": " + Ausbau.TEILE[t][2][-1][0])
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .55), 6, 14, 7)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); p.add_child(h)
	var st := Control.new(); st.custom_minimum_size = Vector2(66, 40); st.draw.connect(func(): for i in 3: st.draw_rect(Rect2(i * 22, 11, 17, 20), Stil.WASSER if i < s else Color(1, 1, 1, .10))); h.add_child(st)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.add_child(Stil.text(name_, 23, Stil.SALZ, Stil.fett)); v.add_child(Stil.text(wirkung, 19, Color("b9c7d3"), null, true))
	for d: String in preis:
		var e := HBoxContainer.new(); e.add_theme_constant_override("separation", 2); e.tooltip_text = Daten.GEGENSTAENDE[d].n; e.mouse_filter = MOUSE_FILTER_STOP; e.add_child(Stil.bild(Daten.icon(d), 38)); var da := int(Spiel.inv.get(d, 0))
		var z := Stil.text("%d/%d" % [da, preis[d]], 21, Stil.WASSER if da >= preis[d] else Stil.KORALLE.lightened(.25), Stil.eng_fett); z.size_flags_vertical = SIZE_SHRINK_CENTER; e.add_child(z); h.add_child(e)
	if not preis.is_empty():
		var b := Stil.knopf("Bauen", func(): Ausbau.baue(t); _zeige(), 22); b.custom_minimum_size.x = 96; b.size_flags_vertical = SIZE_SHRINK_CENTER; b.disabled = not Ausbau.bezahlbar(t) or haupt.karte.kampf.aktiv; h.add_child(b)
	return p

# --- Toves Liste -------------------------------------------------------------------------
func _tove() -> void:
	_flaeche.add_child(Stil.text("Deine Nichte hat dir einen Zettel mitgegeben: zwölf Fragen an die Erde. Zu jeder gibt es irgendwo in Berlin eine Antwort zum Mitnehmen. Vier, acht und zwölf Antworten bringen dich auch selbst weiter.", 21, Stil.SALZ, Stil.schrift, true))
	var ro := rolle(Vector2(1120, 500)); _flaeche.add_child(ro.get_parent()); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 10); ro.add_child(g)
	for t: String in Ausbau.TOVE:
		var e: Array = Ausbau.TOVE[t]; var da := Spiel.f(t); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .7 if da else .3), 6, 10, 6)); p.custom_minimum_size = Vector2(546, 92); g.add_child(p)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); p.add_child(h); var b := Stil.bild(Daten.icon(t), 74); if not da: b.modulate = Color(.10, .13, .17, .85)
		h.add_child(b); var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation", 1); h.add_child(v)
		v.add_child(Stil.text("»%s«" % e[1], 20, Stil.SENF if da else Stil.SALZ, Stil.fett, true)); v.add_child(Stil.text(e[2] if da else "Noch keine Antwort.", 18, Color("c9d5df") if da else Stil.GRAU, Stil.schrift, true))
