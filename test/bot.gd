extends Node
## Spielt das Spiel automatisch durch. Aufruf: godot res://test/bot.tscn -- <modus>
var H: Node
var modus := "bilder"
var n := 0
var fehler := 0

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 0: modus = a[0]
	if not modus in ["bilder", "schau"]: Engine.time_scale = 8.0
	H = load("res://szenen/haupt.tscn").instantiate(); add_child(H)
	await w(.6)
	if modus == "bilder": await bilder()
	elif modus == "kampf": await kaempfe()
	elif modus == "angriff": await angriffe()
	elif modus == "schau": await schau()
	else: await enden()
	print("BOT fertig, Fehler: ", fehler); get_tree().quit(fehler)

func w(s: float) -> void: await get_tree().create_timer(s).timeout
func foto(t: String) -> void:
	await RenderingServer.frame_post_draw
	n += 1; get_viewport().get_texture().get_image().save_jpg("/tmp/bilder/%02d_%s.jpg" % [n, t], .88)
func pruef(b: bool, t: String) -> void:
	if not b: fehler += 1; print("FEHLER: ", t)

func start(attr := {"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, spez := ["schiessen", "nahkampf"], tal := "windleser") -> void:
	Spiel.attr = attr.duplicate(); Spiel.rufname = "Jonne"; Spiel.neu(); Handel.lager.clear()
	for s in spez: Spiel.bonus[s] = 20
	Spiel.talente = [tal]; Spiel.hp = Spiel.max_hp()

func reden(id: String, wahl: Array) -> void:
	var f: Figur = null
	for g in H.karte.figuren:
		if g.id == id or g.marke == id: f = g
	if f: H.karte.strippe.weg.clear(); H.karte.sprich_an(f)
	else: H.karte._benutzt(id)
	var t := 0.0
	while not (H.fenster is Dialogfenster) and t < 40: await w(.2); t += .2
	if not (H.fenster is Dialogfenster): pruef(false, "kein Gespraech mit " + id); return
	for i in wahl:
		await get_tree().process_frame
		if not (H.fenster is Dialogfenster): pruef(false, "Gespraech %s zu frueh zu Ende" % id); return
		var k: Button = null
		for b in H.fenster._a.get_children():
			if b.text.contains(i): k = b
		if k == null: pruef(false, "%s/%s: Antwort fehlt: %s" % [id, H.fenster.knoten, i]); H.schliesse(); return
		k.pressed.emit()
	await get_tree().process_frame

func bot_kampf() -> bool:
	var k: Kampf = H.karte.kampf; var L: Figur = H.karte.strippe; var r := 0
	while is_instance_valid(H.karte) and k.aktiv:
		if k.am_zug == L and not k.beschaeftigt and not L.tot:
			var z: Array = k.reihe.filter(func(f): return is_instance_valid(f) and f.feindlich and not f.tot)
			if z.is_empty(): await get_tree().process_frame; continue
			z.sort_custom(func(a, b): return k.chance(L, a) * 100 - a.hp > k.chance(L, b) * 100 - b.hp)
			var heil := ""
			for d in ["tran", "tang", "wasser", "fisch"]:
				if Spiel.hat(d): heil = d; break
			if Spiel.waffe != "faust" and Daten.GEGENSTAENDE[Spiel.waffe].has("mun") and not Spiel.hat(Daten.GEGENSTAENDE[Spiel.waffe].mun): Spiel.waffe = "messer" if Spiel.hat("messer") else "faust"
			if Spiel.hp < Spiel.max_hp() * .4 and heil != "" and L.ap >= 2: k.heile_im_kampf(heil)
			elif k.warum_nicht(z[0]) == "":
				if OS.has_environment("LAUT"): print(r, " greift ", z[0].marke, " ap ", L.ap)
				await k.greife_an(z[0])
			else:
				var best := L.zelle; var bd := 1e9
				for q in k.reichweite:
					for f in z:
						var d: float = Karte.abstand(q, f.zelle) + (0.0 if H.karte.sicht(q, f.zelle) else 10.0) + k.reichweite[q] * .05
						if d < bd: bd = d; best = q
				if not H.karte.sicht(best, z[0].zelle): # dem echten Weg folgen statt der Luftlinie
					best = L.zelle; var kurz := 999
					for f in z:
						var p: Array = H.karte.astar.get_id_path(L.zelle, f.zelle)
						if p.is_empty() or p.size() >= kurz: continue
						kurz = p.size(); best = L.zelle
						for q in p:
							if k.reichweite.has(q): best = q
				if best == L.zelle or L.ap < 2: k.beende_zug()
				else:
					var alt := L.ap
					if OS.has_environment("LAUT"): print(r, " Feinde ", z.map(func(f): return [f.marke, f.zelle, f.hp, f.flieht, f.ap, H.karte.sicht(L.zelle, f.zelle), H.karte.astar.get_id_path(L.zelle, f.zelle).size()]), " geht ", L.zelle, "->", best, " weg ", k._weg(best).size(), " ap ", L.ap)
					await k.klick(best, null)
					if L.ap == alt: k.beende_zug()
		r += 1
		if r > 12000:
			pruef(false, "Kampf haengt, am Zug %s, beschaeftigt %s, übrig %s" % [k.am_zug.id if k.am_zug else "-", k.beschaeftigt, k.reihe.filter(func(f): return f.feindlich and not f.tot).map(func(f): return [f.marke, f.hp, f.flieht, f.zelle, L.zelle])]); return false
		await get_tree().process_frame
	return not L.tot

func kaempfe() -> void:
	for fall in [["quadriga", "", 1, ["nagler"], "krabbe1"], ["kuppel", "", 2, ["nagler", "kette"], "drohne1"], ["oberbaum", "duell", 3, ["axt", "kette"], "vesna"], ["oberbaum", "haie", 4, ["harpune", "kette"], "vesna"], ["teufelsberg", "", 4, ["harpune", "kette"], "drohne3"], ["teufelsberg", "horcher", 5, ["harpune", "taucher"], "horcher"]]:
		var siege := 0; var rest := 0
		for i in 6:
			start()
			Spiel.stufe = fall[2]; Spiel.bonus.schiessen += 14 * (fall[2] - 1); Spiel.bonus.nahkampf += 6 * (fall[2] - 1); Spiel.hp = Spiel.max_hp()
			for g in fall[3]: Spiel.gib(g, 1, true); Spiel.ausruesten(g)
			Spiel.gib("naegel", 60, true); Spiel.gib("bolzen", 30, true); Spiel.gib("tran", 2, true); Spiel.gib("tang", 3, true)
			if fall[0] != "quadriga": Spiel.flaggen["begleiter"] = true
			if fall[1] == "horcher": Spiel.flaggen["losung"] = true
			if fall[0] == "kuppel": Spiel.quests["kuppel"] = 1
			Spiel.flaggen["bruecke_frei"] = true
			H.reise_an(fall[0]); await w(.5)
			var L: Figur = H.karte.strippe; var ziel: Vector2i = H.karte.marken[fall[4]]
			L.zelle = H.karte.freie_zelle(ziel + Vector2i(-3, 2)); L.position = H.karte.mitte(L.zelle)
			if H.karte.kira: H.karte.kira.zelle = H.karte.freie_zelle(L.zelle + Vector2i(-1, 1))
			H.karte.kampf.schnell = true; H.karte.kampf.beginne(fall[1])
			pruef(H.karte.kampf.aktiv, "Kampf startet: " + fall[0])
			if i % 2 == 1 and fall[0] in ["kuppel", "teufelsberg"]: H.karte.kampf.art = "hacken"; Spiel.bonus["hacken"] = 40
			if await bot_kampf(): siege += 1; rest += Spiel.hp
			await w(.2)
			if fall[0] == "kuppel" and Spiel.hp > 0: pruef(Spiel.quest("kuppel") == 9, "Kuppel frei")
			H._raeume(); await w(3.0); H._raeume()
		print("KAMPF ", fall[0], " ", fall[1], " Stufe ", fall[2], ": ", siege, "/6 Siege, Rest-Leben im Schnitt ", rest / maxi(1, siege))

func _figur(m: String) -> Figur:
	for g in H.karte.figuren:
		if g.marke == m or g.id == m: return g
	return null

## Bilder von Zielmodus, Schildern und Leiste. Die Maus wird dabei nur vorgetaeuscht.
func schau() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	start(); Spiel.gib("nagler", 1, true); Spiel.gib("naegel", 40, true); Spiel.gib("tran", 1, true)
	H.reise_an("alex"); await w(1.0); await foto("start")
	_setze("kiste_c", Vector2i(-1, 2)); await w(1.2); H.karte.schwebt = "kiste_c"; await w(.6); await foto("koffer")
	H.karte.schwebt = null; H.karte.zeige_alles = true; H.hud.frisch(); await w(.6); await foto("umsehen"); H.karte.zeige_alles = false
	Spiel.ausruesten("nagler"); H.karte.kleide_an(); _setze("bolle", Vector2i(3, 1)); H.karte.ziele_an(true); H.karte.schwebt = _figur("bolle"); H.karte._saum(_figur("bolle")); await w(1.0); await foto("ziel")
	H.karte.klick(_figur("bolle").position); await w(1.6); await foto("angriff")
	var t := 0.0
	while t < 14 and H.karte.kampf.aktiv and not (H.karte.kampf.am_zug == H.karte.strippe and H.karte.kampf.runde > 1): await w(.2); t += .2; if H.karte.kampf.am_zug == H.karte.strippe and not H.karte.kampf.beschaeftigt: H.karte.kampf.beende_zug()
	await foto("runde2"); H._raeume(); await w(4); H._raeume()
	start(); Spiel.flaggen["bruecke_frei"] = true; Spiel.quests["kuppel"] = 1; Spiel.flaggen["kuppel_aus"] = true
	for o in [["alex", "kiste_a"], ["alex", "kiste_b"], ["quadriga", "folie"], ["quadriga", "kiste_b"], ["kuppel", "kiste_b"], ["kuppel", "regler"], ["oberbaum", "kiste_c"], ["oberbaum", "folie"], ["teufelsberg", "kiste_b"], ["teufelsberg", "kiste_c"]]:
		H.reise_an(o[0]); H.karte.gesperrt = true; _setze(o[1], Vector2i(0, 0)); await w(1.3); await foto(o[0] + "_" + o[1])

## Jede Person im Spiel einmal grundlos angreifen
func angriffe() -> void:
	for o: String in Karte.BESETZUNG:
		for m: String in Karte.BESETZUNG[o]:
			if m in ["frau2", "mann2", "krabbe2", "krabbe3", "krabbe4", "drohne2", "drohne3", "hai1"]: continue
			for st in [1, 5]:
				start(); Spiel.stufe = st; Spiel.hp = Spiel.max_hp(); Spiel.gib("harpune" if st == 5 else "nagler", 1, true); Spiel.gib("bolzen", 40, true); Spiel.gib("naegel", 60, true); Spiel.gib("kette", 1, true); Spiel.gib("tran", 6, true)
				Spiel.ausruesten("harpune" if st == 5 else "nagler"); Spiel.ausruesten("kette"); Spiel.bonus.schiessen += 14 * (st - 1); Spiel.flaggen["losung"] = true; Spiel.flaggen["bruecke_frei"] = true
				Spiel.quests = {"juno": 1, "dach": 1, "stromdieb": 1, "warnung": 1}
				H.reise_an(o); await w(.4)
				var f := _figur(m); if f == null: pruef(false, "fehlt: " + m); continue
				var L: Figur = H.karte.strippe; L.zelle = H.karte.freie_zelle(f.zelle + Vector2i(2, 2)); L.position = H.karte.mitte(L.zelle)
				H.karte.kampf.schnell = true; H.karte.ziele_an(true); pruef(H.karte.zielen, "Zielmodus")
				H.karte.schwebt = f; H.karte.klick(f.position); await w(.3)
				var t := 0.0
				while not H.karte.kampf.aktiv and t < 12: await w(.2); t += .2
				if m == "milo": pruef(not H.karte.kampf.aktiv, "Milo bleibt unangetastet"); continue
				if m == "juno": pruef(not H.karte.kampf.aktiv, "Juno ist im Käfig geschützt"); continue
				if not H.karte.kampf.aktiv: pruef(false, "kein Kampf mit %s/%s" % [o, m]); continue
				var kaempft: Array = H.karte.figuren.filter(func(g): return g.feindlich and not g.flieht).map(func(g): return g.marke)
				var flieht: Array = H.karte.figuren.filter(func(g): return g.flieht).map(func(g): return g.marke)
				var sieg := await bot_kampf(); await w(.3)
				var tot: Array = H.karte.figuren.filter(func(g): return g.tot and g != L).map(func(g): return g.marke) if H.karte else []
				print("ANGRIFF %s/%s St.%d: kaempft %s | flieht %s | %s, tot %s, Leben %d" % [o, m, st, kaempft, flieht, "Sieg" if sieg else "Niederlage", tot, Spiel.hp])
				if not sieg: await w(5); H._raeume(); await w(1); continue
				if sieg:
					pruef(not H.karte.kampf.aktiv, "Kampf zu Ende")
					pruef(not "milo" in tot, "Milo lebt")
					if o in ["alex", "kuppel"] and not m.begins_with("drohne"):
						pruef(Spiel.wut.has(o), "Ort ist wuetend")
						for q in tot:
							if Daten.QUEST_PERSON.values().has(q): pruef(Spiel.f(q + "_tot"), "Person vermerkt " + q)
					H.karte._faerbe_dinge(); H.reise_an(o); await w(.3)
					for q in tot: pruef(_figur(q) == null, "bleibt tot: " + q)
				await w(1.6)
	# Beruhigung nach einem Tag ohne Tote
	start(); Spiel.wut = {"alex": {"seit": 100, "tote": 0}}; Spiel.stunden = 80; H.reise_an("alex"); await w(.4)
	pruef(not Spiel.wut.has("alex") and not _figur("bolle").feindlich, "Alex beruhigt sich")
	start(); Spiel.wut = {"alex": {"seit": 100, "tote": 1}}; Spiel.stunden = 20; H.reise_an("alex"); await w(.4); pruef(_figur("bolle").feindlich and _figur("linh").angst, "Alex bleibt boese")
	# Boot als Fluchtweg
	await w(4); H._raeume(); start(); H.reise_an("alex"); await w(.4); var L: Figur = H.karte.strippe; H.karte.kampf.schnell = true; H.karte.kampf.provoziere(_figur("bolle")); await w(.2)
	var t := 0.0
	while H.karte.kampf.am_zug != L and t < 9: await w(.1); t += .1
	while H.karte.kampf.beschaeftigt: await w(.1)
	L.zelle = H.karte.marken["exit"]; H.karte.kampf.lege_ab(); await w(.2); pruef(H.fenster is Seekarte and not H.karte.kampf.aktiv, "Flucht mit dem Boot"); H.schliesse()

func nach(o: String) -> void:
	await H.reise(o); await w(.6)
	pruef(H.karte != null and H.karte.ort == o, "Reise nach " + o)

func enden() -> void:
	# Weg 1: Netzlaeufer, langsam, alles geloest
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["reden", "hacken"], "taktgefuehl")
	H.reise_an("alex"); await w(.6)
	await reden("bolle", ["Waffe", "Danke"])
	await reden("hatice", ["Kann niemand", "Woher kommt", "Ich finde", "Bis bald"])
	await reden("stulle", ["Ich sehe", "Ich finde"])
	H.karte._benutzt("leck"); await w(.1); pruef(Spiel.quest("stromdieb") == 2, "Spur gefunden")
	await reden("milo", ["Ich verrate nichts", "Strippenehre"])
	await reden("stulle", ["Dein Generator", "Kein Wort"]); pruef(Spiel.f("dieb_geloest"), "Dieb geloest")
	await reden("krause", ["Sie lassen", "Morgenrot"])
	await reden("zange", ["Könntest du", "Ich bringe", "Abgemacht"])
	await reden("linh", ["Sonnenlicht", "Also langsam"])
	await reden("kira", ["Dann komm mit", "Los geht"]); await w(.2); pruef(H.karte.kira != null, "Kira dabei")
	await nach("kuppel")
	await reden("edda", ["Welche Drohnen", "Ich kümmere"]); pruef(Spiel.quest("kuppel") == 1, "Kuppelauftrag")
	await reden("regler", ["Die Drohnen", "Gute Nacht"]); pruef(Spiel.quest("kuppel") == 9, "Kuppel frei")
	await reden("edda", ["Eins"]); pruef(Spiel.hat("folie"), "Folie von Edda")
	await nach("quadriga"); H.karte.figuren.filter(func(f): return f.id == "krabbe").map(func(f): f.feindlich = false)
	H.karte._benutzt("folie"); await w(.1); pruef(H.fenster is Beutefenster, "Beute"); H.fenster.alles(); await w(.1); pruef(Spiel.hat("folie", 3), "Drei Rollen")
	await nach("teufelsberg")
	await reden("horcher", ["Was ist der Schirm", "Du hast uns", "Ich warne"]); pruef(Spiel.hat("protokoll"), "Protokoll")
	H.karte._benutzt("mast")
	await nach("oberbaum")
	await reden("wache", ["Dein Visier", "Nicht streicheln"]); pruef(Spiel.f("bruecke_frei"), "Bruecke frei")
	await reden("vesna", ["Ich will", "Bei null", "Da steht nur"]); pruef(Spiel.f("vesna_freund"), "Buendnis")
	await reden("juno", ["Du bist frei", "Geh nach Hause"]); pruef(Spiel.f("juno_heim"), "Juno heim")
	await nach("alex")
	await reden("zange", ["drei Rollen", "Du bist ein"]); pruef(Spiel.f("dach_dicht"), "Dach dicht")
	await reden("hatice", ["Der Himmel geht auf", "Hier, das Protokoll", "Ich kümmere"]); pruef(Spiel.f("evakuiert"), "Evakuiert")
	pruef(Spiel.speichern(H.karte.strippe.zelle), "Speichern"); var x := Spiel.xp; Spiel.xp = 0; Spiel.laden(); pruef(Spiel.xp == x, "Laden")
	await nach("teufelsberg")
	print("Stufe ", Spiel.stufe, " Stunden ", Spiel.stunden, " Watt ", Spiel.geld)
	await reden("horcher", ["Reden wir", "Wir öffnen", "Ja. Tausend"]); await w(3); await ende("langsam")
	start(); H.reise_an("teufelsberg"); await w(.5); Spiel.flaggen["losung"] = true; H.karte.aktualisiere_feinde()
	await reden("horcher", ["Was ist der Schirm", "Reden wir", "Schalte den", "Ja. Schalte"]); await w(3); await ende("auf")
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["mechanik", "reden"], "feinmech"); Spiel.gib("spule"); Spiel.flaggen["losung"] = true
	H.reise_an("teufelsberg"); await w(.5)
	await reden("horcher", ["Was ist der Schirm", "Reden wir", "Wir halten", "Ja. Der Himmel"]); await w(3); await ende("zu")
	start(); H.reise_an("alex"); await w(.5); Spiel.stunden = 5
	await H.reise("teufelsberg"); await w(4); await ende("spaet")
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 8, "stimme": 6}, ["hacken", "reden"], "feinmech"); Spiel.flaggen["horcher_tot"] = true; Spiel.flaggen["juno_heim"] = true; Spiel.tote = {"teufelsberg": ["horcher"]}
	H.reise_an("teufelsberg"); await w(.5); await reden("pult", ["Langsam", "Tausend"]); await w(3); await ende("pult")

func ende(t: String) -> void:
	pruef(H.fenster is Schlussbilder, "Schluss " + t); if not (H.fenster is Schlussbilder): return
	print("ENDE ", t, ": ", H.fenster.bilder.size(), " Bilder")
	for i in 12:
		if H.fenster is Schlussbilder: H.fenster.weiter()
		await w(.1)
	await w(4); pruef(H.fenster is Titel, "zurueck zum Titel nach " + t)

func bilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	await w(3); await foto("titel")
	H.erstelle(); await w(.3); H.fenster._vor({"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, ["schiessen", "nahkampf"], "windleser"); await w(.3); await foto("erstellung")
	start(); H.starte_neu(); await w(3); await foto("vorspann")
	H.reise_an("alex"); await w(1.2); await foto("alex")
	_setze("hatice", Vector2i(1, 2)); H.karte.zeige_alles = true
	await w(2.0); await foto("namen"); H.karte.zeige_alles = false
	await reden("hatice", ["Kann niemand"]); await w(2.5); await foto("dialog"); H.schliesse()
	Spiel.gib("nagler"); Spiel.gib("naegel", 40); Spiel.gib("kette"); Spiel.gib("tran", 2); Spiel.gib("folie", 2); Spiel.ausruesten("nagler"); H.karte.kleide_an()
	H.oeffne(Tasche.neu(H)); await w(.3); await foto("tasche"); Spiel.punkte = 9; Spiel.talent_offen = 1; H.oeffne(Bogen.neu(H)); await w(.3); await foto("bogen")
	H.seekarte(); await w(.2); H.fenster._waehle("oberbaum"); await w(.3); await foto("stadtplan"); H.schliesse()
	Spiel.flaggen["begleiter"] = true; H.reise_an("kuppel"); await w(.5); _setze("edda", Vector2i(1, 2)); await w(2); await foto("kuppel"); Spiel.quests["kuppel"] = 1
	for o in [["quadriga", "krabbe1", "", "normal"], ["oberbaum", "vesna", "haie", "normal"], ["teufelsberg", "drohne2", "", "hacken"]]:
		Spiel.hp = Spiel.max_hp(); if o[0] == "oberbaum": Spiel.flaggen["bruecke_frei"] = true
		H.reise_an(o[0]); await w(.3); _setze(o[1], Vector2i(4, 0)); var L: Figur = H.karte.strippe
		H.karte.kampf.beginne(o[2]); var t := 0.0
		while H.karte.kampf.aktiv and H.karte.kampf.am_zug != L and t < 25: await w(.2); t += .2
		H.karte.kampf.art = o[3]; H.hud.frisch(); await w(2.4); await foto(o[0])
		if H.karte.kampf.aktiv:
			for f in H.karte.kampf.reihe:
				if f.feindlich and not f.tot and H.karte.kampf.warum_nicht(f) == "": H.karte.kampf.greife_an(f); break
			await w(.12); await foto(o[0] + "_angriff")
	Spiel.flaggen["evakuiert"] = true; Spiel.flaggen["dach_dicht"] = true; H.schluss("auf"); await w(8); await foto("ende1"); H.fenster.weiter(); await w(7); await foto("ende2")

func _setze(m: String, d: Vector2i) -> void:
	var L: Figur = H.karte.strippe; L.zelle = H.karte.freie_zelle(H.karte.marken[m] + d); L.position = H.karte.mitte(L.zelle); H.karte.kamera.position = H.karte._begrenzt(L.position); H.karte.kamera.reset_smoothing()
	if H.karte.kira: H.karte.kira.zelle = H.karte.freie_zelle(L.zelle + Vector2i(1, 1)); H.karte.kira.position = H.karte.mitte(H.karte.kira.zelle)
