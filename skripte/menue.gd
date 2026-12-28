class_name Menue extends Fenster
static func neu(h: Node) -> Menue:
	var f := Menue.new(); f.haupt = h; f.baue("Pause", Vector2(620, 0))
	var i := f.inhalt
	var s := Stil.knopf("Speichern", func():
		if h.karte.kampf.aktiv: h.hud.melde("Im Kampf kannst du nicht speichern.")
		elif Spiel.speichern(h.karte.strippe.zelle): h.hud.melde("Gespeichert.")
		else: h.hud.melde("Speichern ist hier nicht möglich.")
		h.schliesse(), 26)
	i.add_child(s)
	var l := Stil.knopf("Letzten Stand laden", func(): h.weiter(), 26); l.disabled = not Spiel.gibt_stand(); i.add_child(l)
	var au := Stil.knopf("Aussehen ändern", func():
		if h.karte.kampf.aktiv: h.hud.melde("Mitten im Kampf? Später."); h.schliesse()
		else: h.spiegel(), 26)
	i.add_child(au)
	i.add_child(stimmknopf(26))
	for b: String in Ton.laut: i.add_child(_regler(b))
	i.add_child(Stil.knopf("Zum Titel", func(): await h._zu(); h.titel(), 26))
	i.add_child(Stil.text("Linksklick: gehen, reden, durchsuchen · Rechtsklick: untersuchen und mehr\nRot umrandet: gehört jemandem. S: schleichen, dann siehst du, wohin die Leute schauen\nWaffe anklicken oder A: jede Person angreifen\nMausrad: Zoom · Pfeiltasten oder Maus am Bildrand: umsehen\nQ: Waffe wechseln · H: heilen\nTab: alles zeigen, was man durchsuchen kann\nI: Tasche · C: Werte · J: Aufträge\n1 bis 4: Angriffsart · Leertaste: Zug beenden", 21, Stil.GRAU))
	return f

static func stimmknopf(gr: int) -> Button:
	var k := Stil.knopf("", func(): pass, gr); var zeige := func(): k.text = "Sprachausgabe: " + ("an" if Ton.stimmen_an else "aus")
	k.tooltip_text = "Berlin ist vertont. Die Stimmen sind von einer KI gesprochen (Qwen3-TTS)."
	k.pressed.connect(func(): Ton.schalte_stimmen(); zeige.call()); zeige.call(); return k

static func _regler(b: String) -> Control:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16)
	var t := Stil.text(b, 24); t.custom_minimum_size.x = 120; h.add_child(t)
	var s := HSlider.new(); s.max_value = 1; s.step = .05; s.value = Ton.laut[b]; s.focus_mode = Control.FOCUS_NONE; s.custom_minimum_size = Vector2(0, 40); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(s)
	var p := Stil.text("%d %%" % roundi(s.value * 100), 22, Stil.WASSER); p.custom_minimum_size.x = 70; p.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; h.add_child(p)
	s.value_changed.connect(func(w: float): Ton.stelle(b, w); p.text = "%d %%" % roundi(w * 100))
	return h
