class_name Niederlage extends Fenster
static func neu(h: Node) -> Niederlage:
	var f := Niederlage.new(); f.haupt = h; f.baue("Auf Grund gelaufen", Vector2(640, 0), false)
	f.inhalt.add_child(Stil.text("Das Salz nimmt jeden auf, ohne Fragen zu stellen. Irgendwo hinter dir blinkt Turm 9 weiter.", 25, Stil.SALZ, Stil.schrift, true))
	var l := Stil.knopf("Letzten Stand laden", func(): h.weiter(), 26); l.disabled = not Spiel.gibt_stand(); f.inhalt.add_child(l)
	f.inhalt.add_child(Stil.knopf("Zum Titel", func(): h.titel(), 26)); return f
