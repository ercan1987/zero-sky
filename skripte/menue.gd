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
	i.add_child(Stil.knopf("Musik an oder aus", func(): Ton.schalte_musik(), 26))
	i.add_child(Stil.knopf("Zum Titel", func(): await h._zu(); h.titel(), 26))
	i.add_child(Stil.text("Linksklick: gehen, reden, benutzen · Rechtsklick: ansehen\nWaffe anklicken oder A: jede Person angreifen\nMausrad: Zoom · Pfeiltasten: Kamera\nQ: Waffe wechseln · H: heilen · S: schleichen\nTab: alles Benutzbare zeigen\nI: Tasche · C: Werte · J: Aufträge\n1 bis 4: Angriffsart · Leertaste: Zug beenden", 21, Stil.GRAU))
	return f
