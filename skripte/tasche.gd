class_name Tasche extends Fenster
## Drei Blaetter: was du traegst, die Werkbank und Toves Liste.
const BLAETTER := {"inhalt": "Ausrüstung", "werkbank": "Werkbank", "tove": "Für Tove"}
var _wahl := ""
var _blatt := "inhalt"
var _reiter := HBoxContainer.new()
var _flaeche := VBoxContainer.new()
static var _zuletzt := "inhalt"

static func neu(h: Node, blatt := "") -> Tasche:
	var f := Tasche.new(); f.haupt = h; f._blatt = blatt if blatt != "" else _zuletzt
	f.baue("Tasche", Vector2(1556, 810)); f.inhalt.get_child(0).get_child(0).size_flags_horizontal = SIZE_FILL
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
	if _wahl != "" and not Spiel.inv.has(_wahl): _wahl = ""
	_flaeche.add_child(Inventar.neu(self))

static func _rang(d: String) -> int: return ["waffe", "wurf", "munition", "implantat", "ruestung", "heilung", "material", "quest", "kram"].find(Daten.GEGENSTAENDE[d].art) * 100 + (Ausbau.MATERIAL.find(d) if d in Ausbau.MATERIAL else 0)

# --- Werkbank ----------------------------------------------------------------------------
func _werkbank() -> void:
	var m := HBoxContainer.new(); m.add_theme_constant_override("separation", 12); _flaeche.add_child(m)
	for d: String in Ausbau.MATERIAL:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.TINTE, .75), 5, 8, 2)); p.tooltip_text = Daten.GEGENSTAENDE[d].txt; m.add_child(p); var h := HBoxContainer.new(); h.mouse_filter = MOUSE_FILTER_IGNORE; p.add_child(h); h.add_child(Stil.bild(Daten.icon(d), 46))
		var t := Stil.text("%s\n%d" % [Daten.GEGENSTAENDE[d].n, int(Spiel.inv.get(d, 0))], 19, Stil.SALZ if Spiel.hat(d) else Stil.GRAU, Stil.eng_fett); t.custom_minimum_size.x = 98; h.add_child(t)
	var ro := rolle(Vector2(1440, 600)); _flaeche.add_child(ro.get_parent())
	for gr in [["anzug", "Dein Anzug"], ["waffe", "Deine Waffen"], ["wurf", "Zum Werfen, immer zwei Stück"], ["boot", "Dein Boot"]]:
		if gr[0] == "boot" and Spiel.kapitel != 1: continue
		ro.add_child(Stil.text(gr[1], 25, Stil.WASSER, Stil.fett)); var l: Array = Ausbau.TEILE.keys().filter(func(t): return Ausbau.TEILE[t][1] == gr[0])
		if gr[0] == "waffe": l = Spiel.inv.keys().filter(func(d): return Daten.GEGENSTAENDE[d].art == "waffe").map(func(d): return "w_" + d)
		if gr[0] == "waffe": l.sort_custom(func(a, b): return _nah(a.substr(2)) < _nah(b.substr(2)))
		if gr[0] == "wurf": for d: String in Waffen.REZEPTE: ro.add_child(_wurf(d))
		for t: String in l:
			ro.add_child(_teil(t)); if gr[0] == "waffe": ro.add_child(_umbau(t.substr(2)))
	if haupt.karte.kampf.aktiv: _flaeche.add_child(Stil.text("Im Kampf hast du dafür keine Hand frei.", 20, Stil.KORALLE))

func _preis(h: Control, preis: Dictionary) -> void:
	for d: String in preis:
		var e := HBoxContainer.new(); e.add_theme_constant_override("separation", 2); e.tooltip_text = Daten.GEGENSTAENDE[d].n; e.mouse_filter = MOUSE_FILTER_STOP; e.add_child(Stil.bild(Daten.icon(d), 34)); var da := int(Spiel.inv.get(d, 0))
		var z := Stil.text("%d/%d" % [da, preis[d]], 20, Stil.WASSER if da >= preis[d] else Stil.KORALLE.lightened(.25), Stil.eng_fett); z.size_flags_vertical = SIZE_SHRINK_CENTER; e.add_child(z); h.add_child(e)

func _wurf(d: String) -> Control:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .55), 6, 14, 5)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); p.add_child(h); h.add_child(Stil.bild(Daten.icon(d), 46))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.add_child(Stil.text("%s   %d dabei" % [Daten.GEGENSTAENDE[d].n, int(Spiel.inv.get(d, 0))], 22, Stil.SALZ, Stil.fett)); v.add_child(Stil.text(Waffen.WURFTEXT[d], 18, Color("b9c7d3"), null, true))
	_preis(h, Waffen.REZEPTE[d]); var b := Stil.knopf("Basteln", func(): Waffen.bastle(d); _zeige(), 21); b.custom_minimum_size.x = 96; b.size_flags_vertical = SIZE_SHRINK_CENTER; b.disabled = not Waffen.baubar(d) or haupt.karte.kampf.aktiv; h.add_child(b); return p

## Umbau: eins von beiden, spaeter tauschbar
func _umbau(d: String) -> Control:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); var l := Stil.text("Umbau", 19, Stil.GRAU); l.custom_minimum_size.x = 80; l.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(l); var hat := false
	for u: String in ["a", "b"]:
		var e: Array = Waffen.UMBAU[Waffen.fam(d)][u]; var an := Waffen.umbau(u, d); hat = hat or an
		var b := Stil.knopf("%s%s: %s" % ["✓ " if an else "", e[0], e[1]], func(): Waffen.baue_um(d, u); _zeige(), 19); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = SIZE_EXPAND_FILL; b.clip_text = true; b.tooltip_text = "%s: %s" % e; b.disabled = not Waffen.umbaubar(d, u) or haupt.karte.kampf.aktiv
		if an: b.add_theme_stylebox_override("disabled", Stil.kasten(Stil.WASSER.darkened(.55))); b.add_theme_color_override("font_disabled_color", Stil.SALZ)
		h.add_child(b)
	_preis(h, Waffen.UMBAUPREIS); var c := Control.new(); c.custom_minimum_size.x = 8; h.add_child(c); return h

## Was in der Hand ist, steht oben
static func _nah(d: String) -> int: return 0 if d == Spiel.waffe else (1 if d == Spiel.waffe2 else 2 + Waffen.FAM.keys().find(d))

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
	var ro := rolle(Vector2(1440, 610)); _flaeche.add_child(ro.get_parent()); var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 10); ro.add_child(g)
	for t: String in Ausbau.TOVE:
		var e: Array = Ausbau.TOVE[t]; var da := Spiel.f(t); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .7 if da else .3), 6, 10, 6)); p.custom_minimum_size = Vector2(464, 104); g.add_child(p)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); p.add_child(h); var b := Stil.bild(Daten.icon(t), 74); if not da: b.modulate = Color(.10, .13, .17, .85)
		h.add_child(b); var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.size_flags_vertical = SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation", 1); h.add_child(v)
		v.add_child(Stil.text("»%s«" % e[1], 20, Stil.SENF if da else Stil.SALZ, Stil.fett, true)); v.add_child(Stil.text(e[2] if da else "Noch keine Antwort.", 18, Color("c9d5df") if da else Stil.GRAU, Stil.schrift, true))
