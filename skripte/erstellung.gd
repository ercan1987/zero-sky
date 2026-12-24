class_name Erstellung extends Fenster
var _a := {"kraft": 4, "flink": 4, "auge": 4, "kopf": 4, "stimme": 4}
var _rest := 5
var _spez: Array = []
var _tal := ""
var _name: LineEdit
var _r: HBoxContainer
var _los: Button
var welt := false
var _blick := Strippenblick.new()

func _ready() -> void:
	var p := Panorama.new(); add_child(p); p.zeige("alex", 0.0)
	baue("Was kannst du?", Vector2(1540, 760), false)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); inhalt.add_child(h)
	h.add_child(Stil.text("Name", 24)); _name = LineEdit.new(); _name.text = "Jette" if Spiel.aussehen.get("g", "m") == "w" else "Jonne"; _name.max_length = 18; _name.custom_minimum_size = Vector2(260, 0); _name.add_theme_font_size_override("font_size", 24); h.add_child(_name)
	h.add_child(Stil.text("   Schnellstart:", 22, Stil.GRAU))
	h.add_child(Stil.knopf("Netzläufer", func(): _vor({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["reden", "hacken"], "taktgefuehl")))
	h.add_child(Stil.knopf("Scharfschütze", func(): _vor({"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, ["schiessen", "schleichen"], "windleser")))
	h.add_child(Stil.knopf("Schläger", func(): _vor({"kraft": 8, "flink": 7, "auge": 5, "kopf": 2, "stimme": 3}, ["nahkampf", "heilen"], "zaeh")))
	var q := HBoxContainer.new(); q.add_theme_constant_override("separation", 26); inhalt.add_child(q)
	_blick.custom_minimum_size = Vector2(250, 560); _blick.mindestbreite = .74; _blick.m.zeige(Spiel.aussehen, ""); q.add_child(_blick)
	_r = HBoxContainer.new(); _r.add_theme_constant_override("separation", 34); q.add_child(_r)
	var u := HBoxContainer.new(); u.add_theme_constant_override("separation", 14); inhalt.add_child(u)
	u.add_child(Stil.knopf("Zurück", func(): haupt.erstelle(welt), 24)); var s := Control.new(); s.size_flags_horizontal = SIZE_EXPAND_FILL; u.add_child(s)
	_los = Stil.knopf("Aufbrechen", _start, 30); _los.add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.1), 8, 26, 8)); _los.add_theme_stylebox_override("hover", Stil.kasten(Stil.KORALLE, 8, 26, 8)); u.add_child(_los)
	_zeige()

func _vor(a: Dictionary, s: Array, t: String) -> void:
	_a = a.duplicate(); _rest = 0; _spez = s.duplicate(); _tal = t; _zeige()

func _zeige() -> void:
	leere(_r); _blick.m.zeige(Spiel.aussehen, _tal)
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 380; a.add_theme_constant_override("separation", 4); _r.add_child(a)
	a.add_child(Stil.text("Attribute  ·  %d Punkte übrig" % _rest, 26, Stil.SENF if _rest > 0 else Stil.SALZ, Stil.fett))
	for id: String in Daten.ATTRIBUTE:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); a.add_child(h)
		var l := Stil.text(Daten.ATTRIBUTE[id][0], 26); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l)
		var m := Stil.knopf("−", func(): _a[id] -= 1; _rest += 1; _zeige(), 24); m.disabled = _a[id] <= 1; m.custom_minimum_size.x = 44; h.add_child(m)
		var z := Stil.text(str(_a[id]), 30, Stil.SENF, Stil.eng_fett); z.custom_minimum_size.x = 26; z.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; h.add_child(z)
		var q := Stil.knopf("+", func(): _a[id] += 1; _rest -= 1; _zeige(), 24); q.disabled = _rest <= 0 or _a[id] >= 8; q.custom_minimum_size.x = 44; h.add_child(q)
		a.add_child(Stil.text(Daten.ATTRIBUTE[id][1], 19, Stil.GRAU, null, true))
	var b := VBoxContainer.new(); b.custom_minimum_size.x = 380; b.add_theme_constant_override("separation", 5); _r.add_child(b)
	b.add_child(Stil.text("Gelernt  ·  %d von 2 (je +20)" % _spez.size(), 26, Stil.SENF if _spez.size() < 2 else Stil.SALZ, Stil.fett))
	for id: String in Daten.FERTIGKEITEN:
		var an := id in _spez
		var k := Stil.knopf("%s: %s" % Daten.FERTIGKEITEN[id], func():
			if an: _spez.erase(id)
			elif _spez.size() < 2: _spez.append(id)
			_zeige(), 20)
		_marke(k, an); b.add_child(k)
	var c := VBoxContainer.new(); c.custom_minimum_size.x = 400; c.add_theme_constant_override("separation", 5); _r.add_child(c)
	c.add_child(Stil.text("Implantat  ·  eins wählen", 26, Stil.SENF if _tal == "" else Stil.SALZ, Stil.fett))
	for id: String in Daten.TALENTE:
		var k := Stil.knopf("%s: %s" % Daten.TALENTE[id], func(): _tal = id; _zeige(); _blick.nah(0.0 if id in ["seebeine", "zaeh", "kielholer"] else .72), 19); _marke(k, id == _tal); c.add_child(k)
	_los.disabled = _rest > 0 or _spez.size() < 2 or _tal == ""

func _marke(k: Button, an: bool) -> void:
	k.alignment = HORIZONTAL_ALIGNMENT_LEFT; k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if an:
		for z in ["normal", "hover"]: k.add_theme_stylebox_override(z, Stil.kasten(Stil.KORALLE.darkened(.15)))

func _start() -> void:
	Spiel.attr = _a.duplicate(); Spiel.rufname = _name.text.strip_edges() if _name.text.strip_edges() != "" else "Jonne"
	Spiel.neu(); Handel.lager.clear()
	for s in _spez: Spiel.bonus[s] = 20
	Spiel.talente = [_tal]; Spiel.hp = Spiel.max_hp()
	if welt: haupt.starte_welt()
	else: haupt.starte_neu()
