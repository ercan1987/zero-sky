extends Node
## Prueft Dialogdaten: Ziele, Bedingungen, Wirkungen und Erreichbarkeit.
func _ready() -> void:
	var fehler := 0
	var gesetzt := {}; var gefragt := {}
	var bekannt := ["nacht", "blitz", "set", "gib", "nimm", "geld", "xp", "fert", "quest", "einmal", "heile", "ruhe", "ton", "beitritt", "austritt", "laden", "kampf", "weg", "ende", "station", "aufbrechen", "ruf", "tat", "nah", "wunde", "zeit", "see", "mild", "einbau", "los", "tove", "schaden", "sicht", "treibe", "rausch", "akt"]
	for id in Dialoge.D:
		for k in Dialoge.D[id]:
			var n: Dictionary = Dialoge.D[id][k]
			var wirk: Array = n.get("do", []).duplicate()
			if n.a.is_empty(): print("keine Antwort ", id, "/", k); fehler += 1
			var sicher := false
			var wahl := {}
			for a in n.a:
				wirk.append_array(a.get("do", []))
				for z in [a.zu, a.get("nein", "")]:
					if z != "" and z != "@" and not Dialoge.D[id].has(z): print("Ziel fehlt ", id, "/", k, " -> ", z); fehler += 1
				if a.has("probe") and not a.has("nein"): print("nein fehlt ", id, "/", k); fehler += 1
				if a.has("probe") and not (Daten.ATTRIBUTE.has(a.probe[0]) or Daten.FERTIGKEITEN.has(a.probe[0])): print("Probe? ", a.probe); fehler += 1
				if not a.has("wenn"): sicher = true
				elif a.wenn.size() == 1: wahl[a.wenn[0]] = true
				for b in a.get("wenn", []):
					var t: PackedStringArray = b.trim_prefix("!").split(":")
					if t[0] == "hat" and not Daten.GEGENSTAENDE.has(t[1]): print("Ding? ", b); fehler += 1
					if t[0] == "talent" and not Daten.IMPLANTATE.has(t[1]): print("Talent? ", b); fehler += 1
					if t.size() == 1: gefragt[t[0]] = id
			for w in wahl:
				if wahl.has("!" + w): sicher = true
			if not sicher: print("Sackgasse moeglich ", id, "/", k); fehler += 1
			for w in wirk:
				if w.begins_with("kampf:") and not w.get_slice(":", 1) in ["haie", "duell", "horcher", "abholer"] + Bosse.GRUPPEN.keys() and not Daten.FEINDGRUPPEN.has(w.get_slice(":", 1)): print("Gruppe? ", w); fehler += 1
				if w.begins_with("laden:") and not Daten.LADEN.has(w.get_slice(":", 1)): print("Laden? ", w); fehler += 1
				var t: PackedStringArray = w.split(":")
				if not t[0] in bekannt: print("Wirkung? ", w); fehler += 1
				if t[0] == "set": gesetzt[t[1]] = true
				if t[0] == "mild": gesetzt["mild_" + t[1]] = true
				if t[0] == "tat" and not Daten.TATEN.has(t[1]): print("Tat? ", w); fehler += 1
				if t[0] == "einmal": gesetzt[t[1]] = true
				if t[0] == "gib" and not Daten.GEGENSTAENDE.has(t[1]): print("Ding? ", w); fehler += 1
				if t[0] == "quest" and not Daten.QUESTS[t[1]][1].has(int(t[2])): print("Quest? ", w); fehler += 1
	Karte.nimm_staedte()
	for i in Daten.SPRUECHE: if Dialoge.D.has(i) and not i in ["frau", "mann"]: print("Spruch verdeckt Dialog: ", i); fehler += 1
	for o in Daten.STAEDTE:
		var c: Dictionary = Daten.STAEDTE[o]
		for g in c.SIEG:
			for w in c.SIEG[g]:
				if w.begins_with("set:"): gesetzt[w.trim_prefix("set:")] = true
			if not Daten.FEINDGRUPPEN.has(g): print("SIEG ohne Gruppe ", g); fehler += 1
		var besetzt: Array = c.BESETZUNG.values(); var dinge: Dictionary = c.DINGE.duplicate()
		for v in c.get("VIERTEL", {}): besetzt += c.VIERTEL[v].BESETZUNG.values(); dinge.merge(c.VIERTEL[v].DINGE)
		for i: String in besetzt:
			if not c.FIGUREN.has(i): print("Figur? ", o, i); fehler += 1
			elif not Dialoge.D.has(i) and not c.SPRUECHE.has(i): print("stumm: ", o, "/", i); fehler += 1
		for m: String in dinge:
			if m.begins_with("zum_"): continue
			if not c.DIALOGDINGE.has(m) and not c.HINWEISE.has(m): print("Ding ohne Text ", o, "/", m); fehler += 1
		for m in c.DIALOGDINGE:
			if not Dialoge.D.has(c.DIALOGDINGE[m]) or not dinge.has(m.get_slice("/", m.count("/"))): print("Dingdialog? ", m); fehler += 1
		for i in c.START:
			for r in c.START[i]:
				if not Dialoge.D[i].has(r[1]): print("Start? ", i, " ", r[1]); fehler += 1
				for b in r[0]: if not b.contains(":"): gefragt[b.trim_prefix("!")] = i
		for r in c.STATION.frei: for b in r: gefragt[b] = o
		for i in c.FIGUREN:
			for b in c.FIGUREN[i].get("beute", []): if not Daten.GEGENSTAENDE.has(b[0]): print("Beute? ", b); fehler += 1
		for i in c.LADEN: for b in c.LADEN[i]: if not Daten.GEGENSTAENDE.has(b[0]): print("Ware? ", b); fehler += 1
		for a in ["bereit", "offen", "zu"]: if not c.SCHLUSS.has(a): print("Schluss? ", o); fehler += 1
		if not gesetzt.has(o + "_zugang") or not gesetzt.has(o + "_bereit"): print("nie offen/bereit: ", o); fehler += 1
		for w in c.WICHTIG: if not dinge.has(w): print("WICHTIG ohne Ding ", o, "/", w); fehler += 1
		for l in [c.get("FORT", {}).values(), c.get("NACHKLANG", []).map(func(e): return e[0]), c.get("EPILOG", []).map(func(e): return e[0]), c.get("GAST", {}).values().map(func(g): return g.values().map(func(x): return x[1]).reduce(func(a, b): return a + b))]:
			for bed in l: for b in bed: if not b.contains(":"): gefragt[b.trim_prefix("!")] = o
		for i in c.SPRUECHE: for z in c.SPRUECHE[i]: if z is Array: for b in z[0]: if not b.contains(":"): gefragt[b.trim_prefix("!")] = i
	for m in Daten.START.keys(): for r in Daten.START[m]:
		if Dialoge.D.has(m) and not Dialoge.D[m].has(r[1]): print("Start? ", m, " ", r[1]); fehler += 1
		for b: String in r[0]: if not b.contains(":"): gefragt[b.trim_prefix("!")] = m
	for l in [Akt2.NACHKLANG, Akt3.NACHKLANG, Akt4.NACHKLANG, Crew.ENDE]: for e in l: for b: String in e[0]: if not b.contains(":"): gefragt[b.trim_prefix("!")] = "Nachklang"
	for f in ["haus", "crew", "akt2", "akt3", "akt4", "bosse", "karte", "nacht", "spiel", "spree"]: # im Ablauf gesetzt
		var q := FileAccess.get_file_as_string("res://skripte/%s.gd" % f)
		for x in RegEx.create_from_string("flaggen\\[\"([a-z0-9_]+)\"\\] = ").search_all(q): gesetzt[x.get_string(1)] = true
		for x in RegEx.create_from_string("\"set:([a-z0-9_]+)\"").search_all(q): gesetzt[x.get_string(1)] = true
		for x in RegEx.create_from_string("Spiel\\.f\\(\"([a-z0-9_]+)\"\\)|S\\.f\\(\"([a-z0-9_]+)\"\\)").search_all(q): var y := x.get_string(1) + x.get_string(2); if f in ["haus", "crew", "akt2", "akt3", "akt4"]: gefragt[y] = f
	for i in Crew.REIHE: gesetzt[i + "_geholt"] = true
	for m in Haus.DIALOGDINGE: if not Dialoge.D.has(Haus.DIALOGDINGE[m]): print("Dingdialog? ", m); fehler += 1
	for d in Daten.GEGENSTAENDE:
		if d != "faust" and not ResourceLoader.exists(Daten.icon(d)): print("Icon? ", d); fehler += 1
	for t in Daten.TATEN: if not Daten.MEINUNG.has(t) and not Folgen.JEDE.keys().any(func(j): return t.ends_with("_" + j)): print("ohne Meinung: ", t)
	for q in Daten.QUEST_PERSON: if not Daten.QUESTS.has(q) or not Dialoge.D.has(Daten.QUEST_PERSON[q]): print("Questperson? ", q); fehler += 1
	for g in gefragt:
		if g.ends_with("_tot") or g.ends_with("_weg") or g.ends_with("_feind"): continue
		if not gesetzt.has(g) and not (g.begins_with("gesehen_") and Genau.FRAGEN.has(g.trim_prefix("gesehen_"))) and not g in ["horcher_tot", "nacht_vorbei", "juno_heim", "begleiter", "mit_zehn", "mit_pip", "tk_ringer_verloren", "war_teufelsberg", "berlin_offen", "berlin_zu", "juno_tot", "ring_verloren", "war_hausstille"]: print("Flagge nie gesetzt: ", g, " (", gefragt[g], ")"); fehler += 1
	for k in Daten.KISTEN:
		for b in Daten.KISTEN[k].drin:
			if not Daten.GEGENSTAENDE.has(b[0]): print("Kiste? ", k); fehler += 1
	print("DIALOGTEST Fehler: ", fehler)
	get_tree().quit(fehler)
