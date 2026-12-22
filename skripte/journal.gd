class_name Journal extends Fenster
static func neu(h: Node) -> Journal:
	var f := Journal.new(); f.haupt = h; f.baue("Aufträge", Vector2(860, 620))
	var v := f.rolle(Vector2(800, 500)); f.inhalt.add_child(v.get_parent())
	if Spiel.quests.is_empty(): v.add_child(Stil.text("Noch leer. Hatice am Eingang der Kugel wartet auf dich.", 24, Stil.GRAU, Stil.schrift, true))
	for durch in [false, true]:
		for q: String in Spiel.quests:
			var st := Spiel.quest(q)
			if (st == 9) != durch: continue
			v.add_child(Stil.text(Daten.QUESTS[q][0] + ("  (erledigt)" if durch else ""), 27, Stil.GRAU if durch else Stil.SENF, Stil.fett))
			v.add_child(Stil.text(Daten.QUESTS[q][1].get(st, ""), 22, Stil.GRAU if durch else Stil.SALZ, Stil.schrift, true))
	return f
