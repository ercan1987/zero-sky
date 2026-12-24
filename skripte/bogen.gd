class_name Bogen extends Fenster
var _r: HBoxContainer

static func neu(h: Node) -> Bogen:
	var f := Bogen.new(); f.haupt = h; f.baue(Spiel.rufname, Vector2(1200, 700))
	f._r = HBoxContainer.new(); f._r.add_theme_constant_override("separation", 34); f.inhalt.add_child(f._r); f._zeige(); return f

func _zeige() -> void:
	leere(_r)
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 290; a.add_theme_constant_override("separation", 6); _r.add_child(a)
	var p := Strippenblick.portraet(200); p.size_flags_horizontal = SIZE_SHRINK_BEGIN; a.add_child(p)
	a.add_child(Stil.text("Stufe %d" % Spiel.stufe, 28, Stil.SENF, Stil.fett))
	a.add_child(Stil.text("Erfahrung %d von %d" % [Spiel.xp, Spiel.xp_bis(Spiel.stufe)], 21, Stil.GRAU))
	for z in [["Lebenspunkte", "%d / %d" % [Spiel.hp, Spiel.max_hp()]], ["Aktionspunkte", Spiel.max_ap()], ["Schutz", Spiel.schutz()], ["Ausweichen", Spiel.ausweichen()]]: a.add_child(_paar(z[0], str(z[1])))
	if Spiel.kapitel == 2 and not Spiel.team.is_empty():
		a.add_child(Stil.text("Begleiter", 24, Stil.SALZ, Stil.fett))
		for i in Spiel.team: a.add_child(Stil.text("%s %s" % [Daten.FIGUREN[i].n, Reise.naehe_wort(i)], 20, Stil.WASSER, null, true))
	var b := VBoxContainer.new(); b.custom_minimum_size.x = 400; b.add_theme_constant_override("separation", 6); _r.add_child(b)
	b.add_child(Stil.text("Fertigkeiten" + ("  ·  %d Punkte frei" % Spiel.punkte if Spiel.punkte > 0 else ""), 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.FERTIGKEITEN:
		var h := _paar(Daten.FERTIGKEITEN[id][0], str(Spiel.fert(id))); h.tooltip_text = Daten.FERTIGKEITEN[id][1]; h.mouse_filter = MOUSE_FILTER_STOP
		var k := Stil.knopf("+3", func():
			var n := mini(3, Spiel.punkte); Spiel.punkte -= n; Spiel.bonus[id] = int(Spiel.bonus.get(id, 0)) + n; Spiel.geaendert.emit(); _zeige(), 20)
		k.disabled = Spiel.punkte <= 0; h.add_child(k); b.add_child(h)
	var c := VBoxContainer.new(); c.custom_minimum_size.x = 380; c.add_theme_constant_override("separation", 6); _r.add_child(c)
	c.add_child(Stil.text("Attribute" + ("  ·  %d Punkt frei" % Spiel.attr_offen if Spiel.attr_offen > 0 else ""), 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.ATTRIBUTE:
		var h := _paar(Daten.ATTRIBUTE[id][0] + (" (+2)" if id == "kraft" and "hydraulik" in Spiel.talente else ""), str(Spiel.attr[id])); h.tooltip_text = Daten.ATTRIBUTE[id][1]; h.mouse_filter = MOUSE_FILTER_STOP; c.add_child(h)
		if Spiel.attr_offen > 0 and int(Spiel.attr[id]) < 10: h.add_child(Stil.knopf("+1", func(): Spiel.attr[id] += 1; Spiel.attr_offen -= 1; Ton.fx("stufe"); Spiel.geaendert.emit(); _zeige(), 20))
	if Spiel.kapitel == 2 and Daten.in_welt(Spiel.ort): c.add_child(_paar("Ruf in " + Daten.ORTE[Daten.heimat(Spiel.ort)].n, "%+d  %s" % [Spiel.ansehen(Daten.heimat(Spiel.ort)), Spiel.rufwort(Daten.heimat(Spiel.ort))]))
	c.add_child(Stil.text("Implantate" if Spiel.talent_offen == 0 else "Neues Implantat wählen", 26, Stil.SALZ if Spiel.talent_offen == 0 else Stil.SENF, Stil.fett))
	for w in Spiel.wunden: c.add_child(Stil.text("%s: %s" % Spiel.WUNDEN[w], 20, Stil.KORALLE, null, true))
	var ro := rolle(Vector2(400, 300 if Spiel.talent_offen > 0 else 250)); c.add_child(ro.get_parent())
	if Spiel.talent_offen == 0:
		for t in Spiel.talente: ro.add_child(Stil.text(Daten.implantat(t), 20, Stil.WASSER, null, true))
		return
	for t: String in Daten.IMPLANTATE.keys() + Daten.TALENTE.keys():
		if t in Spiel.talente: continue
		var k := Stil.knopf(Daten.implantat(t), func(): Spiel.talente.append(t); _neu_eingebaut(); Spiel.talent_offen -= 1; Spiel.hp = mini(Spiel.hp, Spiel.max_hp()); Ton.fx("stufe"); Spiel.geaendert.emit(); _zeige(), 19)
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; k.alignment = HORIZONTAL_ALIGNMENT_LEFT; ro.add_child(k)

func _paar(a: String, b: String) -> HBoxContainer:
	var h := HBoxContainer.new(); var l := Stil.text(a, 23); l.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(l); h.add_child(Stil.text(b, 24, Stil.SENF, Stil.eng_fett)); h.add_theme_constant_override("separation", 12); return h

func _neu_eingebaut() -> void:
	if haupt.karte: haupt.karte.strippe.kleide()
