class_name Bogen extends Fenster
var _r: HBoxContainer

static func neu(h: Node) -> Bogen:
	var f := Bogen.new(); f.haupt = h; f.baue(Spiel.rufname, Vector2(1180, 640))
	f._r = HBoxContainer.new(); f._r.add_theme_constant_override("separation", 34); f.inhalt.add_child(f._r); f._zeige(); return f

func _zeige() -> void:
	leere(_r)
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 290; a.add_theme_constant_override("separation", 6); _r.add_child(a)
	var p := Stil.bild("res://portraits/strippe.png", 200); p.size_flags_horizontal = SIZE_SHRINK_BEGIN; a.add_child(p)
	a.add_child(Stil.text("Stufe %d" % Spiel.stufe, 28, Stil.SENF, Stil.fett))
	a.add_child(Stil.text("Erfahrung %d von %d" % [Spiel.xp, Spiel.xp_bis(Spiel.stufe)], 21, Stil.GRAU))
	for z in [["Lebenspunkte", "%d / %d" % [Spiel.hp, Spiel.max_hp()]], ["Aktionspunkte", Spiel.max_ap()], ["Schutz", Spiel.schutz()], ["Ausweichen", Spiel.ausweichen()]]: a.add_child(_paar(z[0], str(z[1])))
	var b := VBoxContainer.new(); b.custom_minimum_size.x = 400; b.add_theme_constant_override("separation", 6); _r.add_child(b)
	b.add_child(Stil.text("Fertigkeiten" + ("  ·  %d Punkte frei" % Spiel.punkte if Spiel.punkte > 0 else ""), 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.FERTIGKEITEN:
		var h := _paar(Daten.FERTIGKEITEN[id][0], str(Spiel.fert(id))); h.tooltip_text = Daten.FERTIGKEITEN[id][1]; h.mouse_filter = MOUSE_FILTER_STOP
		var k := Stil.knopf("+3", func():
			var n := mini(3, Spiel.punkte); Spiel.punkte -= n; Spiel.bonus[id] = int(Spiel.bonus.get(id, 0)) + n; Spiel.geaendert.emit(); _zeige(), 20)
		k.disabled = Spiel.punkte <= 0; h.add_child(k); b.add_child(h)
	var c := VBoxContainer.new(); c.custom_minimum_size.x = 380; c.add_theme_constant_override("separation", 6); _r.add_child(c)
	c.add_child(Stil.text("Attribute", 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.ATTRIBUTE: c.add_child(_paar(Daten.ATTRIBUTE[id][0], str(Spiel.attr[id])))
	if Spiel.kapitel == 2 and Daten.in_welt(Spiel.ort): c.add_child(_paar("Ruf in " + Daten.ORTE[Daten.heimat(Spiel.ort)].n, "%+d  %s" % [Spiel.ansehen(Daten.heimat(Spiel.ort)), Spiel.rufwort(Daten.heimat(Spiel.ort))]))
	c.add_child(Stil.text("Implantate" if Spiel.talent_offen == 0 else "Neues Implantat wählen", 26, Stil.SALZ if Spiel.talent_offen == 0 else Stil.SENF, Stil.fett))
	for t in Spiel.talente: c.add_child(Stil.text("%s: %s" % Daten.TALENTE[t], 20, Stil.WASSER, null, true))
	if Spiel.talent_offen > 0:
		var ro := rolle(Vector2(380, 230)); c.add_child(ro.get_parent())
		for t: String in Daten.TALENTE:
			if t in Spiel.talente: continue
			var k := Stil.knopf("%s: %s" % Daten.TALENTE[t], func(): Spiel.talente.append(t); Spiel.talent_offen -= 1; Ton.fx("stufe"); Spiel.geaendert.emit(); _zeige(), 19)
			k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; ro.add_child(k)

func _paar(a: String, b: String) -> HBoxContainer:
	var h := HBoxContainer.new(); var l := Stil.text(a, 23); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l); h.add_child(Stil.text(b, 24, Stil.SENF, Stil.eng_fett)); h.add_theme_constant_override("separation", 12); return h
