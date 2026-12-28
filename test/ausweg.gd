extends Node
## Stirbt jemand, bleibt der Hauptweg offen? Und welche Auftraege haengen dann in der Luft?
## Aufruf: godot --headless --path . res://test/ausweg.tscn
func toetbar(karten: Array) -> Array:
	var r := {}
	for k in karten:
		for i in Karte.BESETZUNG.get(k, {}).values(): if Dialoge.D.has(i) and not Daten.FIGUREN[i].get("kind", false): r[i] = true
		for g in Daten.GAST.get(k, {}).values(): if Dialoge.D.has(g[0]) and not Daten.FIGUREN[g[0]].get("kind", false): r[g[0]] = true
	if "alex" in karten: r["kira"] = true
	return r.keys()

func _ready() -> void:
	Karte.nimm_staedte(); var fehler := 0; var alle := {"berlin": Ausweg.BERLIN}
	for o in Daten.REIHE + ["hausstille"]: alle[o] = Daten.karten(o)
	for o: String in alle:
		var t0 := Time.get_ticks_msec(); var k: Array = alle[o]; var a := Ausweg.rechne(k, []); var ms := Time.get_ticks_msec() - t0
		var auf: Array = Daten.QUESTS.keys().filter(func(q): return a.Q.has(q) and q != "schirm")
		var offen: Array = auf.filter(func(q): return not a.schafft(q))
		print("== ", o, "  ", auf.size(), " Auftraege, ", ms, " ms, ohne Tote nicht loesbar: ", offen)
		var ziel := func(x: Ausweg) -> bool: return x.F.keys().any(func(f): return (f as String).begins_with("#ende_")) if o in ["berlin", "hausstille"] else Daten.stadt(o).STATION.frei.any(func(b): return x.gilt(b))
		var h := Ausweg.rechne(k, [], {}, true); print("   ohne jede Probe und jeden Kampf: Hauptweg ", ziel.call(h), ", nicht loesbar: ", auf.filter(func(q): return not h.schafft(q)))
		var leute := toetbar(k)
		for i in leute:
			var x := Ausweg.rechne(k, [i]); var weg: Array = auf.filter(func(q): return a.schafft(q) and not x.schafft(q))
			var mehr: Array = weg.filter(func(q): return Daten.QUEST_PERSON.get(q, "") != i)
			var hs := Ausweg.rechne(k, [i], {}, true)
			if not ziel.call(x): fehler += 1; print("   HAUPTWEG ZU ohne ", i)
			elif ziel.call(h) and not ziel.call(hs): print("   schwer (ohne Proben zu) ohne ", i)
			if not mehr.is_empty(): print("   ohne ", i, " haengt: ", mehr)
		var y := Ausweg.rechne(k, leute); print("   alle tot: Hauptweg ", ziel.call(y)); if not ziel.call(y): fehler += 1
		var orte: Array = ["alex", "kuppel"] if o == "berlin" else ([o] if o != "hausstille" else [])
		for z: String in orte: # ein Mord, und an diesem Ort redet niemand mehr mit dir. Wer lebt, kann aber noch sterben
			var gr: Array = Daten.FIGUREN.keys().filter(func(i): return Daten.FIGUREN[i].get("grp", "") == z and i != "juno")
			for hart in [false, true]:
				var zo := Ausweg.rechne(k, gr, {"zorn": [z], "flaggen": {"x": true}}, hart); var gut: bool = ziel.call(zo)
				if not gut: var kopf: Array = gr.filter(func(i): return not ziel.call(zo) and ziel.call(Ausweg.rechne(k, gr, {"zorn": [z], "flaggen": {i + "_tot": true}}, hart))); gut = not kopf.is_empty(); print("   Zorn in ", z, (" (ohne Proben)" if hart else ""), ": weiter nur ueber ", kopf)
				if not gut and hart and o != "berlin": gut = true; print("   Zorn in ", z, " (ohne Proben): nur noch mit Gewalt am Pult")
				if not gut: fehler += 1; print("   HAUPTWEG ZU bei Zorn in ", z, " hart ", hart)
	print("AUSWEG Fehler: ", fehler); get_tree().quit(fehler)
