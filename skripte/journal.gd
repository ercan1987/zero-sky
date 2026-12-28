class_name Journal extends Fenster
static func neu(h: Node) -> Journal:
	var f := Journal.new(); f.haupt = h; f.baue("Aufträge", Vector2(860, 620))
	var v := f.rolle(Vector2(800, 500)); f.inhalt.add_child(v.get_parent())
	if Spiel.quests.is_empty(): v.add_child(Stil.text("Noch leer. Hatice am Eingang der Kugel wartet auf dich.", 24, Stil.GRAU, Stil.schrift, true))
	for durch in [false, true]:
		for q: String in _reihe():
			var st := Spiel.quest(q)
			if (st >= 8) != durch: continue
			v.add_child(Stil.text(Daten.QUESTS[q][0] + ({9: "  (erledigt)", 8: "  (gescheitert)"}.get(st, "")), 27, Stil.GRAU if durch else Stil.SENF, Stil.fett))
			v.add_child(Stil.text(Daten.QUESTS[q][1].get(st, "Wer dir das aufgetragen hat oder dabei helfen konnte, lebt nicht mehr oder redet nicht mehr mit dir."), 22, Stil.GRAU if durch else Stil.SALZ, Stil.schrift, true))
	if not Spiel.notizen.is_empty():
		v.add_child(Stil.text("Was dir aufgefallen ist", 27, Stil.WASSER, Stil.fett)); var l: Array = Spiel.notizen.values(); l.reverse()
		for t: String in l: v.add_child(Stil.text("– " + t, 22, Stil.SALZ, Stil.schrift, true))
	return f

## In der Welt stehen die neuen Auftraege oben
static func _reihe() -> Array:
	var r: Array = Spiel.quests.keys()
	if Spiel.kapitel == 2: r = r.filter(func(q): return q == "schirm" or Daten.STAEDTE.has(q) or Daten.NEBEN.has(q)) + r.filter(func(q): return q != "schirm" and not Daten.STAEDTE.has(q) and not Daten.NEBEN.has(q))
	return r
