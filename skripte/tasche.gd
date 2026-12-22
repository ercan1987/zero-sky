class_name Tasche extends Fenster
var _v: GridContainer
var _d: VBoxContainer
var _wahl := ""

static func neu(h: Node) -> Tasche:
	var f := Tasche.new(); f.haupt = h
	f.baue("Tasche", Vector2(1080, 620))
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 28); f.inhalt.add_child(hb)
	f._v = GridContainer.new(); f._v.columns = 5; f._v.add_theme_constant_override("h_separation", 10); f._v.add_theme_constant_override("v_separation", 10)
	f._v.custom_minimum_size = Vector2(610, 480); hb.add_child(f._v)
	f._d = VBoxContainer.new(); f._d.custom_minimum_size = Vector2(370, 0); f._d.add_theme_constant_override("separation", 10); hb.add_child(f._d)
	f._wahl = Spiel.waffe if Spiel.inv.has(Spiel.waffe) else ""
	f._zeige(); return f

func _zeige() -> void:
	leere(_v); leere(_d)
	for d: String in Spiel.inv:
		var b := Stil.knopf("", func(): _wahl = d; _zeige()); b.custom_minimum_size = Vector2(114, 114); b.tooltip_text = Daten.GEGENSTAENDE[d].n
		if d == _wahl: b.add_theme_stylebox_override("normal", Stil.kasten(Stil.EMAILLE_HELL.lightened(.12)))
		var t := Stil.bild("res://icons/%s.png" % d, 90); t.set_anchors_and_offsets_preset(PRESET_FULL_RECT); b.add_child(t)
		if int(Spiel.inv[d]) > 1:
			var n := Stil.text(str(int(Spiel.inv[d])), 22, Stil.SALZ, Stil.eng_fett); n.position = Vector2(9, 82); b.add_child(n)
		if d in [Spiel.waffe, Spiel.ruestung]:
			var p := ColorRect.new(); p.color = Stil.KORALLE; p.size = Vector2(14, 14); p.position = Vector2(92, 8); p.mouse_filter = MOUSE_FILTER_IGNORE; b.add_child(p)
		_v.add_child(b)
	_d.add_child(Stil.text("%d Tropfen" % Spiel.geld, 24, Stil.SENF, Stil.eng_fett))
	if _wahl == "" or not Spiel.inv.has(_wahl):
		_d.add_child(Stil.text("Wähle einen Gegenstand.", 22, Stil.GRAU)); return
	var g: Dictionary = Daten.GEGENSTAENDE[_wahl]
	_d.add_child(Stil.bild("res://icons/%s.png" % _wahl, 150))
	_d.add_child(Stil.text(g.n, 30, Stil.SALZ, Stil.fett))
	if g.art == "waffe": _d.add_child(Stil.text("Schaden %d bis %d · %d AP · Reichweite %d%s" % [g.s[0], g.s[1], g.ap, g.rw, " · " + Daten.GEGENSTAENDE[g.mun].n if g.has("mun") else ""], 21, Stil.WASSER, null, true))
	_d.add_child(Stil.text(g.get("txt", ""), 22, Stil.SALZ, Stil.schrift, true))
	var k: Kampf = haupt.karte.kampf
	match g.art:
		"waffe", "ruestung":
			var an: bool = _wahl in [Spiel.waffe, Spiel.ruestung]
			var b := Stil.knopf("Ablegen" if an else "Ausrüsten", func(): Spiel.ausruesten(_wahl); haupt.karte.kleide_an(); k.waffenwechsel(); _zeige(), 25)
			b.disabled = k.aktiv and (k.am_zug != haupt.karte.lotse or g.art == "ruestung"); _d.add_child(b)
			if k.aktiv: _d.add_child(Stil.text("Wechsel kostet 1 AP. Rüstung nur außerhalb des Kampfes.", 19, Stil.GRAU, null, true))
		"heilung":
			var b := Stil.knopf("Benutzen" + (" (2 AP)" if k.aktiv else ""), func():
				if k.aktiv: k.heile_im_kampf(_wahl)
				else: Spiel.heile(_wahl)
				_zeige(), 25)
			b.disabled = Spiel.hp >= Spiel.max_hp(); _d.add_child(b)
