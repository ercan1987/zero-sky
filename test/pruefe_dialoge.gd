extends Node
## Prueft Dialogdaten: Ziele, Bedingungen, Wirkungen und Erreichbarkeit.
func _ready() -> void:
	var fehler := 0
	var gesetzt := {}; var gefragt := {}
	var bekannt := ["set", "gib", "nimm", "geld", "xp", "fert", "quest", "einmal", "heile", "ruhe", "ton", "beitritt", "austritt", "laden", "kampf", "weg", "ende"]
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
					if z != "" and not Dialoge.D[id].has(z): print("Ziel fehlt ", id, "/", k, " -> ", z); fehler += 1
				if a.has("probe") and not a.has("nein"): print("nein fehlt ", id, "/", k); fehler += 1
				if a.has("probe") and not (Daten.ATTRIBUTE.has(a.probe[0]) or Daten.FERTIGKEITEN.has(a.probe[0])): print("Probe? ", a.probe); fehler += 1
				if not a.has("wenn"): sicher = true
				elif a.wenn.size() == 1: wahl[a.wenn[0]] = true
				for b in a.get("wenn", []):
					var t: PackedStringArray = b.trim_prefix("!").split(":")
					if t[0] == "hat" and not Daten.GEGENSTAENDE.has(t[1]): print("Ding? ", b); fehler += 1
					if t.size() == 1: gefragt[t[0]] = id
			for w in wahl:
				if wahl.has("!" + w): sicher = true
			if not sicher: print("Sackgasse moeglich ", id, "/", k); fehler += 1
			for w in wirk:
				var t: PackedStringArray = w.split(":")
				if not t[0] in bekannt: print("Wirkung? ", w); fehler += 1
				if t[0] == "set": gesetzt[t[1]] = true
				if t[0] == "einmal": gesetzt[t[1]] = true
				if t[0] == "gib" and not Daten.GEGENSTAENDE.has(t[1]): print("Ding? ", w); fehler += 1
				if t[0] == "quest" and not Daten.QUESTS[t[1]][1].has(int(t[2])): print("Quest? ", w); fehler += 1
	for g in gefragt:
		if not gesetzt.has(g) and not g in ["horcher_tot", "juno_heim"]: print("Flagge nie gesetzt: ", g); fehler += 1
	for k in Daten.KISTEN:
		for b in Daten.KISTEN[k].drin:
			if not Daten.GEGENSTAENDE.has(b[0]): print("Kiste? ", k); fehler += 1
	print("DIALOGTEST Fehler: ", fehler)
	get_tree().quit(fehler)
