extends Node
## Spielt das Spiel automatisch durch. Aufruf: godot res://test/bot.tscn -- <modus>
var H: Node
var modus := "bilder"
var n := 0
var fehler := 0

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 0: modus = a[0]
	if not modus in ["bilder", "mars", "schau", "weltbilder", "tokiobilder", "taktikbilder", "reisebilder", "umlandbilder", "spreebilder", "nachtbilder", "stadt", "tod", "film", "waffenbilder", "talentbilder"]: Engine.time_scale = 8.0; Strippenbild.blind = true
	H = load("res://szenen/haupt.tscn").instantiate(); add_child(H)
	await w(.6); H.ruhige_fluege = true
	if modus == "bilder": await bilder()
	elif modus == "mars": await mars()
	elif modus == "kampf": await kaempfe()
	elif modus == "angriff": await angriffe()
	elif modus == "schau": await schau()
	elif modus == "tod": await tod()
	elif modus == "film": await film()
	elif modus == "stadt": await stadt()
	elif modus == "alexplatz": await alexplatz()
	elif modus in ["talente", "talentbilder"]: await talente()
	elif modus in ["waffen", "waffenbilder"]: await waffen()
	elif modus == "messen": await messen()
	elif modus == "bandenkampf": await bandenkampf()
	elif modus in ["umland", "umlandbilder", "tokio", "tokiobilder", "taktik", "taktikbilder", "pfuetzen", "reisen", "reisebilder", "welt", "weltkampf", "weltbilder", "zufall", "gruendlich", "spree", "spreebilder", "flucht", "nacht", "nachtkampf", "nachtfall", "tode", "akte", "bosse", "hausende", "aktbilder", "suchen", "suchbilder", "mut", "tracht", "nachtbilder", "tokioplatz", "altstand", "platz", "umzug"]: await call(modus)
	else: await enden()
	print("BOT fertig, Fehler: ", fehler); get_tree().quit(fehler)

func w(s: float) -> void: await get_tree().create_timer(s).timeout
func foto(t: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	n += 1; get_viewport().get_texture().get_image().save_jpg("/tmp/bilder/%02d_%s.jpg" % [n, t], .88)
func pruef(b: bool, t: String) -> void:
	if not b: fehler += 1; print("FEHLER: ", t)

func start(attr := {"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, spez := ["schiessen", "nahkampf"], tal := "windleser") -> void:
	Spiel.attr = attr.duplicate(); Spiel.rufname = "Jonne"; Spiel.neu(); Handel.lager.clear()
	for s in spez: Spiel.bonus[s] = 20
	Spiel.talente = [tal]; Spiel.hp = Spiel.max_hp(); Spiel.flaggen["angesteckt"] = true; Spiel.flaggen["ada_brief"] = true # das Rauschen hat einen eigenen Test

func reden(id: String, wahl: Array) -> void:
	var f: Figur = null
	for g in H.karte.figuren:
		if g.id == id or g.marke == id: f = g
	if f:
		var L: Figur = H.karte.strippe; L.weg.clear()
		if H.karte.stadt: L.zelle = H.karte.freie_zelle(f.zelle); L.position = H.karte.mitte(L.zelle); await get_tree().process_frame
		H.karte.sprich_an(f)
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
	return is_instance_valid(L) and not L.tot

func kaempfe() -> void:
	for fall in [["quadriga", "", 1, ["nagler"], "krabbe1"], ["kuppel", "", 2, ["nagler", "kette"], "drohne1"], ["oberbaum", "duell", 3, ["axt", "kette"], "vesna"], ["oberbaum", "haie", 4, ["harpune", "kette"], "vesna"], ["teufelsberg", "", 4, ["harpune", "kette"], "drohne3"], ["teufelsberg", "horcher", 5, ["harpune", "taucher"], "horcher"]]:
		var siege := 0; var rest := 0
		for i in 6:
			start()
			Spiel.stufe = fall[2]; Spiel.bonus.schiessen += 14 * (fall[2] - 1); Spiel.bonus.nahkampf += 6 * (fall[2] - 1); Spiel.hp = Spiel.max_hp()
			for g in fall[3]: Spiel.gib(g, 1, true); Spiel.ausruesten(g)
			Spiel.gib("naegel", 60, true); Spiel.gib("bolzen", 30, true); Spiel.gib("tran", 2, true); Spiel.gib("tang", 3, true)
			if fall[0] != "quadriga": Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]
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
			H._raeume(); await w(5.5); H._raeume()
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
## Aufruf: angriff [Teil von Teilen], etwa "angriff 0 6", sonst dauert es eine halbe Stunde
func angriffe() -> void:
	var arg := OS.get_cmdline_user_args(); var nr := -1; var teile := int(arg[2]) if arg.size() > 2 else 1; var teil := int(arg[1]) if arg.size() > 1 else 0
	for o: String in Karte.BESETZUNG:
		for m: String in Karte.BESETZUNG[o]:
			nr += 1; if nr % teile != teil: continue
			if m in ["frau2", "mann2", "krabbe2", "krabbe3", "krabbe4", "drohne2", "drohne3", "hai1"]: continue
			for st in [1, 5]:
				start(); Spiel.stufe = st; Spiel.hp = Spiel.max_hp(); Spiel.gib("harpune" if st == 5 else "nagler", 1, true); Spiel.gib("bolzen", 40, true); Spiel.gib("naegel", 60, true); Spiel.gib("kette", 1, true); Spiel.gib("tran", 6, true)
				Spiel.ausruesten("harpune" if st == 5 else "nagler"); Spiel.ausruesten("kette"); Spiel.bonus.schiessen += 14 * (st - 1); Spiel.flaggen["losung"] = true; Spiel.flaggen["bruecke_frei"] = true
				Spiel.quests = {"juno": 1, "dach": 1, "stromdieb": 1, "warnung": 1}; if Daten.in_welt(o) or o == "see" or o == "hausstille": continue # die Staedte prueft bandenkampf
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
					if o in ["alex", "kuppel"] and not m.begins_with("drohne") and Daten.FIGUREN.get(Karte.BESETZUNG[o].get(m, m), {}).get("grp", "") == o:
						pruef(Spiel.wut.has(o), "Ort ist wuetend")
						for q in tot:
							if Daten.QUEST_PERSON.values().has(q): pruef(Spiel.f(q + "_tot"), "Person vermerkt " + q)
					H.karte._faerbe_dinge(); H.reise_an(o); await w(.3)
					for q in tot: pruef(_figur(q) == null or _figur(q).tot, "bleibt tot: " + q)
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
	L.zelle = H.karte.marken["exit"]; H.karte.kampf.lege_ab(); await w(.2); pruef(is_instance_valid(H.fahrt) and not H.karte.kampf.aktiv, "Flucht mit dem Boot"); H.an_land()

func nach(o: String) -> void:
	await H.reise(o); await w(.6)
	pruef(H.karte != null and H.karte.ort == o, "Reise nach " + o)

func enden() -> void:
	# Weg 1: Netzlaeufer, langsam, alles geloest
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["reden", "hacken"], "taktgefuehl")
	H.reise_an("alex"); await w(.6)
	await reden("bolle", ["Waffe", "Danke"])
	await reden("hatice", ["Wo bin ich", "Vom Mars", "meine Crew", "Dann brauche", "Kann niemand", "Woher kommt", "Ich finde", "Bis morgen"])
	await reden("stulle", ["Ich sehe", "Ich finde"])
	H.karte._benutzt("leck"); await w(.1); pruef(Spiel.quest("stromdieb") == 2, "Spur gefunden")
	await reden("milo", ["Ich verrate nichts", "Marsehrenwort"])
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
	start(); H.reise_an("teufelsberg"); await w(.5); Spiel.flaggen["losung"] = true; Spiel.flaggen["evakuiert"] = true; H.karte.aktualisiere_feinde()
	await reden("horcher", ["Was ist der Schirm", "Reden wir", "Schalte den", "Ja. Schalte"]); await w(3); await ende("auf")
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["mechanik", "reden"], "feinmech"); Spiel.gib("spule"); Spiel.flaggen["losung"] = true; Spiel.flaggen["evakuiert"] = true
	H.reise_an("teufelsberg"); await w(.5)
	await reden("horcher", ["Was ist der Schirm", "Reden wir", "Wir halten", "Ja. Der Himmel"]); await w(3); await ende("zu")
	start(); H.reise_an("alex"); await w(.5); Spiel.stunden = 5
	await H.reise("teufelsberg"); await w(4); await ende("spaet")
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 8, "stimme": 6}, ["hacken", "reden"], "feinmech"); Spiel.flaggen["horcher_tot"] = true; Spiel.flaggen["juno_heim"] = true; Spiel.tote = {"teufelsberg": ["horcher"]}
	H.reise_an("teufelsberg"); await w(.5); await reden("pult", ["Langsam", "Tausend"]); await w(3); await ende("pult")

func ende(t: String) -> void:
	if H.fenster is Dialogfenster and H.fenster.id == "chor": # am Hebel steht jetzt jemand
		await _antwort(["umsehen", "aushalten", "abnehmen"]); await w(2.0)
		if H.fenster is Dialogfenster and H.fenster.id == "stuhl": await _antwort(["ohne jemanden", "Mittwoch"])
		await _warte_auf(func(): return H.fenster is Schlussbilder, "Schluss nach Chor " + t); await w(1.5)
	pruef(H.fenster is Schlussbilder, "Schluss " + t); if not (H.fenster is Schlussbilder): return
	print("ENDE ", t, ": ", H.fenster.bilder.size(), " Bilder")
	for i in 12:
		if H.fenster is Schlussbilder: H.fenster.weiter()
		await w(.1)
	await w(4); pruef((H.fenster is Weltkarte or H.fenster is Schlussbilder) and Spiel.kapitel == 2 and Spiel.f("berlin_zu" if t == "zu" else "berlin_offen"), "In die Welt nach " + t)

func bilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	await w(3); await foto("titel")
	H.erstelle(); await w(1.0); pruef(H.fenster is Spiegel, "Figuren-Builder"); await foto("spiegel"); H.fenster._wuerfle(); await w(.5); var au: Dictionary = H.fenster.a.duplicate(true); Spiel.aussehen = au; H.werte(); await w(.5); pruef(H.fenster is Erstellung, "Werte"); H.fenster._vor({"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, ["schiessen", "nahkampf"], "windleser"); await w(.3); await foto("erstellung")
	start(); H.starte_neu(); await w(3); await foto("vorspann")
	H.reise_an("alex"); await w(1.2); await foto("alex")
	_setze("hatice", Vector2i(1, 2)); H.karte.zeige_alles = true
	await w(2.0); await foto("namen"); H.karte.zeige_alles = false
	await reden("hatice", ["Nein. Ich", "Kann niemand"]); await w(2.5); await foto("dialog"); H.schliesse()
	Spiel.gib("nagler"); Spiel.gib("naegel", 40); Spiel.gib("kette"); Spiel.gib("tran", 2); Spiel.gib("folie", 2); Spiel.ausruesten("nagler"); H.karte.kleide_an()
	H.oeffne(Tasche.neu(H)); await w(.3); await foto("tasche"); Spiel.punkte = 9; Spiel.talent_offen = 1; H.oeffne(Bogen.neu(H)); await w(.3); await foto("bogen")
	H.fahre(); await w(.2); H.fahrt._waehle("oberbaum"); await w(.3); await foto("reisekarte"); H.an_land()
	Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]; H.reise_an("kuppel"); await w(.5); _setze("edda", Vector2i(1, 2)); await w(2); await foto("kuppel"); Spiel.quests["kuppel"] = 1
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

# --- Kapitel 2 -------------------------------------------------------------------------
const KOPF := {"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}
const FAUST := {"kraft": 6, "flink": 7, "auge": 7, "kopf": 2, "stimme": 3}

func welt_start(attr: Dictionary, spez: Array, tal: String, extra := {}) -> void:
	start(attr, spez, tal); Spiel.kapitel = 2; Spiel.flaggen["berlin_offen"] = true; Spiel.flaggen["kira_getroffen"] = true
	Spiel.gib_xp(1050); Spiel.geld = 260; Spiel.quests["schirm"] = 1
	for k in {"nagler": 1, "harpune": 1, "naegel": 80, "bolzen": 30, "kette": 1, "tang": 4, "tran": 4}: Spiel.gib(k, {"nagler": 1, "harpune": 1, "naegel": 80, "bolzen": 30, "kette": 1, "tang": 4, "tran": 4}[k], true)
	for k in extra: Spiel.bonus[k] = extra[k]
	Spiel.ruestung = "kette"; Spiel.hp = Spiel.max_hp()

## [Stadt, Art, Schritte]. Schritt: [Person oder Ding, Antworten] oder "kiste:x" oder "geld:n"
const WEGE_WELT := [
	["newyork", "streik", [["maeve", ["Verrückt", "Woher weiß", "Ich halte"]], "kiste:kiste_akte", ["maeve", ["Kassenbuch", "Wenn ich", "Bis später"]]], true],
	["newyork", "hack", [["tafel", ["Den Kurs", "Gern"]], ["maeve", ["Falls es", "Danke"]]], true],
	["newyork", "kauf", ["geld:400", ["sterling", ["Dreihundert Watt", "Besten"]]], false],
	["newyork", "rede", [["sterling", ["Niemandem", "Wenn ich", "Viel"]]], false],
	["london", "pumpe", [["imogen", ["Warum nicht", "Und wenn die", "Ich kümmere"]], ["pip", ["Sie haben", "Ohne Pumpe", "Stundenlang"]], ["pumpe", ["Die neue", "Imogen"]], ["imogen", ["Die Pumpe läuft", "Falls der", "Gut"]]], true],
	["london", "leute", [["imogen", ["Verstehe"]], ["pip", ["Ihre dreihundert", "Ein König", "Sehr"]], ["imogen", ["Pip lässt", "Danke"]]], true],
	["paris", "brot", [["odile", ["Ich ziehe"]], ["bastien", ["Hier fehlen", "Von mir", "Ich sehe"]], ["ofen", ["Den Zünder", "Bastien"]], ["bastien", ["Der Ofen", "Ich weiß"]], ["odile", ["Einen Grund", "Ich habe Ihnen", "Und der", "Guten"]]], true],
	["paris", "verrat", [["bastien", ["Hier fehlen", "Ich muss"]], ["odile", ["Ich muss in", "Bastien der", "Ich schaue"]]], false],
	["paris", "hack", [["aufzug", ["Die Sperre", "Wieder"]], ["bastien", ["Vielleicht", "Genial"]]], true],
	["istanbul", "brief", [["teemann", ["Was ist", "Hat ihnen", "Ich bringe"]], ["cemal", ["Ich brauche", "Lies das", "Vielleicht", "Pünktlich"]], ["defne", ["Ich bräuchte", "Ich bin schon"]], ["schloss", ["Beide", "Also"]]], true],
	["istanbul", "spiel", [["cemal", ["Ich brauche", "Eine Partie", "Gutes"]], "geld:150", ["defne", ["Ich brauche", "Hundertzwanzig", "Viel"]], ["schloss", ["Beide", "Also"]], ["teemann", ["Dann erzähl", "Danke"]]], true],
	["kairo", "fragen", [["samira", ["Ich suche", "Ich sehe"]], ["grube", ["Das Zahnrad", "Mitnehmen"]], ["samira", ["Ich habe die", "Dann rede"]], ["sphinx", ["Frag", "Die Sonne", "Wissen", "Für die"]], ["samira", ["Es könnte", "Danke"]]], true],
	["kairo", "bombe", ["geld:150", ["yunus", ["Verkaufst", "Hier", "Aha"]], ["eingang", ["Den Sprengsatz", "Hoffentlich"]]], false],
	["dubai", "wahrheit", [["kapseln", ["Genau", "Karim"]], ["karim", ["Ich muss", "Haben Sie", "Karim", "Es macht", "Du bist"]]], true],
	["dubai", "ventil", [["ventil", ["Die Pagenbots", "Und jetzt", "Das Rad", "Umdrehen", "Danke"]], ["noura", ["Geht hinein", "Guten"]]], true],
	["mumbai", "dosen", [["anaya", ["Ich suche", "Ich stelle", "Keine"]], ["dabba", ["Alle drei", "Losgehen"]], ["meera", ["schwere", "Entschuldigung", "leichte", "Guten"]], ["ismail", ["schwere", "Gern"]], ["rao", ["Ihr Mittag", "warme", "Das gebe"]], ["anaya", ["Alle drei", "Kannst du", "Unglaublich"]]], true],
	["mumbai", "kasten", [["kasten", ["Die Leitung", "Schrank"]], ["anaya", ["Vielleicht", "Unglaublich"]]], true],
	["shanghai", "vertrag", [["wei", ["Ich muss", "Mich"]], "kiste:kiste_b", ["shen", ["Ich muss", "Was halten", "Die Notlage", "Danke"]]], true],
	["shanghai", "server", [["server", ["Alle Schulden", "Stecker"]], ["wei", ["Vielleicht", "Höchste"]]], true],
	["shanghai", "verrat", [["shen", ["Ich muss", "Ich unterschreibe", "Nach"]]], false],
	["tokio", "band", [["haruto", ["Was ist", "Kann man", "Ich bin"]], "kiste:kiste_a", ["zehn", ["Ich muss", "Ich komme"]], ["automat", ["Eine alte", "Sehr"]], ["zehn", ["Ich habe ihre", "Nichts", "Als"]]], true],
	["tokio", "schrein", [["automat", ["Du siehst", "Bis"]], ["schrein", ["Das Tonband", "Das Gerät"]]], true],
	["rio", "bass", [["luana", ["Was fehlt", "Ich rede"]], ["onca", ["Was ist", "Ich sehe"]], ["boxen", ["Die Spule", "Mit"]], ["onca", ["Dein Bass", "Dann sag", "Laut"]], ["luana", ["Hier ist", "Ich schaukle"]], ["gondel", ["Einsteigen", "Wieder"]]], true],
	["rio", "spleiss", [["motor", ["Aus einem", "Zur"]], ["gondel", ["Einsteigen", "Wieder"]], ["luana", ["Vielleicht", "Bis"]]], true],
]

func _schritte(l: Array) -> void:
	for s in l:
		if s is String:
			if s.begins_with("geh:"): await geh(s.get_slice(":", 1)); continue
			if s.begins_with("flieg:"): H.reise_an(s.get_slice(":", 1)); await w(.4); continue
			if s.begins_with("gib:"): Spiel.gib(s.get_slice(":", 1), 1, true); continue
			if s.begins_with("talent:"): Spiel.talente.append(s.get_slice(":", 1)); continue
			if s.begins_with("ist:"): pruef(Spiel.pruefe([s.substr(4)]), "Zustand " + s); continue
			if s.begins_with("geld:"): Spiel.geld = maxi(Spiel.geld, int(s.get_slice(":", 1))); continue
			var m: String = s.get_slice(":", 1); Spiel.flaggen["_ruhe"] = true
			var L: Figur = H.karte.strippe
			for g in H.karte.figuren: if Daten.FEINDGRUPPEN.has(H.karte.gruppe(g)): g.angst = true
			L.weg.clear(); H.karte._benutzt(m); await w(.1)
			pruef(H.fenster is Beutefenster, "Kiste offen: %s/%s" % [H.karte.ort, m])
			if H.fenster is Beutefenster: H.fenster.alles(); await w(.1)
			H.schliesse()
			for g in H.karte.figuren: if Daten.FEINDGRUPPEN.has(H.karte.gruppe(g)): g.angst = false
		else: await reden(s[0], s[1])
		await w(.15)

func geh(v: String) -> void:
	if Stadtbild.da(Daten.heimat(H.karte.ort)) and not H.karte.marken.has("zum_" + v): return
	var h := Daten.heimat(H.karte.ort); H.karte._benutzt("zum_" + v); await w(1.2); var hin := h if v == "haupt" else h + "_" + v; var t := 0.0
	while (H.karte == null or H.karte.ort != hin) and t < 40: await w(.4); t += .4
	await w(.4)
	pruef(H.karte != null and H.karte.ort == (h if v == "haupt" else h + "_" + v), "Weg nach " + v)

const WEGE_TOKIO := [
	["wahrheit+rat+roboter", [["haruto", ["Was ist", "Kann man", "Ich bin"]], ["zehn", ["Ich muss", "Ich komme"]], ["emi", ["Wer klaut", "Was sagt", "Das klingt"]], "geh:markt", ["goro", ["Eine Suppe", "Danke"]], ["hisa", ["Womit", "Dann frage"]], ["kessel", ["Ein Handtuch", "Das Handtuch"]], ["okabe", ["Ich schlafe"]], ["buero", ["Das Zahlenschloss", "Die Zelle", "Die Decke"]], ["jun", ["Was ist", "Das ist kein", "Ich frage"]], ["kern", ["Willst du", "Dann bleib", "Er wird"]], ["jun", ["Danke"]], ["hisa", ["Auf deinen", "Ich habe eine Not", "Er wird"]], ["nozomi", ["Darf ich", "(Singen", "Unter Kabeln"]], "geh:ring", ["michiko", ["Was ist", "Was fehlt", "Ich kümmere"]], ["weiche", ["Das Gestänge", "Freie"]], ["sato", ["Kann ich", "Ich sehe"]], ["liegen", ["Die Kanüle", "Langsam"]], ["sato", ["Emi zählt", "Von mir", "Bis"]], ["rika", ["Sie sind", "Was ist", "Du warst", "Er wartet", "Vielleicht"]], ["grab", ["Das Namensschild", "(Einstecken"]], ["kenta", ["Du willst", "Haruto am", "Lauf"]], ["michiko", ["Diese acht", "Es sind", "Jawohl"]], ["michiko", ["Okabes", "Dann führt", "Schönste"]], "geh:haupt", ["kenta", ["Fang"]], ["haruto", ["Acht Akkus", "(Sich", "Er hat"]], ["emi", ["Gewöhn"]], ["zehn", ["Ich habe sie", "Sie hat", "Weil sie", "Immer"]], "geh:ring", ["zehn", ["Schöne", "Dafür"]], ["rika", ["Ich habe es Zehn", "Er ist zu", "Gute"]], "geh:haupt", "ist:tk_rat", "ist:tk_robos_wach", "ist:quest:tk_meister:9", "ist:quest:tk_spiel:9", "ist:quest:tk_bad:9", "ist:ruf:60"]],
	["zug+rika+spende", [["zehn", ["Ich muss", "Ich komme"]], ["emi", ["Wer klaut", "Einer", "Ich finde"]], "geh:ring", ["michiko", ["Was ist", "Was fehlt", "Ich kümmere"]], ["sato", ["Ich huste"]], ["sato", ["Emi zählt", "Stehlen", "(Gehen"]], ["rika", ["Ich gehe"]], "geh:markt", ["buero", ["Warten, bis", "Die Zelle", "Die Decke"]], ["goro", ["Eine Suppe", "Danke"]], ["goro", ["Hast du Fett", "Du wirst"]], ["nozomi", ["Kannst du", "Es ist für", "Versprochen"]], "geh:ring", ["weiche", ["Goros", "Danke"]], ["michiko", ["Ein Akku", "Die Weiche", "(Zurück", "Pünktlich"]], ["rika", ["Etwas Schrift", "Nimm du", "Lass ihm"]], ["rika", ["Bin schon"]], "geh:haupt", ["emi", ["Es ist Dr", "Leg"]], ["zehn", ["Hör mal", "Du hast"]], "ist:quest:tk_ring:9", "ist:quest:tk_miete:9", "ist:tk_rika", "ist:tokio_bereit"]],
	["verrat", [["haruto", ["Was ist", "Man könnte", "Ich suche"]], ["emi", ["Was sagt", "Und die Filter", "Ich finde"]], "geh:ring", ["sato", ["Ich huste"]], ["sato", ["Emi zählt", "Von mir", "Bis"]], ["grab", ["Alles"]], "geh:markt", ["okabe", ["Ich schlafe"]], ["okabe", ["Ihr Filterdieb", "Ja. Dr", "Nein"]], ["buero", ["Das Zahlen", "Nur das"]], ["okabe", ["Vierzehn", "Zweihundert Watt, und es", "(Gehen"]], ["kessel", ["Ein Handtuch", "Alle acht", "Schnell"]], ["kern", ["Willst", "Haruto vermisst", "Ja", "(Einst"]], ["kern", ["(Weiter"]], ["jun", ["Tut"]], ["hisa", ["Es wird"]], "geh:ring", ["liegen", ["(Gehen"]], ["michiko", ["Was ist", "Was fehlt", "Ich kümm"]], ["michiko", ["Diese acht", "Nein. Fahren", "Jetzt"]], "geh:haupt", ["emi", ["(Gehen"]], ["haruto", ["Sieben", "(Nichts"]], ["zehn", ["Ich muss", "(Die Wart", "Ich sage"]], "ist:!ruf:-20", "ist:tk_robo_opfer"]],
]

## Umland: [Stadt, Name, Schritte, Tat]
const WEGE_UMLAND := [
	["newyork", "turm", ["geh:coney", ["dot", ["Was macht der Mann", "Ich rede"]], ["ezra", ["Hier wohnen", "Es muss", "Ich sehe"]], ["traeger", ["Unter der Farbe", "Das wird"]], ["dot", ["Die Leute mit", "Was zahlt", "Sie soll"]], "geh:haupt", ["maeve", ["Vance hat", "Reihe 34", "Ich sage"]], "geh:coney", ["dot", ["Warum spielt", "Welchen", "Ich halte"]], ["hebel", ["Eine Runde", "Mit weichen"]], "gib:walze", ["orgel", ["Die Messing", "(Weiter"]], "kiste:kiste_a", "ist:hat:buch_ny:1", "ist:quest:ny_orgel:9"], "ny_turm"],
	["newyork", "abriss", ["geh:coney", ["dot", ["Was macht der", "Und was", "Sechshundert", "Bist du", "(Den Hut"]], ["dot", ["Nimm es"]]], "ny_abriss"],
	["newyork", "kippt", ["geh:coney", ["dot", ["Was macht der", "Und was", "Niemand hat", "Ich sage es"]], ["ezra", ["Hier wohnen", "Lassen Sie", "Tun Sie", "(Nichts"]], ["dot", ["Nein, es"]]], "ny_kippt"],
	["london", "takt+schach", ["geh:sperrwerk", ["marsh", ["Was passiert", "Warum tun", "Ich sehe"]], ["tor6", ["Den Schlüssel", "Erst mit"]], ["marsh", ["Das Getriebe", "Zwölf Minuten"]], "geh:haupt", ["imogen", ["Verstehe"]], ["imogen", ["Ihre Uhr", "Das Sperrwerk", "Oder Sie", "Danke, Imogen"]], "geh:sperrwerk", ["tor6", ["An die Turmuhr", "(Zurück"]], ["marsh", ["Spielen Sie", "Was wäre", "Springer"]], "kiste:kiste_a", "ist:hat:walze:1", "flieg:kairo", "geh:alexandria", ["idris", ["(Von der"]], ["idris", ["Ich soll etwas", "Was antwortest", "Läufer"]], "flieg:london", "geh:sperrwerk", ["marsh", ["Läufer", "Rote", "Dass Sie in drei", "Rufen", "Das reicht"]], "ist:quest:ld_schach:9"], "ld_takt"],
	["london", "tube", ["geh:sperrwerk", ["fenn", ["Was wird", "Ihr könntet", "Ich kümmere"]], "geh:haupt", ["pip", ["Ich gehe"]], ["pip", ["Hätten Sie", "Nichts. Sie", "Ich richte"]], "geh:sperrwerk", ["fenn", ["Reden wir", "Ihr könntet", "Marlow", "Es tut"]], ["tor6", ["Den Schlüssel", "Entscheiden", "Schließen. Das", "(Das Rad"]], ["fenn", ["Pass auf"]]], "ld_umzug"],
	["london", "flut", ["geh:sperrwerk", ["tor6", ["Den Schlüssel", "Entscheiden", "Schließen. Sofort", "(Wegsehen"]], ["fenn", ["(Gehen"]]], "ld_flut"],
	["paris", "strahl+samen", [["aufzug", ["Die Sperre", "Wieder"]], "geh:spiegel", ["solange", ["Woher", "In Paris", "Wie viel", "Vormittags", "Das wundert"]], ["vitrine", ["Den Riegel", "Einstecken"]], ["graf", ["Hoheit ver"]], ["graf", ["Ich habe Ihren", "(Ihm den", "Um drei Uhr, Graf"]], "kiste:kiste_b", ["spiegel", ["Nachmittags", "Zwei Rollen", "(Auch die"]], ["solange", ["Was wächst", "Soll ich", "Ich niese"]], "flieg:kairo", ["samira", ["Ich passe"]], ["samira", ["Saatgut", "Es ist einfacher", "Gutes"]], "flieg:rio", "geh:wald", ["setzlinge", ["Das Tütchen", "Solange wird"]], "ist:quest:ps_samen:9", "flieg:paris", "geh:spiegel", ["solange", ["Die Tütchen", "(Die beste"]]], "ps_strahl"],
	["paris", "licht", ["geh:spiegel", ["solange", ["Ich passe"]], "geh:haupt", ["odile", ["Ich ziehe"]], ["odile", ["In Versailles", "Ich sehe, was"]], "geh:spiegel", ["spiegel", ["Abschrauben", "Es war"]], ["solange", ["Was ist", "Ich finde"]]], "ps_licht"],
	["istanbul", "katzen", ["geh:insel", ["oksana", ["Was ist an", "Ist sonst", "Du hast zu", "Der Doktor", "Abgemacht"]], ["tank", ["Eine Probe", "Selim"]], ["perihan", ["Wie viele", "Fehlt", "Ich halte"]], ["oksana", ["Liegt bei", "Dann weiß"]], ["perihan", ["auf wessen", "Vierzig", "Schriftlich"]], ["selim", ["Schlafen"]], ["selim", ["Es ist das Trink", "Einer hustet", "Vierzig Katzen", "Öffnen", "(Platz"]], "geh:haupt", ["cemal", ["Gute"]], ["cemal", ["Kannst du", "Selbst"]]], "is_katzen"],
	["istanbul", "offen", ["geh:insel", ["selim", ["Schlafen"]], ["tank", ["Die Innen", "Selim"]], ["selim", ["Es ist", "Nicht, dass", "(Die Leine"]]], "is_offen"],
	["istanbul", "weg", ["geh:insel", ["selim", ["Schlafen"]], ["tank", ["Die Innen", "Selim"]], ["liegen", ["Den Fleck", "Ich rede"]], ["selim", ["Es ist", "Einer hustet", "Dann schicken", "Halten Sie", "(Dem"]]], "is_weg"],
	["kairo", "licht+regal", ["geh:alexandria", ["idris", ["Ihr verbrennt", "Und jetzt", "Gibt es wirklich", "Eine Spule"]], ["layla", ["(Hände"]], ["layla", ["Reden wir", "Vielleicht braucht", "Seite"]], "geh:haupt", ["yunus", ["Kein Bedarf"]], ["yunus", ["Ich brauche", "Dein Vater", "Zweimal"]], "geh:alexandria", ["linse", ["genau nach", "(Yusuf"]], ["layla", ["Was für", "In den Städten", "Acht"]], "gib:buch_ny", "gib:buch_ld", "gib:buch_ps", "gib:buch_is", "gib:buch_du", "gib:buch_mu", "gib:buch_sh", "gib:buch_ri", ["layla", ["Ich habe Bücher", "Handbuch", "Noch eins", "Gezeiten", "Noch eins", "Tanzschritte", "Noch eins", "Katzennamen", "Noch eins", "Sind das nicht", "(Zuhören"]], ["layla", ["Ich habe Bücher", "Grönland", "Noch eins", "Kochen", "Letzteres", "Gesten", "Noch eins", "Tijuca", "Noch eins", "Das waren", "Waren wir", "(Das Regal"]], "ist:quest:ka_regal:9"], "ka_licht"],
	["kairo", "asche", ["geh:alexandria", ["layla", ["(Hände"]], ["layla", ["Reden wir", "Einund", "Der Karren"]], ["karren", ["Nach der", "(Bis zum"]], ["layla", ["(Leise"]]], "ka_asche"],
	["kairo", "dunkel", ["geh:alexandria", ["layla", ["(Hände"]], ["layla", ["Reden wir", "Sie haben recht", "Es bleibt", "(Gehen"]], ["idris", ["(Eine Weile"]]], "ka_dunkel"],
	["dubai", "hotel+kern", ["geh:eis", ["solberg", ["Was messen", "Was sind das", "Dass der", "In Alexandria"]], ["riss", ["Die Messreihe", "Darüber"]], ["solberg", ["Neun Tage", "In Dubai", "Ich frage"]], ["ladung", ["Den Zünder", "Verbeugen"]], "geh:haupt", ["karim", ["Sehr angenehm"]], ["karim", ["Hätten Sie", "Einen Eis", "Er wird"]], "geh:eis", ["solberg", ["Karim nimmt", "Leinen auf", "(Sich"]], "flieg:kairo", "geh:alexandria", ["layla", ["(Hände"]], ["layla", ["Haben Sie alte", "Station 9", "Den Stempel"]], "flieg:paris", ["odile", ["Ich muss in", "Der Himmel ist", "Sie konnten"]], "ist:paris_zugang"], "du_gletscher"],
	["dubai", "spreng", ["geh:eis", ["faisal", ["Auf dem", "Sprengen Sie", "Läuten", "(Auch nicht"]], ["solberg", ["Ja"]]], "du_spreng"],
	["dubai", "bruch", ["geh:eis", ["riss", ["Den Riss", "Darüber"]], ["solberg", ["(Sehr"]], ["solberg", ["Neun", "Sagen Sie", "(Holz"]], ["ladung", ["Die Zeit", "Verbeugen"]], ["solberg", ["Bringen Sie", "Besser", "(Zusehen"]]], "du_bruch"],
	["mumbai", "streik", ["geh:werft", ["farhan", ["Was klopft", "An wen", "Und wenn", "Ich kenne"]], ["klappe", ["Zurück", "Ich habe Man", "Ich finde"]], "geh:haupt", ["anaya", ["Viel Erfolg"]], ["anaya", ["Sechzig Ab", "Niemand. Jede", "Ich richte"]], "geh:werft", ["farhan", ["Anaya schickt", "Macht die", "(Guten"]], "geh:haupt", "geh:werft", ["vasanti", ["Keine Zw", "(Essen"]]], "mu_streik"],
	["mumbai", "mutter", ["geh:werft", "kiste:kiste_a", ["klappe", ["Zurück", "Ich habe Man", "Bei Rao", "Ich habe ein Koch", "Das frage"]], "geh:haupt", ["rao", ["Nichts"]], ["rao", ["Ihre Mutter", "Sie sitzt", "Weil sie", "(Leise"]], "geh:werft", ["vasanti", ["Sind Sie", "(Auch"]], ["tafel", ["Welcher"]]], "mu_mutter"],
	["mumbai", "nacht", ["geh:werft", ["klappe", ["Zurück", "Ich bin nicht", "Ich finde"]], "geh:haupt", ["meera", ["Passen", "Danke"]], "geh:werft", ["farhan", ["Ich halte"]], ["farhan", ["Da drin", "Was machen", "Ich finde"]], ["farhan", ["Meera", "(Dreizehn", "(Dem"]]], "mu_nacht"],
	["mumbai", "verrat", ["geh:werft", ["klappe", ["Zurück", "Ich bin nicht", "Ich finde"]], ["klappe", ["(Den Auf", "»Ja", "(Das Geld"]], ["farhan", ["(Gehen"]]], "mu_verrat"],
	["shanghai", "geister+bild", ["geh:garten", ["lin", ["Was passiert", "Und die", "Und was", "Und dann", "(Es kocht"]], ["kartei", ["Das Schloss", "Die Schub"]], ["tao", ["(Den Fuß", "Und jetzt", "Ein Bild", "Ich dreh"]], ["bild", ["Zusammen", "(Nicht"]], "geh:haupt", ["server", ["Dem Garten", "Die Liste"]], ["wei", ["Pass"]], ["wei", ["Das ist von", "Er traut", "Ich sage"]], "geh:garten", ["lin", ["Ich habe Ihre", "Hier sind", "Und die", "(Nicken"]], "talent:adrenalin", "geld:200", ["lin", ["Können Sie ein", "Adrenalin", "Danke"]], "ist:mild_adrenalin", ["tao", ["(Den Vogel"]]], "sh_geister"],
	["shanghai", "wissen", ["geh:garten", ["kartei", ["Warten", "Die Schub"]], ["lin", ["(Schuhe"]], ["lin", ["Ich habe Ihre", "Die anderen", "(Die Glocke", "(Sich"]]], "sh_wahrheit"],
	["shanghai", "stumm", ["geh:garten", ["kartei", ["Warten", "Die Schub"]], ["lin", ["(Schuhe"]], ["lin", ["Ich habe Ihre", "Es ist besser", "(Das Geld"]]], "sh_stumm"],
	["rio", "wald", ["geh:wald", ["ivone", ["Was ist mit", "Dein Enkel", "Kann man", "Ich lese"]], ["caua", ["Ich passe"]], ["caua", ["Reden", "Laub", "Du hättest", "(Laub"]], "geh:haupt", ["onca", ["Ich übe"]], ["onca", ["Dein Bass", "Komm mit", "Zwischen", "(Flüstern"]], ["luana", ["Viel Glück"]], ["luana", ["Hast du ein Seil", "So machen"]], "geh:wald", ["seile", ["Mit Luanas", "Den Ton"]], ["pegel", ["Prüfen", "(Bis"]], ["ivone", ["Mit Fuß", "Bis bald"]], ["caua", ["Ein Liebes"]]], "ri_wald"],
	["rio", "rutsch", ["geh:wald", ["pegel", ["Es reicht nicht", "Rennen", "(Zählen"]], ["ivone", ["(Eine Weile"]]], "ri_rutsch"],
	["rio", "still", ["geh:wald", ["pegel", ["Er hält", "Gehen", "(Zu spät"]]], "ri_still"],
]

func umland() -> void:
	for p in WEGE_UMLAND:
		welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 45, "mechanik": 45, "reden": 45, "schleichen": 45, "heilen": 45, "handeln": 45}); H.reise_an(p[0]); await w(.4)
		var fv := fehler; await _schritte(p[2]); pruef(Spiel.taten.any(func(t): return t[0] == p[3]), "Tat " + p[3])
		print("UMLAND ", p[0], " ", p[1], ": Fehler ", fehler - fv, " Stufe ", Spiel.stufe, " Ruf ", Spiel.ruf.get(p[0], 0), " Watt ", Spiel.geld)
	# Kaempfe im Umland
	for p in [["newyork_coney", "raeumer"], ["istanbul_insel", "kaperer"], ["mumbai_werft", "werftwache"], ["shanghai_garten", "gartenpfaender"]]:
		welt_start(FAUST, ["schiessen", "nahkampf"], "windleser", {"schiessen": 30, "nahkampf": 20}); H.reise_an(p[0]); await w(.4); while H.karte == null: await w(.2)
		H.karte.kampf.schnell = true; H.karte.kampf.beginne(p[1]); await w(.2)
		pruef(H.karte.kampf.aktiv, "Kampf " + p[1]); var g := await bot_kampf(); print("KAMPF ", p[1], " gewonnen: ", g, " Leben ", Spiel.hp); await w(3.8 if Spiel.hp <= 0 else .3); H._raeume()
	for o: String in Daten.REIHE: for v: String in [o] + Daten.STAEDTE[o].get("VIERTEL", {}).keys():
		welt_start(KOPF, ["reden", "hacken"], "feinmech"); H.reise_an(v); await w(.25)
		for m in Karte.BESETZUNG[v]: pruef(_figur(m) != null, "Figur da: %s/%s" % [v, m])
		for g in H.karte.figuren: pruef(not g.feindlich, "friedlich " + g.id); pruef(g.id == "strippe" or not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.freie_zelle(g.zelle)).is_empty(), "Person erreichbar %s/%s" % [v, g.id])
		for m in H.karte.alle_dinge(): pruef(H.karte.dinge.has(m) and not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.freie_zelle(H.karte.marken[m])).is_empty(), "Ding erreichbar: %s/%s" % [v, m])

func umlandbilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 40}); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]
	for z in [["newyork_coney", "p1"], ["london_sperrwerk", "p1"], ["paris_spiegel", "p1"], ["istanbul_insel", "p3"], ["kairo_alexandria", "p2"], ["dubai_eis", "p1"], ["mumbai_werft", "p1"], ["shanghai_garten", "p2"], ["rio_wald", "p2"]]:
		H.reise_an(z[0]); await w(.3); _setze(z[1], Vector2i(2, 2)); await w(2.2); await foto(z[0])
	await reden("caua", []); await w(2.5); await foto("caua"); H.schliesse()

func tokio() -> void:
	for p in WEGE_TOKIO:
		welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 40, "mechanik": 45, "reden": 30, "schleichen": 30, "heilen": 20, "handeln": 20}); H.reise_an("tokio"); await w(.6)
		var fv := fehler; await _schritte(p[1]); print("TOKIO ", p[0], ": Fehler ", fehler - fv, " Stufe ", Spiel.stufe, " Ruf ", Spiel.ruf, " Taten ", Spiel.taten.map(func(t): return t[0]))
		for q in Daten.NEBEN: if Daten.NEBEN[q] == "tokio": print("   ", q, " ", Spiel.quest(q))
		if H.karte.ort != "tokio": await geh("haupt")
		await reden("station", ["freigeben", "FREI", "Weiter"]); pruef(Spiel.f("tokio_offen"), "Tokio entschieden")
		await H.reise("shanghai"); await w(.5); print("   Shanghai weiss: ", Spiel.neuigkeiten("shanghai")); await H.reise("rio"); await w(.5); print("   Rio weiss: ", Spiel.neuigkeiten("rio"), " Ansehen ", Spiel.ansehen("rio"))
	await folgen()
	# Alle Wege begehbar, alle Dinge erreichbar
	welt_start(KOPF, ["reden", "hacken"], "feinmech"); H.reise_an("tokio"); await w(.5)
	for v in [""]:
		for m in Karte.BESETZUNG[H.karte.ort]: pruef(_figur(m) != null, "Figur da: %s/%s" % [H.karte.ort, m])
		for g in H.karte.figuren: pruef(not g.feindlich, "friedlich " + g.id); pruef(g.id == "strippe" or not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.freie_zelle(g.zelle)).is_empty(), "Person erreichbar " + g.id)
		for m in H.karte.alle_dinge(): pruef(H.karte.dinge.has(m) and not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.freie_zelle(H.karte.marken[m])).is_empty(), "Ding erreichbar: %s/%s" % [H.karte.ort, m])

func tokiobilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 40}); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]
	H.reise_an("tokio"); await w(.6)
	for z in ["exit", "platz2", "goro", "jun", "bad1", "sato", "ringer3", "cafe1", "kapsel9", "schrein1", "tee1", "station", "kai1"]:
		if H.karte.marken.has(z): await _hin(z); await w(2.0); await foto("tokio_" + z)
	await reden("rika", []); await w(2.5); await foto("rika"); H.schliesse()
	H.reise_an("tokio"); await w(.4); await _hin("station"); Spiel.wirke(["station:offen"]); await w(5.5); await foto("himmel_frei")
	Spiel.flaggen.erase("tokio_offen"); Spiel.flaggen["tokio_zu"] = true; H.reise_an("tokio"); await w(.4); await _hin("station"); await w(2); await foto("himmel_halten")

## Weiss das Spiel, wo Pfuetzen gemalt sind? Zeichnet mit "zeig" die nassen Felder ueber das Bild
func pfuetzen() -> void:
	Engine.time_scale = 1.0; var a := OS.get_cmdline_user_args()
	for o: String in (a.slice(1) if a.size() > 1 else ["alex"] + Daten.STAEDTE.keys()):
		await _ort(o); var k: Karte = H.karte; print("FELD ", o, " ", k.N, " ", k.OFF); pruef(k.pfuetzen.size() > 100 or o == "dubai", "Pfützen in %s: %d" % [o, k.pfuetzen.size()]); if k.pfuetzen.is_empty(): continue
		H.hud.visible = false; for z: Vector2i in k.pfuetzen: if Karte.abstand(z, k.strippe.zelle) < 16: var p := Polygon2D.new(); p.polygon = k._unten._raute(z, .4); p.color = Color(1, 0, .6, .30); k._oben.add_child(p)
		await w(2.5); await foto("pf_" + o); H.hud.visible = true

func taktik() -> void:
	var fass := 0
	for o: String in Karte.BESETZUNG:
		welt_start(FAUST, ["schiessen", "nahkampf"], "windleser") if Daten.in_welt(o) else start(); H.reise_an(o); await w(.3); var K: Karte = H.karte; var ro := {}
		for f in K.figuren: if f.rolle != "": ro[f.rolle] = ro.get(f.rolle, 0) + 1
		for fa in K.faesser: pruef(K.wert(fa.zelle) == 1 and fa.visible, "Fass steht")
		fass += K.faesser.size(); print("ORT ", o, " Fässer ", K.faesser.size(), " Rollen ", ro, " nasse Felder ", K.raster.count(2))
		for f in K.figuren: pruef(f.daten.has("fass") or f == K.strippe or f.id == "juno" or not K.astar.get_id_path(K.strippe.zelle, K.freie_zelle(f.zelle)).is_empty(), "Weg trotz Fass zu %s/%s" % [o, f.id])
	pruef(fass > 12, "genug Fässer: %d" % fass)
	# Fass neben Feinden, Kettenreaktion, Feuer
	welt_start(FAUST, ["schiessen", "nahkampf"], "windleser"); H.reise_an("newyork"); await w(.4); var K: Karte = H.karte; var k := K.kampf; k.schnell = true
	var fa: Figur = K.faesser[0]; var opfer: Array = K.figuren.filter(func(f): return f.daten.get("grp", "") == "makler" and not f.daten.get("wer", false)); var q: Figur = opfer[0]
	q.zelle = K.freie_zelle(fa.zelle); q.position = K.mitte(q.zelle); var vor := q.hp; Spiel.waffe = "harpune"; k.explodiere(fa); await w(.3)
	pruef(q.hp < vor and fa.tot and K.wert(fa.zelle) == 0 and not k.feuer.is_empty(), "Explosion wirkt: %d -> %d" % [vor, q.hp]); pruef(k.aktiv and q.feindlich, "Bande wehrt sich nach dem Knall")
	# Zonen
	while k.aktiv and not (k.am_zug == K.strippe and not k.beschaeftigt): await get_tree().process_frame
	q.hp = 200; q.hp_max = 200
	for zo in ["bein", "arm", "auge"]:
		for i in 60:
			if q.zonen.has(zo): break
			await k._schlag(K.strippe, q, 95, 1, false, "treffer", false, 0, 0, zo)
		pruef(q.zonen.has(zo), "Zone " + zo)
	k.art = "gezielt"; k.zone = "auge"; var ca := k.chance(K.strippe, q); k.zone = "rumpf"; pruef(k.chance(K.strippe, q) >= ca, "Kopf schwerer als Rumpf"); k.zone = ""; k.art = "normal"
	# Sanitaeter und Stoerer
	for f in K.figuren: if f.feindlich and not f.tot: f.hp = f.hp_max
	var a: Figur = opfer[1]; a.rolle = "sani"; a.ap = 7; q.hp = 40; q.zelle = K.freie_zelle(a.zelle); for i in 3: if K.sicht(a.zelle, q.zelle): break
	if not q in k.reihe: k.reihe.append(q)
	if not a in k.reihe: k.reihe.append(a)
	a.feindlich = true; q.feindlich = true; var ok: bool = await k._rolle(a, [K.strippe]); pruef(ok and q.hp > 40, "Sanitäter heilt: %s %d" % [ok, q.hp])
	a.rolle = "hacker"; a.ap = 7; K.strippe.zelle = K.freie_zelle(a.zelle); k._geschossen = false; K.strippe.gelaehmt = 0; Spiel.bonus["hacken"] = -100
	for i in 12: k._geschossen = false; a.ap = 7; await k._rolle(a, [K.strippe]); if K.strippe.gelaehmt > 0: break
	pruef(K.strippe.gelaehmt > 0, "Störer raubt AP")
	# Strom im Wasser
	var nass := Vector2i(-1, -1)
	for z: Vector2i in K.pfuetzen: if K.nass(z + Vector2i(1, 0)): nass = z; break
	pruef(nass.x > 0, "nasse Felder in New York")
	if nass.x > 0:
		q.zelle = nass; a.zelle = nass + Vector2i(1, 0); a.hp = 50; k._strom(nass, 8, q); pruef(a.hp == 42, "Strom läuft weiter: %d" % a.hp)
	# Verletzung und Heilung
	Spiel.verwunde("arm"); pruef(Spiel.fert("nahkampf") < 100 and "arm" in Spiel.wunden, "Verletzt"); Spiel.gib("tran", 1, true); Spiel.heile("tran"); pruef(Spiel.wunden.is_empty(), "Klarsaft heilt")
	k._totmann = true; K.strippe.hp = 3; k._schade(K.strippe, 50, null, false, "Test"); pruef(K.strippe.hp == 1 and not K.strippe.tot, "Totmannschalter")
	# Implantate
	for t in Daten.IMPLANTATE: welt_start(FAUST, ["schiessen", "nahkampf"], t); H.reise_an("london"); await w(.2); pruef(Spiel.max_hp() > 0 and Spiel.max_ap() >= 3 and Spiel.preis("tang", true) > 0, "Implantat " + t); H.oeffne(Bogen.neu(H)); await w(.05); H.schliesse()

## Jede Begegnung, jeder Zweig, dazu Landung auf dem Wrack und die Begleiter
func reisen() -> void:
	for e: String in (Reise.EREIGNIS if not "kampf" in OS.get_cmdline_user_args() else {}):
		var gesehen := {}; var offen_: Array = [[]]
		while not offen_.is_empty() and gesehen.size() < 60:
			var pfad: Array = offen_.pop_front(); welt_start(KOPF, ["reden", "hacken"], "feinmech", {"handeln": 30, "heilen": 30, "schiessen": 40, "mechanik": 40}); Spiel.attr.auge = 7; Spiel.attr.flink = 7; Spiel.attr.kraft = 7
			Spiel.geld = 400; Spiel.gib("tee", 2, true); for x in ["krause_weiss", "haus_einladung"]: Spiel.flaggen[x] = e == "e_weiss"
			Spiel.flaggen["reise_blau"] = true; Spiel.team = ["kira", "zehn"] if not e.begins_with("r_pip") and e != "r_motor" else ["pip"]; for b in Spiel.team: Spiel.flaggen[Spiel.TEAM[b][0]] = true
			Spiel.ort = "berlin"; H._raeume(); H._begegnung(e, "london"); await w(.9)
			if not (H.fenster is Dialogfenster): pruef(false, "Begegnung öffnet " + e); break
			var i := 0; var ende_ := false
			while H.fenster is Dialogfenster:
				var kn: Array = H.fenster._a.get_children()
				if i < pfad.size(): kn[pfad[i]].pressed.emit()
				else:
					var s: String = e + "/" + H.fenster.knoten; pruef(not H.fenster._t.text.contains("@"), "Platzhalter in " + s)
					if not gesehen.has(s):
						gesehen[s] = true
						for k in kn.size(): if k > 0: offen_.append(pfad.slice(0, i) + [k])
					pfad = pfad.slice(0, i) + [0]; kn[0].pressed.emit()
				i += 1; await get_tree().process_frame
				if i > 12: pruef(false, "Schleife in " + e); H.schliesse(); break
			await w(.3)
			while H.offen(): H.schliesse(); await w(.1)
			await w(.4)
		var alle: Array = Reise.D[e].keys(); var fehlt: Array = alle.filter(func(k): return not gesehen.has(e + "/" + k) and not k in ["scheibe", "nein", "leer", "treffer", "pech", "gelacht", "daneben", "teurer"]); pruef(fehlt.is_empty(), "%s nie gesehen: %s" % [e, fehlt])
	print("BEGEGNUNGEN fertig")
	for art in ["piraten", "kopfgeld", "tanker"]:
		var siege := 0
		for i in 4:
			welt_start(FAUST, ["schiessen", "nahkampf"], "windleser"); Spiel.bonus.schiessen += 26; Spiel.waffe = "harpune"; Spiel.gib("bolzen", 40, true); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]
			Spiel.see = art; Spiel.flugziel = "london"; if art != "tanker": Spiel.flaggen["beute_feind"] = true
			H.reise_an("see"); await w(.2); H.karte.kampf.schnell = true
			if art == "tanker": var L: Figur = H.karte.strippe; L.zelle = H.karte.freie_zelle(_figur("g3").zelle + Vector2i(3, 0)); H.karte.kampf.beginne("")
			else:
				var t := 0.0
				while not H.karte.kampf.aktiv and t < 5: await w(.1); t += .1
			pruef(H.karte.kampf.aktiv, "Kampf auf dem Wrack " + art)
			if await bot_kampf(): siege += 1; await w(.2); H.karte._benutzt("exit"); await w(1.2); pruef(H.karte != null and H.karte.ort == "london", "weiter nach London nach " + art)
			await w(.2); H._raeume(); await w(3); H._raeume()
		print("KAMPF Wrack ", art, ": ", siege, "/4")
	# Begleiter: einladen, mitnehmen, Meinung, gehen
	welt_start(KOPF, ["reden", "hacken"], "feinmech", {"reden": 40}); Spiel.tritt_bei("kira"); H.reise_an("tokio"); await w(.5); await reden("zehn", ["Ich muss", "Ich komme"]); Spiel.gib("tonband", 1, true); await reden("zehn", ["Ich habe ihre", "Nichts", "Als"])
	await reden("zehn", ["Willst du mehr", "Auf gar", "(Zurück"]); await w(.2); pruef("zehn" in Spiel.team and H.karte.gefolge.size() == 2, "Zehn dabei")
	await H.reise("london"); await w(.6); pruef(H.karte.gefolge.size() == 2 and _figur("zehn") != null, "Zehn in London"); await reden("zehn", ["Was hältst", "Weiter", "Wie geht", "Gut zu", "Nichts"])
	Spiel.flaggen["pip_raeumt"] = true; Spiel.flaggen["pip_getroffen"] = true; await reden("pip", ["Majestät", "Willkommen"]); await w(.1); pruef(not "pip" in Spiel.team, "nur zwei Plätze")
	Spiel.tritt_aus("kira"); await w(.1); await reden("pip", ["Majestät", "Willkommen"]); await w(.2); pruef("pip" in Spiel.team and H.karte.gefolge.size() == 2, "Pip dabei")
	pruef(Spiel.speichern(), "speichern"); Spiel.team = []; Spiel.laden(); pruef(Spiel.team.size() == 2, "Team geladen")
	await H.reise("tokio"); await w(.5); pruef(H.karte.figuren.filter(func(f): return f.id == "zehn").size() == 1, "nur ein Zehn"); Spiel.tu("tk_opfer"); await w(.3); pruef(not "zehn" in Spiel.team, "Zehn geht nach dem Opfer"); H.reise_an("tokio"); await w(.4); pruef(_figur("zehn") != null and not _figur("zehn").ist_begleiter, "Zehn wieder daheim")

func reisebilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); welt_start(KOPF, ["reden", "hacken"], "feinmech"); Spiel.team = ["kira", "zehn"]; Spiel.flaggen["begleiter"] = true; Spiel.flaggen["mit_zehn"] = true
	H._begegnung("r_wal", "london"); await w(4); await foto("wal"); H.fenster.vorbei.emit(); await w(1.5)
	Spiel.see = "piraten"; Spiel.flugziel = "london"; Spiel.flaggen["beute_feind"] = true; H.reise_an("see"); await w(1); _setze("p4", Vector2i(0, 0)); for b in H.karte.gefolge: b.zelle = H.karte.freie_zelle(H.karte.strippe.zelle); b.position = H.karte.mitte(b.zelle)
	await w(4); await foto("wrack")

func taktikbilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); welt_start(FAUST, ["schiessen", "nahkampf"], "windleser"); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]; Spiel.waffe = "nagler"
	Spiel.talent_offen = 1; Spiel.attr_offen = 1; Spiel.verwunde("bein"); H.reise_an("newyork"); await w(1); H.oeffne(Bogen.neu(H)); await w(.4); await foto("bogen"); H.schliesse()
	var K: Karte = H.karte; var f: Figur = _figur("g1"); var L: Figur = K.strippe; L.zelle = K.freie_zelle(f.zelle + Vector2i(4, 4)); L.position = K.mitte(L.zelle); K.kira.zelle = K.freie_zelle(L.zelle); K.kira.position = K.mitte(K.kira.zelle); K.kamera.position = K._begrenzt(L.position)
	K.kampf.beginne("makler"); var t := 0.0
	while t < 20 and not (K.kampf.am_zug == L and not K.kampf.beschaeftigt): await w(.2); t += .2
	await w(1); await foto("schutzfelder"); K.kampf.art = "gezielt"; var z: Figur = null
	for g in K.kampf.reihe: if g.feindlich and K.kampf.chance(L, g) > 0: z = g
	if z: K.schwebt = z; L.ap = 9; K.kampf.greife_an(z); await w(.5); await foto("zonen"); H.hud._zonen_zu()
	K.kampf.art = "normal"; K.schwebt = K.faesser[0]; await w(.4); await foto("fass"); K.kampf.explodiere(K.faesser[0]); await w(.18); await foto("knall"); await w(1.2); await foto("feuer")

## Gaeste, Nachgespraeche und verbotene Doppelgaenger
func folgen() -> void:
	for k: String in Folgen.GAST:
		for m in Folgen.GAST[k]:
			var id: String = Folgen.GAST[k][m][0]
			if not Folgen.D.has(id): continue
			welt_start(KOPF, ["reden", "hacken"], "feinmech", {"handeln": 30}); Spiel.flugzeit = 200
			for b: String in Folgen.GAST[k][m][1]:
				if b.begins_with("ab:"): Spiel.quests[b.get_slice(":", 1)] = 9
				elif not b.begins_with("!"): Spiel.flaggen[b] = true
			H.reise_an(k); await w(.4); var f := _figur(m); pruef(f != null and f.id == id, "Gast %s in %s" % [id, k])
			if f == null: continue
			pruef(not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.freie_zelle(f.zelle)).is_empty(), "Gast erreichbar " + id)
			for r in 2:
				await reden(m, []); pruef(H.fenster is Dialogfenster and H.fenster.knoten == ["fremd", "fremd2"][r], "Knoten von %s: %s" % [id, H.fenster.knoten if H.fenster is Dialogfenster else "-"]); H.schliesse(); await w(.1)
			for ort in Daten.FORT:
				if ort.get_slice("/", 1) == id and Spiel.pruefe(Daten.FORT[ort]): H.reise_an(ort.get_slice("/", 0)); await w(.3); pruef(_figur(id) == null, "daheim weg: " + id)
	for id: String in Folgen.NACH:
		for l in 3:
			var o := ""
			for q in Daten.REIHE: if Daten.STAEDTE[q].FIGUREN.has(id): o = q
			welt_start(KOPF, ["reden", "hacken"], "feinmech"); Spiel.quests[o] = 9; Spiel.flaggen[o + "_zugang"] = true; Spiel.flaggen[id + "_getroffen"] = true; Spiel.flaggen[o + ("_zu" if l == 2 else "_offen")] = true
			if l == 0: Spiel.flaggen[o + "_bereit"] = true
			if id == "noura" and l == 1: continue
			H.reise_an(o); await w(.4); await reden(id, []); pruef(H.fenster is Dialogfenster and H.fenster.knoten == "nach%d" % l, "Nachgespräch %s %d" % [id, l])
			if H.fenster is Dialogfenster: H.fenster._a.get_child(0).pressed.emit(); await w(.1); pruef(H.fenster is Dialogfenster and not H.fenster.knoten.begins_with("nach"), "danach normal " + id); H.schliesse()
	print("FOLGEN geprüft")

func welt() -> void:
	var alles := {"hacken": 40, "mechanik": 45, "reden": 30, "schleichen": 30}
	for p in WEGE_WELT:
		welt_start(KOPF, ["reden", "hacken"], "feinmech", alles); var o: String = p[0]; H.reise_an(o); await w(.5)
		var c: Dictionary = Daten.STAEDTE[o]
		for m in c.BESETZUNG: pruef(_figur(m) != null, "Figur da: %s/%s" % [o, m])
		for g in H.karte.figuren: pruef(not g.feindlich or g.id == "kaper", "friedlich: %s/%s" % [o, g.id])
		for m in H.karte.alle_dinge(): pruef(H.karte.dinge.has(m) and H.karte.begehbar(H.karte.marken[m]) and (H.karte.marken[m] == H.karte.strippe.zelle or not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.marken[m]).is_empty()), "Ding erreichbar: %s/%s" % [o, m])
		pruef(not Spiel.station_frei(o), "Station zu: " + o); H.karte._benutzt("station"); await w(.05); pruef(not H.offen(), "Pult bleibt zu " + o)
		await _schritte(p[2]); pruef(Spiel.station_frei(o), "Zugang %s/%s" % [o, p[1]]); pruef(Spiel.f(o + "_bereit") == p[3], "gewarnt %s/%s" % [o, p[1]])
		H.karte._faerbe_dinge(); pruef(H.karte.wichtig("station"), "Pult leuchtet"); await reden("station", ["freigeben", "FREI", "Weiter"]); pruef(Spiel.quest(o) == 9 and Spiel.f(o + "_offen"), "entschieden " + o)
		pruef(H.karte.wichtig("exit"), "Kormoran leuchtet"); H.karte._benutzt("exit"); await w(.05); pruef(H.fenster is Weltkarte, "Weltkarte"); H.schliesse()
		for i in c.FIGUREN: # jeder Startknoten nach dem Ende muss tragen
			if Dialoge.D.has(i): pruef(Dialoge.D[i].has(Dialoge.start_knoten(i)), "Start " + i)
		print("WEG ", o, "/", p[1], " ok, Stufe ", Spiel.stufe)
	# Ganze Reise bis zum Schluss, mit Speichern und Laden dazwischen
	for art in ["offen", "zu"]:
		welt_start(KOPF, ["reden", "hacken"], "feinmech", alles); H.reise_an("newyork"); await w(.4)
		for o in Daten.REIHE:
			for x in ["haus_ruf1", "haus_ruf2"]: Spiel.flaggen[x] = true
			if o != "newyork": await H.reise(o); await w(.5)
			pruef(H.karte != null and H.karte.ort == o, "angekommen " + o); Spiel.flaggen[o + "_zugang"] = true; Spiel.flaggen[o + "_bereit"] = o != "paris"
			if o == "dubai": Spiel.speichern(H.karte.strippe.zelle); Spiel.kapitel = 1; H.weiter(); await w(2.5); pruef(Spiel.kapitel == 2 and H.karte.ort == "dubai", "Laden in der Welt")
			await reden("station", ["freigeben" if art == "offen" else "halten", "FREI" if art == "offen" else "HALTEN", "Weiter"])
		await _antwort(["Kurs setzen"]); await _ruhe("rio"); H.ruhige_fluege = true; await H.reise("hausstille"); await _antwort(["Klingeln", "Schuhe ausziehen"]); await _ruhe("hausstille"); await reden("intendantin", ["Sich setzen", "Sie haben recht", "Zum Pult"]); await _ruhe("hausstille")
		await _antwort_ding("pult", ["Alle Leitungen", "Griff ziehen", "Hier lebt", "Zuhören", "Niemand. Er", "Nach Berlin"])
		await w(6); pruef(H.fenster is Schlussbilder, "Schluss der Welt"); print("SCHLUSS ", art, " Bilder ", H.fenster.bilder.size() if H.fenster is Schlussbilder else 0, " offen ", Spiel.offene())
		for i in 20:
			if H.fenster is Schlussbilder: H.fenster.weiter()
			await w(.1)
		await w(4); pruef(H.fenster is Titel, "Titel nach der Welt")
	# Von Berlin in die Welt
	start(); H.reise_an("teufelsberg"); await w(.5); H.schluss("auf"); await w(4)
	for i in 12:
		if H.fenster is Schlussbilder and H.fenster._k.text != "Weiter: Die zehn anderen": H.fenster.weiter(); await w(.05)
	H.fenster.weiter(); await w(3); pruef(Spiel.kapitel == 2 and H.fenster is Schlussbilder, "Vorspann Welt")
	for i in 3: H.fenster.weiter()
	await w(3); pruef(H.fenster is Weltkarte, "Weltkarte nach Berlin"); await H.reise("kairo"); await w(1); pruef(H.karte != null and H.karte.ort == "kairo" and _figur("kira") != null, "In Kairo, Kira dabei")

## Alle Banden bekaempfen, Rest der Stadt bleibt friedlich
func weltkampf() -> void:
	for g: String in Daten.FEINDGRUPPEN:
		if OS.has_environment("NUR") and OS.get_environment("NUR") != g: continue
		for lage in [0, 6]:
			var siege := 0; var rest := 0; var o: String = Daten.FEINDGRUPPEN[g]
			for i in 4:
				welt_start(FAUST, ["schiessen", "nahkampf"], "windleser"); Spiel.flaggen["begleiter"] = i < 3; Spiel.team = ["kira"] if i < 3 else []
				Spiel.bonus.schiessen += 26 + lage * 5; Spiel.gib("harpune2" if lage else "harpune", 1, true); Spiel.waffe = "harpune2" if lage else "harpune"; Spiel.gib("bolzen", 40, true)
				if lage: Spiel.gib_xp(1700); Spiel.gib("mantel", 1, true); Spiel.ruestung = "mantel"
				Spiel.hp = Spiel.max_hp(); var n := 0
				for q in Daten.REIHE: if q != o and n < lage: Spiel.flaggen[q + "_zu"] = true; n += 1
				H.reise_an(o); await w(.4); var ziel: Figur = null
				for f in H.karte.figuren: if H.karte.gruppe(f) == g and (ziel == null or f.daten.get("wer", false)): ziel = f
				if ziel == null: H._raeume(); break   # Bande wohnt im Umland, siehe umland()
				var L: Figur = H.karte.strippe; L.zelle = H.karte.freie_zelle(ziel.zelle + Vector2i(3, 3)); L.position = H.karte.mitte(L.zelle)
				if H.karte.kira: H.karte.kira.zelle = H.karte.freie_zelle(L.zelle + Vector2i(1, 0))
				H.karte.kampf.schnell = true; H.karte.kampf.beginne(g); pruef(H.karte.kampf.aktiv, "Kampf " + g)
				if await bot_kampf():
					siege += 1; rest += Spiel.hp; await w(.2); var rest_da: bool = H.karte.kampf._anderswo(g); pruef(Spiel.f(g + "_weg") != rest_da, "Bande weg " + g)
					for w_ in Daten.SIEG.get(g, []) if not rest_da else []: if w_.begins_with("set:"): pruef(Spiel.f(w_.trim_prefix("set:")), "Wirkung " + w_)
					for f in H.karte.figuren: pruef(not f.feindlich or f.tot or f.id == "kaper", "Rest friedlich %s" % f.id)
				await w(.2); H._raeume(); await w(3); H._raeume()
			print("BANDE ", o, "/", g, " nach ", lage, " Städten: ", siege, "/4 Siege, Leben ", rest / maxi(1, siege), " von ", Spiel.max_hp())

func weltbilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); welt_start(KOPF, ["reden", "hacken"], "feinmech"); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]
	Spiel.ort = "berlin"; H._weltkarte_allein(); await w(1); H.fenster._waehle("tokio"); await w(.8); await foto("weltkarte")
	var wo := {"newyork": "sterling", "london": "imogen", "paris": "bastien", "istanbul": "teemann", "kairo": "samira", "dubai": "karim", "mumbai": "anaya", "shanghai": "wei", "tokio": "zehn", "rio": "onca"}
	for o in Daten.REIHE:
		if not Pakete.da(o): continue
		H.reise_an(o); await w(.3); var f := _figur(wo[o]); var m: String = f.marke; H.karte.marken[m] = f.zelle; _setze(m, Vector2i(2, 2)); await w(1.6); await foto(o)
		await reden(wo[o], []); await w(1.8); await foto(o + "_rede"); H.schliesse()

## Rundgang durch die grosse Stadt: ein Bild je Marke
func stadt() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); start(); Spiel.gib("nagler", 1, true)
	var a := OS.get_cmdline_user_args(); var t0 := Time.get_ticks_msec(); var o: String = a[2] if a.size() > 2 else "alex"
	if o != "alex": welt_start(KOPF, ["reden", "hacken"], "feinmech")
	if a.size() > 3: for x in a[3].split(","): Spiel.flaggen[x] = true
	H.reise_an(o); print("geladen in ", Time.get_ticks_msec() - t0, " ms"); await w(1.5)
	for m in (a[1].split(",") if a.size() > 1 else H.karte.marken.keys()):
		var L: Figur = H.karte.strippe; L.weg.clear(); L.zelle = H.karte.freie_zelle(H.karte.marken[m]); L.position = H.karte.mitte(L.zelle); L._aktualisiere(); H.karte.kamera.position = H.karte._begrenzt(L.position); H.karte.kamera.reset_smoothing()
		await w(1.4); await foto(m)
	H.plan(); await w(.6); await foto("plan"); H.springe("neptun" if o == "alex" else "schrein"); await w(1.4); await foto("sprung")
	var ms := 0; var z := 0
	H.karte.laufe_zu(H.karte.freie_zelle(H.karte.marken["nudel" if o == "alex" else "goro"]))
	while H.karte.strippe.laeuft() and z < 400: await get_tree().process_frame; ms = maxi(ms, int(H.karte.stadt.get_process_delta_time() * 1000)); z += 1
	print("laengstes Bild beim Laufen ", ms, " ms")

## Alle Auftraege am grossen Alexanderplatz, mehrere Wege
func _hin(m: String) -> void:
	var K: Karte = H.karte; var L: Figur = K.strippe; L.weg.clear(); L.zelle = K.freie_zelle(K.marken[m]); L.position = K.mitte(L.zelle); K._folge = true; await w(.3)

func alexplatz() -> void:
	start({"kraft": 7, "flink": 6, "auge": 6, "kopf": 7, "stimme": 6}, ["reden", "hacken", "nahkampf"]); Spiel.bonus["mechanik"] = 40; Spiel.bonus["reden"] = 45; Spiel.bonus["hacken"] = 45; Spiel.geld = 300; Spiel.gib("tran", 6, true); Spiel.gib("fisch", 3, true); Spiel.gib("axt", 1, true); Spiel.gib("kette", 1, true); Spiel.ausruesten("axt"); Spiel.ausruesten("kette")
	var t0 := Time.get_ticks_msec(); H.reise_an("alex"); print("geladen in ", Time.get_ticks_msec() - t0, " ms, Leute ", H.karte.figuren.size()); await w(.8)
	for m in Alexander.LEUTE: pruef(H.karte.marken.has(m), "Marke fehlt: " + m)
	for m in Karte.DINGE.alex: pruef(H.karte.dinge.has(m), "Ding fehlt: " + m)
	for k in Daten.KISTEN: if k.begins_with("alex/"): pruef(H.karte.dinge.has(k.get_slice("/", 1)), "Kiste fehlt: " + k)
	for f in H.karte.figuren: pruef(H.karte.erreichbar(H.karte.strippe.zelle, f.zelle), "nicht erreichbar: " + f.marke)
	await _hin("nudel"); await reden("kalle", ["Hilfe brauchen", "schon weg"])
	await _hin("bar1"); await reden("rosa", ["Kalle schickt", "Richte ich", "Musiktruhe", "höre mich"]); pruef(Spiel.quest("musik") == 1, "Musikauftrag")
	await _hin("schule1"); await reden("nour", ["Kalle schickt", "Langsam", "Worüber", "Wirklich"])
	await _hin("rat1"); await reden("quast", ["Kalle schickt", "Guten Appetit", "zweihundert Leute", "auch ohne", "sehe nach"])
	await _hin("archiv"); await reden("archiv", ["27b", "Einstecken"]); await reden("archiv", ["zum Lesen", "Mitnehmen"]); pruef(Spiel.hat("formular"), "Formular")
	await _hin("rat1"); await reden("quast", ["Formular 27b", "Familien", "Danke, Herr"]); pruef(Spiel.f("haeuser_frei"), "Haeuser frei")
	await _hin("nudel"); await reden("kalle", ["Alle drei", "Danke"]); pruef(Spiel.quest("suppen") == 9, "Suppen")
	await _hin("buch1"); await reden("addo", ["Schallplatte", "Fundsachen", "Viel Freude"]); await _hin("bar1"); await reden("rosa", ["Hier ist die Platte", "Morgenrot", "Still"]); pruef(Spiel.f("losung") and Spiel.quest("musik") == 9, "Musik")
	await _hin("uhr"); await reden("uhr", ["Zettel", "Zeit ist", "Räderwerk", "Guten Morgen"]); await _hin("server"); await reden("server", ["ZEIT IST ORT", "ausdrucken"]); pruef(Spiel.quest("pegel") == 2, "Pegel")
	await _hin("schule1"); await reden("nour", ["Ich habe die Antwort", "bauen", "Aufzug"]); pruef(Spiel.quest("pegel") == 9, "Pegel fertig")
	await _hin("kirche1"); await reden("lumen", ["Nein. Du", "blind", "Beweis zurück"]); await _hin("altar"); await reden("altar", ["Hinter das", "Darüber"]); await _hin("kirche1"); await reden("lumen", ["Theaterscheinwerfer", "Sag es ihnen", "Und bei null", "mutiger"]); pruef(Spiel.f("lumen_klug"), "Lumen")
	await _hin("brot1"); await reden("wanda", ["Wo ist es", "Fisch lieber", "Guten Appetit", "Danke"]); await w(.3); pruef(_figur("hof1") == null and Spiel.quest("mehl") == 9, "Mehl"); await reden("wanda", ["Zeig mal"]); await w(.3); H.schliesse()
	await _hin("anzeige"); await reden("anzeige", ["neue Zeile", "NUDELN", "als wäre"]); await _hin("plakat"); await reden("plakat", ["Weiterlesen", "versuche"]); await _hin("neptun"); await reden("neptun", ["Ein Watt", "Mal sehen"])
	await _hin("bolle"); await reden("bolle", ["Halt die"]) if Spiel.f("bolle_getroffen") else await reden("bolle", ["Ich muss weiter"]); await reden("bolle", ["Hotel brennt", "Mache ich"]); await _hin("hotel1"); await reden("spaeher1", ["Vesnas Leute", "zählt mich", "Kluge"]); await w(.3); pruef(_figur("hotel1") == null, "Spaeher weg"); await _hin("bolle"); await reden("bolle", ["Vesnas Späher", "Oma"]); pruef(Spiel.quest("spaeher") == 9, "Spaeher")
	await _hin("hatice"); await reden("hatice", ["Nein. Ich", "Ich finde", "Bis morgen"]); await reden("hatice", ["Zwei Finger", "Hebel"]); await reden("hatice", ["trockenen Häuser", "Schlaft"]); await _hin("krause"); await reden("krause", ["Gute Fahrt"]); await reden("krause", ["Musiktruhe spielt", "Danke"])
	await _hin("kauf1"); await reden("puppe_chef", ["kaufen. (25", "Sehr gern"]); pruef(Spiel.f("puppen_ruhe") and not _figur("kauf2").feindlich, "Puppen ruhig"); H.karte._benutzt("kiste_kauf"); await w(.3); pruef(H.fenster is Beutefenster, "Fundkoffer"); H.schliesse()
	await _hin("ring_ansage"); await reden("jupp", ["Wer kämpft", "Dann los", "Kabel-Kurt"]); H.karte.kampf.schnell = true; await w(.2); pruef(H.karte.kampf.aktiv, "Ringkampf 1"); pruef(await bot_kampf(), "Kurt"); await w(1); Spiel.hp = Spiel.max_hp()
	print("Ring 1: ", Spiel.quest("ring"), " verloren ", Spiel.f("ring_verloren"))
	if Spiel.quest("ring") == 2:
		await _hin("ring_ansage"); await reden("jupp", ["Als Nächstes" if false else "Nächstes", "Klinge"]); await w(.2); H.karte.kampf.schnell = true; await bot_kampf(); await w(1); print("Ring 2: ", Spiel.quest("ring"), " verloren ", Spiel.f("ring_verloren"), " Leben ", Spiel.hp)
	# Zweiter Durchgang: laden, feindliche Wege
	Spiel.hp = Spiel.max_hp(); H.reise_an("alex"); await w(.6); pruef(_figur("pas1") != null, "Bewohner eingezogen"); pruef(_figur("hotel1") == null and _figur("hof1") == null, "bleiben weg")
	for g in [["puppen", "kauf1"], ["spaeher", "hotel1"], ["hofkrabben", "hof1"]]:
		var siege := 0
		for i in 4:
			start(); Spiel.stufe = 2; Spiel.bonus.nahkampf = 30; Spiel.bonus.schiessen = 34; Spiel.gib("nagler", 1, true); Spiel.gib("naegel", 60, true); Spiel.gib("kette", 1, true); Spiel.gib("tran", 3, true); Spiel.ausruesten("nagler"); Spiel.ausruesten("kette"); Spiel.flaggen["begleiter"] = true; Spiel.team = ["kira"]; Spiel.hp = Spiel.max_hp()
			H.reise_an("alex"); await w(.5); await _hin(g[1]); if H.karte.kira: H.karte.kira.zelle = H.karte.freie_zelle(H.karte.strippe.zelle + Vector2i(1, 1))
			H.karte.kampf.schnell = true; if not H.karte.kampf.aktiv: H.karte.kampf.beginne(g[0])
			pruef(H.karte.kampf.aktiv, "Kampf " + g[0]); if await bot_kampf(): siege += 1
			await w(3.0); H._raeume(); await w(.5)
		print("KAMPF ", g[0], ": ", siege, "/4")

## Zufallsspieler: redet mit allem und jedem, bis alle Knoten einer Stadt einmal dran waren. Aufruf: -- zufall tokio 40
## gruendlich <stadt> <laeufe>: sucht gezielt noch nie gesehene Dialogknoten, nennt fertige Auftraege und nie erreichte Stellen
func _nah(id: String, gesehen: Dictionary) -> Dictionary:
	var st := Dialoge.start_knoten(id); var weg := {st: ""}; var reihe: Array = [st]
	while not reihe.is_empty():
		var k: String = reihe.pop_front()
		if not Dialoge.D[id].has(k): pruef(false, "Knoten fehlt " + id + "/" + k); return {}
		if not gesehen.has(id + "/" + k): return {"k": k}
		for a in Dialoge.D[id][k].a:
			if a.has("wenn") and not Spiel.pruefe(a.wenn): continue
			if not gesehen.has(id + "/" + k + ">" + a.t): return {"k": k}
			for z in [a.zu, a.get("nein", "")]: if z != "" and z != "@" and not weg.has(z): weg[z] = k; reihe.append(z)
	return {}
func _abstand(id: String, k: String, gesehen: Dictionary, tief := 0) -> int:
	if k == "" or k == "@" or tief > 7: return 99
	if not gesehen.has(id + "/" + k): return 0
	var best := 99
	for a in Dialoge.D[id][k].a:
		if a.has("wenn") and not Spiel.pruefe(a.wenn): continue
		if not gesehen.has(id + "/" + k + ">" + a.t): return 1
		best = mini(best, 1 + _abstand(id, a.zu, gesehen, tief + 1))
	return best
func gruendlich() -> void:
	var a := OS.get_cmdline_user_args(); var o: String = a[1]; var laeufe := int(a[2]) if a.size() > 2 else 6
	var c: Dictionary = Daten.STAEDTE[o]; var gesehen := {}; var fertig := {}; var taten := {}; var kampf := {}
	for l in laeufe:
		seed(l + 7); welt_start(FAUST if l % 3 == 2 else KOPF, ["reden", "hacken"], "feinmech", {"hacken": [70, 10][l / 2 % 2], "mechanik": [70, 10][l / 2 % 2], "reden": [70, 10][l / 2 % 2], "schleichen": [60, 10][l / 2 % 2], "heilen": 60, "handeln": 60, "schiessen": 90, "nahkampf": 90})
		Spiel.geld = 900; Spiel.ausruesten("nagler"); H.reise_an(o); await w(.2); var leer := 0; var lauf := {}; var anders := {}
		for m in H.karte.dinge: if Daten.KISTEN.has(o + "/" + m): for x in Daten.KISTEN[o + "/" + m].get("drin", []): if Daten.GEGENSTAENDE[x[0]].art == "quest" or randf() < .3: Spiel.gib(x[0], x[1])
		for zug in 260:
			if H.karte == null or H.karte.ort != o or Spiel.f(o + "_offen") or Spiel.f(o + "_zu") or leer > 14: break
			var ziele: Array = []; var rest: Array = []
			for f in H.karte.figuren:
				if f.id != "strippe" and not f.tot and Dialoge.D.has(f.id) and not f.feindlich: (ziele if not _nah(f.id, gesehen).is_empty() or not _nah(f.id, lauf).is_empty() and randf() < .5 else rest).append(f)
			for m in H.karte.dinge:
				if m == "exit" or m == "station" and leer < 8 or not Karte.DINGE[o].has(m): continue
				var d: String = "station" if m == "station" else str(c.DIALOGDINGE.get(o + "/" + m, c.DIALOGDINGE.get(m, ""))); if d == "" or not Dialoge.D.has(d): continue
				(ziele if not _nah(d, gesehen).is_empty() or not _nah(d, lauf).is_empty() and randf() < .5 else rest).append(m)
			if ziele.is_empty(): leer += 1; if rest.is_empty(): break
			var z = (ziele if not ziele.is_empty() else rest).pick_random(); var L: Figur = H.karte.strippe; L.weg.clear(); Spiel.hp = Spiel.max_hp()
			if z is Figur: L.zelle = H.karte.freie_zelle(z.zelle); L.position = H.karte.mitte(L.zelle); await get_tree().process_frame; if H.karte == null or not is_instance_valid(z): continue
			if z is Figur: H.karte.sprich_an(z); await w(.06)
			else: H.karte._benutzt(z); await w(.06)
			var r := 0
			while H.fenster is Dialogfenster and r < 30:
				var i_: String = H.fenster.id; var kn: String = H.fenster.knoten; gesehen[i_ + "/" + kn] = true; lauf[i_ + "/" + kn] = true
				var k: Array = H.fenster._a.get_children(); if k.is_empty(): pruef(false, "keine Antwort " + i_ + "/" + kn); break
				var w_: Array = Dialoge.D[i_][kn].a.filter(func(x): return not x.has("wenn") or Spiel.pruefe(x.wenn)); var best := 999.0; var nr := 0
				for q in w_.size():
					var krach: bool = w_[q].get("do", []).any(func(e): return e.begins_with("kampf:") or e.begins_with("ende")); var was: String = i_ + "/" + kn + ">" + w_[q].t
					var wert := float(_abstand(i_, w_[q].zu, gesehen)) + randf() * .9
					if not gesehen.has(was): wert = minf(wert, 1.5 + randf())
					elif not lauf.has(was): wert = minf(wert, 20 + randf() * 10)
					if krach and (l % 2 == 0 or gesehen.has(was)): wert = 200
					if wert < best: best = wert; nr = q
				gesehen[i_ + "/" + kn + ">" + w_[nr].t] = true; lauf[i_ + "/" + kn + ">" + w_[nr].t] = true
				k[nr].pressed.emit(); r += 1; await get_tree().process_frame
			if H.fenster is Beutefenster: H.fenster.alles(); await get_tree().process_frame
			if H.karte and H.karte.kampf.aktiv:
				var g: String = ",".join(H.karte.figuren.filter(func(f): return f.feindlich and not f.tot).map(func(f): return f.id)); H.karte.kampf.schnell = true
				var gew := await bot_kampf(); kampf[g] = kampf.get(g, "") + ("+" if gew else "-"); await w(.4)
				if Spiel.hp <= 0: H._raeume(); break
			if H.fenster: H.schliesse()
			if is_instance_valid(H.karte): for g in H.karte.figuren: if Daten.FEINDGRUPPEN.has(H.karte.gruppe(g)): g.feindlich = false
		var fe: Array = []
		for q in Daten.NEBEN: if Daten.NEBEN[q] == o and Spiel.quest(q) == 9: fertig[q] = fertig.get(q, 0) + 1; fe.append(q)
		for t in Spiel.taten: taten[t[0]] = taten.get(t[0], 0) + 1
		print("ZUFALL Lauf %d: %d Auftraege %s" % [l, fe.size(), " ".join(fe)]); H._raeume(); await w(.2); H._raeume()
	print("ZUFALL fertig ", fertig); print("ZUFALL taten ", taten); print("ZUFALL kampf ", kampf)
	var offen_q: Array = []; for q in Daten.NEBEN: if Daten.NEBEN[q] == o and not fertig.has(q): offen_q.append(q)
	print("ZUFALL Auftrag nie fertig: ", " ".join(offen_q))
	var ids: Array = c.FIGUREN.keys() + c.DIALOGDINGE.values(); var offen: Array = []; var alle := 0
	for i in ids:
		if Dialoge.D.has(i): for k in Dialoge.D[i]: alle += 1; if not gesehen.has(i + "/" + k): offen.append(i + "/" + k)
	print("ZUFALL gesehen ", alle - offen.size(), " von ", alle); print("ZUFALL nie: ", ", ".join(offen))

func zufall() -> void:
	var a := OS.get_cmdline_user_args(); var o: String = a[1] if a.size() > 1 else "tokio"; var laeufe := int(a[2]) if a.size() > 2 else 30
	var c: Dictionary = Daten.STAEDTE[o]; var gesehen := {}; var fertig := {}; var taten := {}; var kampf := {}
	for l in laeufe:
		print("ZUFALL Lauf ", l); seed(l + 1); welt_start(KOPF if l % 3 != 2 else FAUST, ["reden", "hacken"], "feinmech", {"hacken": [10, 60][l % 2], "mechanik": [10, 60][l % 2], "reden": [10, 60][l / 2 % 2], "schleichen": 30, "heilen": 30, "handeln": 40, "schiessen": 60, "nahkampf": 60})
		Spiel.geld = [40, 900][l % 2]; Spiel.ausruesten("nagler"); H.reise_an(o); await w(.2)
		for zug in 150:
			if H.karte == null or H.karte.ort != o or Spiel.f(o + "_offen") or Spiel.f(o + "_zu"): break
			var ziele: Array = []
			for f in H.karte.figuren: if f.id != "strippe" and not f.tot and Dialoge.D.has(f.id) and not f.feindlich: ziele.append(f)
			for m in H.karte.dinge: if m != "exit" and not Daten.KISTEN.get(o + "/" + m, {}).has("diebstahl") and not (m == "station" and zug < 110): ziele.append(m)
			var z = ziele.pick_random(); var L: Figur = H.karte.strippe; L.weg.clear(); Spiel.hp = Spiel.max_hp()
			if z is Figur: L.zelle = H.karte.freie_zelle(z.zelle); L.position = H.karte.mitte(L.zelle); await get_tree().process_frame; if H.karte == null or not is_instance_valid(z): continue
			if z is Figur: H.karte.sprich_an(z); await w(.25)
			else: H.karte._benutzt(z); await w(.1)
			var r := 0
			while H.fenster is Dialogfenster and r < 40:
				gesehen[H.fenster.id + "/" + H.fenster.knoten] = true
				var k: Array = H.fenster._a.get_children(); if k.is_empty(): pruef(false, "keine Antwort " + H.fenster.id + "/" + H.fenster.knoten); break
				var w_: Array = Dialoge.D[H.fenster.id][H.fenster.knoten].a.filter(func(x): return not x.has("wenn") or Spiel.pruefe(x.wenn)); var neu: Array = []; var i_: String = H.fenster.id
				for q in w_.size():
					var krach: bool = w_[q].get("do", []).any(func(e): return e.begins_with("kampf:") or e.begins_with("ende"))
					if not krach and (not gesehen.has(i_ + "/" + w_[q].zu) and w_[q].zu != "" and w_[q].zu != "@"): neu.append(q)
				var nr: int = neu.pick_random() if neu.size() > 0 and randf() < .85 else randi() % k.size()
				if w_[nr].get("do", []).any(func(e): return e.begins_with("kampf:")) and randf() < .7: nr = randi() % k.size()
				k[nr].pressed.emit(); r += 1; await get_tree().process_frame
			if H.fenster is Beutefenster: H.fenster.alles(); await get_tree().process_frame
			if H.karte and H.karte.kampf.aktiv:
				var g: String = ",".join(H.karte.figuren.filter(func(f): return f.feindlich and not f.tot).map(func(f): return f.id)); H.karte.kampf.schnell = true
				var gew := await bot_kampf(); kampf[g] = kampf.get(g, "") + ("+" if gew else "-"); await w(.4)
				if Spiel.hp <= 0: H._raeume(); break
			if H.fenster: H.schliesse()
			if is_instance_valid(H.karte): for g in H.karte.figuren: if Daten.FEINDGRUPPEN.has(H.karte.gruppe(g)): g.feindlich = false
		for q in Daten.NEBEN: if Daten.NEBEN[q] == o and Spiel.quest(q) == 9: fertig[q] = fertig.get(q, 0) + 1
		for t in Spiel.taten: taten[t[0]] = taten.get(t[0], 0) + 1
		H._raeume(); await w(.2); H._raeume()
	print("ZUFALL fertig ", fertig); print("ZUFALL taten ", taten); print("ZUFALL kampf ", kampf)
	var ids: Array = c.FIGUREN.keys() + c.DIALOGDINGE.values(); var offen: Array = []; var alle := 0
	for i in ids:
		if Dialoge.D.has(i): for k in Dialoge.D[i]: alle += 1; if not gesehen.has(i + "/" + k): offen.append(i + "/" + k)
	print("ZUFALL gesehen ", alle - offen.size(), " von ", alle); print("ZUFALL nie: ", ", ".join(offen))

## Alle neuen Auftraege im grossen Tokio, mehrere Wege. [Name, Schritte, Flagge am Ende]
const WEGE_PLATZ := [
	["hund", [["sockel", ["fragen"]], ["kaede", ["Wer hat den Hund", "Das Teehaus"]], ["fumiko", ["Wegen des Hundes", "ganze Stadt", "kümmere"]], ["daigo", ["starke Arme", "nicht fallen", "Sitz"]]], "tk_hund_da"],
	["bild leute", [["shun", ["Warum zeigt", "frage im Kino"]], ["yuki", ["Bildband", "Danke"]], ["shun", ["Bildband", "überlege"]], ["bildpult", ["Namen", "Nächste"]]], "tk_bild_leute"],
	["film", [["yuki", ["Rolle fünf", "klopfe"]], ["kapsel9", ["Im Kino", "achtundvierzig", "letzten Platz", "heute Abend"]], ["yuki", ["Hier ist Rolle", "Einlegen", "Leise"]]], "tk_film_zu"],
	["ringer", [["riese", ["Möchtest du", "rede mit"]], ["daigo", ["Er verbeugt", "gefragt", "Mache"]], ["daigo", ["gießen", "hochheben", "Barfuß"]]], "tk_riese_garten"],
	["kai", [["tanuma", ["Woher", "räume"]]], "quest:tk_kai:1"],
	["bseite", [["ren", ["Lieblingsplatte", "Wer singt", "Auf die Platte", "Mache"]], ["nozomi", ["Die Platte", "Hand darauf", "Box um", "sage es"]], ["ren", ["Box umdrehen", "Tür"]]], "tk_bseite_gut"],
	["post", [["ogata", ["Welche", "Man sagt", "Versprochen"]], ["daigo", ["Post für", "Renn"]], ["kaede", ["Ein Brief", "Lachst", "Nach dir"]], ["fumiko", ["Post für", "gewonnen", "Natürlich"]], ["michiko", ["Dienstpost"]], ["ogata", ["Alle Briefe", "Feierabend"]]], "tk_post_da"],
	["kugel", [["kugeln", ["aufschrauben", "Pech"]], ["fukuhara", ["Magnet", "zurück", "klingelt"]]], "tk_kugel_zu"],
]
func tokioplatz() -> void:
	var t0 := Time.get_ticks_msec(); welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 60, "mechanik": 60, "reden": 60, "handeln": 60}); H.reise_an("tokio"); print("geladen in ", Time.get_ticks_msec() - t0, " ms, Leute ", H.karte.figuren.size()); await w(.8)
	for f in H.karte.figuren: pruef(H.karte.erreichbar(H.karte.strippe.zelle, f.zelle), "nicht erreichbar: " + f.marke); pruef(not f.feindlich or f.id == "kaikrabbe", "feindlich am Anfang: " + f.id)
	for m in Karte.DINGE.tokio: pruef(H.karte.dinge.has(m), "Ding fehlt: " + m)
	for k in Daten.KISTEN: if k.begins_with("tokio/"): pruef(H.karte.dinge.has(k.get_slice("/", 1)), "Kiste fehlt: " + k)
	for p in WEGE_PLATZ:
		welt_start(KOPF, ["reden", "hacken"], "feinmech", {"hacken": 60, "mechanik": 60, "reden": 60, "handeln": 60}); H.reise_an("tokio"); await w(.4)
		var fv := fehler; await _schritte(p[1]); pruef(Spiel.pruefe([p[2]]), "Ziel " + p[2]); print("PLATZ ", p[0], ": Fehler ", fehler - fv)
	for g in ["ringtk", "kaikrabben", "ritter"]:
		var siege := 0
		for i in 4:
			welt_start(FAUST, ["schiessen", "nahkampf"], "windleser", {"schiessen": 30 + 10 * i, "nahkampf": 20 + 10 * i}); H.reise_an("tokio"); await w(.4); await _hin({"ringtk": "ringer1", "kaikrabben": "kai2", "ritter": "ronin1"}[g]); H.karte.kampf.schnell = true; H.karte.kampf.beginne(g); await w(.3)
			pruef(H.karte.kampf.aktiv, "Kampf " + g); var n0: int = H.karte.kampf.reihe.size(); if await bot_kampf(): siege += 1
			await w(.5); print("KAMPF ", g, " Runde ", i, " Beteiligte ", n0, " Leben ", Spiel.hp, " Auftrag ", Spiel.quest("tk_ringer"), Spiel.quest("tk_kai"), " Tote ", Spiel.tote.get("tokio", []))
			H._raeume(); await w(1); H._raeume()
		print("KAMPF ", g, " Siege ", siege, "/4")

## Spielstand aus der Zeit der drei kleinen Tokio-Karten laden
func altstand() -> void:
	for f in [["tokio_markt", 0], ["tokio", 0], ["berlin", 1]]:
		welt_start(KOPF, ["reden"], "feinmech"); Spiel.ort = f[0] if f[1] == 0 else "alex"; Spiel.kapitel = 2 if f[1] == 0 else 1; Spiel.flaggen.erase("tokio_gross"); Spiel.flaggen.erase("tokio_umgezogen")
		Spiel.tote = {"tokio_markt": ["g2"], "tokio": ["p4"], "tokio_ring": ["p3"]}; Spiel.kisten = {"tokio_markt/kiste_a": [], "tokio_ring/kiste_b": []}
		Spiel.speichern(Vector2i(3, 3)); var z := Spiel.laden(); print("ALT ", f[0], " -> ", Spiel.ort, " ", z, " ", Spiel.tote, " ", Spiel.kisten); Spiel.speichern(Vector2i(-1, -1)); Spiel.laden(); Spiel.laden()
		pruef(Spiel.tote.get("tokio", []).size() == 3, "Tote uebernommen"); pruef(Spiel.kisten.has("tokio/kiste_d") and Spiel.kisten.has("tokio/kiste_h"), "Kisten uebernommen")
		if f[1] == 0: H.reise_an(Spiel.ort); await w(.5); pruef(H.karte.ort == "tokio" and _figur("rika") == null and _figur("haruto") != null, "in Tokio weiter")

# --- Grosse Staedte nach Tokio: platz <stadt> spielt alle Auftraege, prueft Marken, Wege, Kaempfe; umzug <stadt> laedt einen alten Spielstand -------------------------
const WEGE_STADT := {
	"newyork": [
		["zweit wahr", [["florence", ["ist sie verh", "Ich finde"]], ["priya", ["Wagen 88", "Darf ich", "Ich schaue"]], ["werkbank", ["Ecke"]], ["fahrgast", ["Die Karte", "(Die Tür"]], ["florence", ["Miss Lark gefunden", "Es ist Ihre", "Vorhang", "(Auf"]], ["priya", ["den Fahrgast", "gefreut"]]], "ny_zweit_wahr"],
		["zweit luege", [["florence", ["ist sie verh", "Ich finde"]], ["werkbank", ["Ecke"]], ["fahrgast", ["Die Karte", "(Die Tür"]], ["florence", ["Schnupfen", "Ich richte", "(Auf"]]], "theater_an"],
		["extra vance", [["opal", ["Und warum", "Ich hole"]], ["ofen", ["Kamin", "Nur Gutes"]], ["opal", ["Hier ist", "Ich?", "Mir f"]], "gib:kassenbuch", ["presse", ["VANCE VERKAUFT", "Das ärg"]], ["dez", ["So ist"]]], "ny_extra_vance"],
		["extra himmel", [["opal", ["Und warum", "Ich hole"]], ["ofen", ["Kamin", "Nur"]], ["opal", ["Hier ist", "Ich?", "Mir f"]], ["presse", ["ZEHN", "Jetzt"]]], "ny_extra_himmel"],
		["linie6 wurst", [["gus", ["Was geh", "Und Sie", "Ich kümm"]], "gib:wurst", "gib:wurst", "gib:wurst", "gib:wurst", "gib:wurst", ["stavros", ["Kaimane Wurst", "fünf W", "Das hat", "Nie"]], ["gus", ["Kaimane sind", "Ich gehe"]], ["tunnel", ["Weiter", "Den letzten"]], ["gus", ["Ich war", "Sie haben", "Halimas", "Dann fahren", "Zurück"]], ["wagen6", ["Eine Runde", "Aus"]]], "ny_linie6_faehrt"],
		["leih gnade grundbuch", [["ruth", ["echte Grund", "Was fehlt", "Ich hole"]], ["lou", ["Ich schaue"]], ["lou", ["vermisst", "Ruth nimmt", "Das sieht"]], ["benny", ["vermisst", "Nichts", "Die bleiben"]], ["halima", ["vermisst", "Ruth würde", "Ich passe"]], ["ruth", ["Alle drei", "erlassen", "(Sehr"]], ["sterling", ["Grundbuch dabei", "»… und"]]], "ny_grundbuch"],
		["leih luege", [["ruth", ["echte Grund", "Was fehlt", "Ich hole"]], ["lou", ["Ich schaue"]], ["lou", ["vermisst", "Behalten", "Abge"]], ["benny", ["vermisst", "Behalten", "Abge"]], ["halima", ["vermisst", "Lassen", "Ich prob"]], ["ruth", ["leid", "verdient", "Das ist"]]], "ny_leih_halb"],
		["wasser alle", [["halima", ["Wer bek", "stärkeren", "Ich sehe"]], "gib:schrott", "gib:schrott", ["ventile", ["alte Pumpe", "(Dem"]]], "ny_wasser_alle"],
		["wasser vance", [["halima", ["Wer bek", "Ich sehe"]], ["ventile", ["Vance auf", "Bez"]]], "ny_wasser_vance"],
		["blau reden", [["earl", ["Warum", "Ich rede"]], ["benny", ["Die Tromp", "Sie haben Angst", "Weil er", "Die gute"]], ["earl", ["Hier. Sie", "Er kommt", "(Die"]], ["earl", ["Spielen", "(Sitz"]]], "ny_blau_gut"],
		["blau klau", [["trompete", ["Durch das", "(Gehen"]], ["earl", ["Warum", "Ich rede"]], ["earl", ["Hier. Sie", "Nicht direkt", "Das wollte"]]], "quest:ny_blau:9"],
		["kleinkram", [["trommel", ["Einmal", "Verb"]], ["becken", ["Den"]], ["eisblock", ["Genauer", "Guten"]], ["modell", ["In die", "Den Hund"]], ["tresor", ["Die Namen", "Noch"]], ["kaffee", ["Nichts"]], ["katze", ["Unter dem", "Danke"]], "gib:muenze", ["musikbox", ["Eine M", "(Leise"]], "gib:muenze", ["fernrohr", ["Eine M", "Klack"]], ["thron", ["Drauf", "Abd"]], ["souffleur", ["»R"]], ["loewe", ["Die Pfote", "Moment"]], ["kartei", ["Unter »H", "Unter »V", "Zu"]], ["ball", ["Aus der"]], ["bett", ["Eine Nacht", "Die Decke"]], ["wal", ["Unter", "Den"]]], "quest:newyork:0"]]}
const KAEMPFE_STADT := {"newyork": {"kaimane": "ratte2", "makler": "wache1"}, "london": {"nebelhunde": "nebel2"}, "paris": {"asseln": "assel2"}, "istanbul": {"molche": "molch2"}, "kairo": {"skorpione": "skorp2"}, "dubai": {"falken": "falke2"}, "mumbai": {"affen": "affe2"}, "shanghai": {"grillen": "grille2"}, "rio": {"jaguare": "jag2"}}

func _stadt_arg() -> String: var a := OS.get_cmdline_user_args(); return a[1] if a.size() > 1 else "newyork"
func platz() -> void:
	var o := _stadt_arg(); var alles := {"hacken": 60, "mechanik": 60, "reden": 60, "handeln": 60, "schleichen": 60, "heilen": 40}
	var t0 := Time.get_ticks_msec(); welt_start(KOPF, ["reden", "hacken"], "feinmech", alles); H.reise_an(o); print("PLATZ geladen in ", Time.get_ticks_msec() - t0, " ms, Leute ", H.karte.figuren.size()); await w(.8)
	for f in H.karte.figuren: pruef(H.karte.erreichbar(H.karte.strippe.zelle, f.zelle), "nicht erreichbar: " + f.marke); pruef(not f.feindlich or f.daten.has("feind"), "feindlich am Anfang: " + f.id)
	var c := Daten.stadt(o)
	for m in Karte.DINGE[o]: pruef(H.karte.dinge.has(m), "Ding fehlt: " + m)
	for m in c.BESETZUNG: pruef(H.karte.marken.has(m), "Marke fehlt: " + m)
	for m in Daten.GAST.get(o, {}): pruef(H.karte.marken.has(m), "Gastmarke fehlt: " + m)
	for h in c.get("ZIELE", {}): pruef(H.karte.marken.has(c.ZIELE[h]), "Ziel fehlt: " + h)
	for h in c.get("PLAETZE", {}): pruef(H.karte.marken.has(c.PLAETZE[h]), "Platz fehlt: " + h)
	for x in c.get("WEGWEISER", []): pruef(c.ZIELE.has(x[1]) or c.PLAETZE.has(x[1]), "Wegweiser ins Leere: " + x[1])
	for i in H.karte.stadt.kopf.haus: var hn: String = H.karte.stadt.hausname(int(i)); if hn != "": pruef(c.HAEUSER.has(hn) and c.ZIELE.has(hn), "Haus ohne Untertitel: " + hn)
	for k in Daten.KISTEN: if k.begins_with(o + "/"): pruef(H.karte.dinge.has(k.get_slice("/", 1)), "Kiste fehlt: " + k)
	for m in H.karte.dinge: if m.begins_with("kiste"): pruef(Daten.KISTEN.has(o + "/" + m), "Kiste ohne Inhalt: " + m)
	for p in WEGE_STADT.get(o, []):
		welt_start(KOPF, ["reden", "hacken"], "feinmech", alles); Spiel.geld = 400; H.reise_an(o); await w(.4)
		var fv := fehler; await _schritte(p[1]); pruef(Spiel.pruefe([p[2]]), "Ziel " + p[2]); print("PLATZ ", p[0], ": Fehler ", fehler - fv, " Ruf ", Spiel.ruf)
	for g: String in KAEMPFE_STADT.get(o, {}):
		var siege := 0
		for i in 4:
			welt_start(FAUST, ["schiessen", "nahkampf"], "windleser", {"schiessen": 30 + 10 * i, "nahkampf": 20 + 10 * i}); H.reise_an(o); await w(.4); await _hin(KAEMPFE_STADT[o][g]); H.karte.kampf.schnell = true; H.karte.kampf.beginne(g); await w(.3)
			pruef(H.karte.kampf.aktiv, "Kampf " + g); var n0: int = H.karte.kampf.reihe.size(); if await bot_kampf(): siege += 1
			await w(.5); print("KAMPF ", g, " Runde ", i, " Beteiligte ", n0, " Leben ", Spiel.hp); H._raeume(); await w(3.5 if Spiel.hp <= 0 else 1.0); H._raeume()
		print("KAMPF ", g, " Siege ", siege, "/4")

func umzug() -> void:
	var o := _stadt_arg(); var alt: Dictionary = Daten.STAEDTE[o].ALT
	welt_start(KOPF, ["reden"], "feinmech"); Spiel.ort = o; Spiel.kapitel = 2; Spiel.flaggen.erase(o + "_gross"); Spiel.flaggen.erase(o + "_umgezogen"); Spiel.tote = {}; Spiel.kisten = {}; var t: Array = []
	for v in alt:
		for m in alt[v]:
			if m.begins_with("kiste"): Spiel.kisten[v + "/" + m] = []
			elif t.size() < 2: t.append(m); Spiel.tote.get_or_add(v, []).append(m)
	Spiel.speichern(Vector2i(3, 3)); var z := Spiel.laden(); Spiel.speichern(Vector2i(-1, -1)); Spiel.laden(); Spiel.laden(); print("TOKIO umzug ", z, " ", Spiel.tote, " ", Spiel.kisten)
	pruef(Spiel.tote.get(o, []).size() == t.size(), "Tote uebernommen"); H.reise_an(Spiel.ort); await w(.6); pruef(H.karte.ort == o and H.karte.stadt != null, "in der grossen Stadt weiter")
	for m in Spiel.tote[o]: pruef(_figur(Daten.STAEDTE[o].BESETZUNG[m]) == null or _figur(Daten.STAEDTE[o].BESETZUNG[m]).tot or not Daten.FIGUREN[Daten.STAEDTE[o].BESETZUNG[m]].get("wer", false), "tot bleibt tot " + m)

## Sterben ansehen: tod <stadt> <marke> <wer,wer,...>
func tod() -> void:
	var a := OS.get_cmdline_user_args(); var o: String = a[1]; start()
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	if o != "alex": Spiel.kapitel = 2
	H.reise_an(o); await w(3.0)
	var K: Karte = H.karte; var L: Figur = K.strippe
	if a[2] != "-": K.setze_ab(a[2]); await w(3.0)
	var leute: Array = []; var i := 0
	for id: String in a[3].split(","):
		var z := K.freie_zelle(L.zelle + [Vector2i(3, 0), Vector2i(0, 3), Vector2i(-3, 1), Vector2i(2, -3), Vector2i(-2, -2), Vector2i(4, 4), Vector2i(-1, 5), Vector2i(5, -2)][i], L.zelle); i += 1
		var f: Figur = K._neu(id, z, "probe%d" % i); f.blicke(L.zelle); leute.append(f)
	await w(.6); await foto("vorher")
	for f: Figur in leute: K.kampf._schade(f, 9, L, false)
	await w(.12); await foto("treffer")
	await w(.5)
	for f: Figur in leute: K.kampf._schade(f, 999, L, true)
	for t in [.12, .25, .3, .5, 3.0, 9.0]: await w(t); await foto("tod")
	Spiel.speichern(L.zelle); var vor := K.figuren.filter(func(f): return f.tot and not f.daten.has("fass")).size(); var bz := L.zelle
	Spiel.neu(); Spiel.laden(); H.reise_an(o, bz); await w(2.5); K = H.karte
	var tote := K.figuren.filter(func(f): return f.tot and not f.daten.has("fass")); pruef(tote.size() == vor, "nach dem Laden liegen %d statt %d" % [tote.size(), vor])
	pruef(tote.all(func(f): return f.get_parent() == K._liegend), "Tote nicht auf der Bodenebene"); await foto("wieder_da"); Spiel.stunden += 60; H.reise_an(o, bz); await w(2.5); await foto("spaeter")

## Echter Kampf in echter Zeit, fuer Aufnahmen mit --write-movie: film <stadt> <waffe> <wer,wer>
func film() -> void:
	var a := OS.get_cmdline_user_args(); start(); if a[1] != "alex": Spiel.kapitel = 2
	Spiel.stufe = 8; Spiel.hp = Spiel.max_hp(); Spiel.bonus.schiessen = 60; Spiel.bonus.nahkampf = 60; Spiel.gib(a[2], 1, true); Spiel.ausruesten(a[2])
	for m in ["naegel", "bolzen", "leucht"]: Spiel.gib(m, 60, true)
	H.reise_an(a[1]); await w(1.0); var K: Karte = H.karte; var L: Figur = K.strippe; var i := 0; var erst: Figur
	K.laufe_zu(K.freie_zelle(L.zelle + Vector2i(5, 1))); await w(2.5)
	for id: String in a[3].split(","):
		var f: Figur = K._neu(id, K.freie_zelle(L.zelle + [Vector2i(4, 1), Vector2i(1, 5), Vector2i(-4, 2)][i], L.zelle), "probe%d" % i); i += 1; f.feindlich = true; f.hp = int(f.hp * .7); erst = f
	await w(1.0); K.kampf.beginne("", erst); var t := 0.0
	while K.kampf.aktiv and t < 60:
		await w(.25); t += .25; var k := K.kampf
		if k.am_zug == L and not k.beschaeftigt:
			var z: Figur = null
			for f in K.figuren: if f.feindlich and not f.tot and (z == null or Karte.abstand(f.zelle, L.zelle) < Karte.abstand(z.zelle, L.zelle)): z = f
			if z and k.warum_nicht(z) == "" and L.ap >= Kampf.waffe_ap(): k.greife_an(z); await w(.9)
			elif z and L.ap > 3 and randi() % 3 > 0: k.klick(K.freie_zelle(z.zelle, L.zelle), null); await w(1.0); L.ap = mini(L.ap, 3)
			else: k.beende_zug()
	await w(4.0)

## Der Anfang, wie ihn ein neuer Spieler sieht: Vorspann, Kapsel, erste Gespraeche. Bilder nach /tmp/bilder
func mars() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	start(); Spiel.aussehen = Aussehen.VORGABE.duplicate(true); H.starte_neu(); await w(2.5)
	var i := 0
	while i < 7: await w(1.2); await foto("vorspann%d" % i); H.fenster.weiter(); i += 1
	while H.karte == null: await w(.2)
	await w(3); await foto("start"); print("Ort ", H.karte.ort, " Zelle ", H.karte.strippe.zelle, " Auftraege ", Spiel.quest("crew"), Spiel.quest("erde"))
	await reden("kapsel", ["Logbuch"]); await foto("log"); H.schliesse(); await reden("kapsel", ["Nachrichten"]); await foto("ada"); H.schliesse(); await w(.3)
	print("Auftraege danach ", Spiel.quest("crew"), Spiel.quest("erde"))
	await w(.5); await foto("kapsel_nah")

# --- Reisekarte, Rechtsklick, Sammeln, Huerden ---------------------------------------------
func _faehrt(bis: float) -> void:
	var t := 0.0
	while is_instance_valid(H.fahrt) and H.fahrt.ziel.x >= 0 and not H.offen() and t < bis: await w(.1); t += .1

func spree() -> void:
	start({"kraft": 6, "flink": 6, "auge": 6, "kopf": 6, "stimme": 6}); Spiel.bonus = {"mechanik": 40, "hacken": 40, "reden": 40, "schleichen": 40, "heilen": 30}; H.reise_an("alex"); await w(.6)
	H.seekarte(); await w(.2); pruef(not is_instance_valid(H.fahrt), "Boot gesperrt vor Hatice")
	print("Fundstuecke alex ", H.karte.funde.size(), " davon Tove ", H.karte.funde.filter(func(f): return Ausbau.TOVE.has(f.ding)).size()); pruef(H.karte.funde.size() > 12, "Fundstuecke")
	for f in H.karte.funde: pruef(H.karte.begehbar(f.zelle) and H.karte.erreichbar(H.karte.strippe.zelle, f.zelle), "Fund unerreichbar %s" % f.ding)
	# aufheben, speichern, wiederkommen
	var vorher: int = H.karte.funde.size(); var e: Fund = H.karte.funde[-1]; H.karte.strippe.zelle = e.zelle; H.karte._verberge(true); H.karte._haus_wechsel(); H.karte._verberge(true); H.karte.nimm_fund(e); pruef(H.karte.funde.size() < vorher, "aufgehoben")
	var rest: int = H.karte.funde.size(); Spiel.speichern(H.karte.strippe.zelle); Spiel.laden(); H.reise_an("alex"); await w(.4); pruef(H.karte.funde.size() == rest, "Funde bleiben weg: %d statt %d" % [H.karte.funde.size(), rest])
	# alles ansehen
	for o in ["alex", "quadriga", "kuppel", "oberbaum", "teufelsberg", "tokio", "tokio_unten" if Karte.DINGE.has("tokio_unten") else "newyork_coney"]:
		if o in ["tokio", "newyork_coney"]: Spiel.kapitel = 2
		H.reise_an(o); await w(.3); var K: Karte = H.karte; var n := 0
		for f in K.figuren: Blick.figur(K, f); n += Blick.taten(K, f, f.zelle, H.hud).size()
		for m in K.dinge: var t := Blick.ding(K, m); pruef(t[2] != "", "Text fehlt %s/%s" % [o, m]); n += Blick.taten(K, m, K.dinge[m].kern, H.hud).size()
		for i in 400: var z := Vector2i(randi() % K.N, randi() % K.N); var t := Blick.feld(K, z); pruef(t[2] != "" or t[1] != "" or t[0] != "", "Feld leer"); Blick.taten(K, null, z, H.hud)
		for f in K.funde.slice(0, 3): H.hud.blicke(f, f.zelle)
		H.hud.blicke(K.figuren[-1], K.figuren[-1].zelle); await w(.2); pruef(is_instance_valid(H.hud._blick), "Menue offen"); H.hud.blick_zu(); print("angesehen ", o, " ", n, " Taten, Funde ", K.funde.size())
	Spiel.kapitel = 1
	# stehlen
	H.reise_an("alex"); await w(.3); var g0 := 0; var ertappt := 0
	for f in H.karte.figuren.duplicate():
		if Blick.stehlbar(H.karte, f):
			H.karte.strippe.zelle = H.karte.freie_zelle(f.zelle); var g := Spiel.geld; Blick.stiehl(H.karte, f); if Spiel.geld > g: g0 += 1
			elif f.angst: ertappt += 1
		if H.karte.kampf.aktiv: H.karte.kampf.schnell = true; break
	print("gestohlen ", g0, ", ertappt ", ertappt); H._raeume(); await w(4); H._raeume()
	# Werkbank
	start(); for m in Ausbau.MATERIAL: Spiel.gib(m, 200, true)
	Spiel.gib("nagler", 1, true); var hp := Spiel.max_hp(); var ap := Spiel.max_ap()
	for t in Ausbau.TEILE.keys() + ["w_nagler"]: for i in 3: pruef(Ausbau.baue(t), "baut " + t)
	pruef(not Ausbau.baue("filter") and Spiel.max_hp() == hp + 26 + (Spiel.stufe - 1) * 4 and Spiel.max_ap() == ap + 2 and Spiel.schutz_gegen("hieb") == 4, "Wirkung der Teile")
	Spiel.speichern(); Spiel.laden(); pruef(Ausbau.stufe("motor") == 3, "Ausbau gespeichert")
	# alle Funde und Begegnungen einmal durchklicken
	for id: String in Spree.D:
		for runde in 5:
			start({"kraft": 6, "flink": 6, "auge": 6, "kopf": 6, "stimme": 6}); Spiel.flaggen["hatice_getroffen"] = true; Spiel.gib("fisch", 1, true); Spiel.gib("zelle", 3, true); Spiel.gib("gewebe", 3, true); Spiel.gib("wasser", 1, true)
			for s in Daten.FERTIGKEITEN: Spiel.bonus[s] = [0, 40][runde % 2]
			if runde == 0: H.reise_an("quadriga"); await w(.1)
			elif H.karte == null or H.karte.ort == "see": H.reise_an("quadriga"); await w(.1)
			if not is_instance_valid(H.fahrt): H.fahre()
			H.karten_ereignis(id); await get_tree().process_frame; var sch := 0
			while H.fenster is Dialogfenster and sch < 14: var k: Array = H.fenster._a.get_children(); if k.is_empty(): pruef(false, "Sackgasse %s/%s" % [id, H.fenster.knoten]); break
			else: k.pick_random().pressed.emit(); sch += 1; await get_tree().process_frame
			await w(.3); if H.fenster is Handel: H.schliesse()
			var t := 0.0
			while (H.karte == null or H.blende.color.a > .01) and t < 40: await w(.2); t += .2
			if H.karte.ort == "see": await w(3); pruef(H.karte.kampf.aktiv or Spiel.see == "krabben", "Kampf auf dem Wrack " + id); if runde == 1: H.karte.kampf.schnell = true; await bot_kampf()
			H._raeume(); await w(.1); H.reise_an("quadriga"); await w(.1)
	# Fahren, Entdecken, Guertel
	start(); H.reise_an("alex"); await w(.4); Spiel.flaggen["hatice_getroffen"] = true; Spiel.flaggen["boot_frei"] = true; H.seekarte(); await w(.2); pruef(is_instance_valid(H.fahrt), "Reisekarte offen"); H.fahrt.tempo_echt = 1.0
	pruef(not H.fahrt.orte().has("teufelsberg") and not H.fahrt.orte().has("oberbaum"), "Unbekanntes bleibt verborgen")
	var st := Spiel.stunden; H.fahrt.fahre_nach(Vector2(1310, 1055)); await _faehrt(60); pruef(Spiel.stunden < st, "Zeit vergeht"); print("Fahrt kostete ", st - Spiel.stunden, " h, bekannt: ", H.fahrt.orte().keys()); pruef(H.fahrt.orte().has("quadriga"), "Brandenburger Tor entdeckt")
	H.fahrt._waehle("quadriga"); H.fahrt._los(); await _faehrt(60); await w(3); pruef(H.karte.ort == "quadriga" and not is_instance_valid(H.fahrt), "gelandet"); Spiel.gib("spiegelkern", 1, true); Spiel.flaggen["gm_vorbei"] = true
	H.fahre(); H.fahrt.fahre_nach(Spree.LAGE.teufelsberg); await _faehrt(90); await w(.3); pruef(H.fenster is Dialogfenster and H.fenster.id == "e_guertel", "Guertel meldet sich")
	while H.fenster is Dialogfenster: H.fenster._a.get_child(H.fenster._a.get_child_count() - 1).pressed.emit(); await get_tree().process_frame
	await w(.3); H.fahrt._waehle("teufelsberg"); H.fahrt._los(); await _faehrt(60); await w(.3); pruef(is_instance_valid(H.fahrt) and Spiel.quest("guertel") == 1, "Guertel haelt")
	Spiel.flaggen["losung"] = true; Spiel.gib("spiegelkern", 1, true); Spiel.gib("draht", 9, true); Spiel.gib("schaltung", 9, true); pruef(Ausbau.baue("schirm"), "Schirm gebaut"); H.fahrt._waehle("teufelsberg"); H.fahrt._los(); await _faehrt(60); await w(4); pruef(H.karte.ort == "teufelsberg", "Guertel laesst durch"); print("Stunden uebrig ", Spiel.stunden)
	H.ruhige_fluege = false; H.fahre(); var beg := 0
	for z in [Vector2(2800, 700), Vector2(600, 500), Vector2(2900, 1500), Vector2(1000, 1500)]:
		Spiel.stunden = 150; H.fahrt.fahre_nach(z); var t := 0.0
		while is_instance_valid(H.fahrt) and H.fahrt.ziel.x >= 0 and t < 120:
			if H.fenster is Dialogfenster: beg += 1; H.schliesse()
			await w(.1); t += .1
	print("Begegnungen auf vier langen Fahrten: ", beg); H.ruhige_fluege = true
	Spiel.stunden = 2; H.fahrt.fahre_nach(Vector2(2800, 700)); await w(6); pruef(H.fenster is Schlussbilder, "zu spaet auf dem Wasser")

func spreebilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder"); H.ruhige_fluege = true
	start(); H.reise_an("alex"); await w(1.4)
	Spiel.flaggen["hatice_getroffen"] = true; _setze("zange", Vector2i(3, 2)); await w(1.5); H.hud.blicke(_figur("zange"), _figur("zange").zelle); await w(.5); await foto("blick_zange")
	H.hud.blicke("kiste_a", Vector2i.ZERO); await w(.4); await foto("blick_kiste"); H.hud.blick_zu(); _setze("uhr", Vector2i(2, 3)); H.karte.zeige_alles = true; await w(1.2); await foto("funde"); H.karte.zeige_alles = false
	for m in Ausbau.MATERIAL: Spiel.gib(m, 5, true)
	Spiel.gib("nagler", 1, true); Spiel.gib("haken", 1, true); Spiel.gib("tran", 2, true); Spiel.gib("kette", 1, true); Ausbau.baue("filter"); for t in ["t_muschel", "t_kern", "t_hase"]: Ausbau.finde_tove(t)
	for b in ["inhalt", "werkbank", "tove"]: H.oeffne(Tasche.neu(H, b)); await w(.4); await foto("tasche_" + b)
	H.schliesse(); H.plan(); await w(.5); await foto("ortsplan"); H.schliesse(); H.titel(); await w(2.5); await foto("titel"); H.reise_an("alex"); await w(1.0); Spiel.quests["juno"] = 1; H.fahre(); await w(.8); await foto("karte_start"); H.fahrt.fahre_nach(Vector2(1240, 900)); await w(4.5); await foto("karte_fahrt"); H.fahrt.halt()
	Spree.decke_auf(Vector2(1500, 900), 900); Spree.decke_auf(Vector2(500, 1100), 500); Spiel.flaggen["weiss_teufelsberg"] = true; H.fahrt.frisch(); H.fahrt.zoom = .5; H.fahrt._frei = false; H.fahrt._waehle("teufelsberg"); await w(1.0); await foto("karte_weit")
	H.karten_ereignis("f_kranich"); await w(2.2); await foto("ereignis"); H.schliesse(); H.an_land()
	# Kampf mit Gegnern ausserhalb des Bildes
	H.reise_an("oberbaum"); await w(.6); Spiel.flaggen["bruecke_frei"] = true; _setze("vesna", Vector2i(4, 0)); H.karte.kampf.beginne("haie"); var t := 0.0
	while H.karte.kampf.am_zug != H.karte.strippe and t < 25: await w(.2); t += .2
	await w(1.0); await foto("kampf_pfeile")

## Fluechtende Gegner mit echten Laufwegen: Niemand darf im Bild unsichtbar werden
func flucht() -> void:
	Engine.time_scale = 3.0; var weg_im_bild := 0; var gelaufen := 0
	for o in [["alex", "kauf1", "puppen"], ["alex", "hotel1", "spaeher"], ["oberbaum", "vesna", "haie"]]:
		start(); Spiel.hp = 400; Spiel.attr.kraft = 10; Spiel.stufe = 20; Spiel.hp = Spiel.max_hp(); Spiel.gib("harpune2", 1, true); Spiel.gib("bolzen", 99, true); Spiel.ausruesten("harpune2"); Spiel.bonus["schiessen"] = 90
		H.reise_an(o[0]); await w(1); _setze(o[1], Vector2i(2, 2)); await w(1); var K: Karte = H.karte; K.kampf.beginne(o[2]); var t := 0.0; var war := {}
		for f in K.figuren: if f.feindlich and int(f.daten.get("mut", 999)) < 999: f.hp = int(f.hp_max * .4); f.daten = f.daten.duplicate(); f.daten.mut = 5
		var sicht_ := func():
			for f in K.figuren:
				if f == K.strippe or f.tot: continue
				var da: bool = f.visible and f.modulate.a > .5; var im: bool = K.im_bild(f.position, -20)
				if war.has(f) and war[f][0] and not da and war[f][1] and im and not f.verborgen: weg_im_bild += 1; print("   VERSCHWUNDEN im Bild: ", f.marke, " ", f.zelle)
				if K.kampf.kaempft(f) and not da and f.modulate.a < .05: weg_im_bild += 1; print("   Kaempfer unsichtbar: ", f.marke)
				war[f] = [da, im]
		while t < 60 and is_instance_valid(K) and (K.kampf.aktiv or t < 8 or not K._fort.is_empty()):
			if K.kampf.aktiv and K.kampf.am_zug == K.strippe and not K.kampf.beschaeftigt: K.kampf.beende_zug()
			gelaufen = maxi(gelaufen, K._fort.size()); sicht_.call(); await w(.1); t += .1
		print("Flucht ", o, ": Kampf aus nach ", t, " s, noch da ", K.figuren.filter(func(f): return f.angst and f.visible).size(), ", unterwegs hoechstens ", gelaufen)
		H._raeume(); await w(6); H._raeume()
	pruef(weg_im_bild == 0, "%d mal im Bild verschwunden" % weg_im_bild)

# --- Akt 1: die Nacht am Alex ------------------------------------------------------------
func _antwort(l: Array) -> void:
	for t: String in l:
		var z := 0.0
		while not (H.fenster is Dialogfenster) and z < 60: await w(.2); z += .2
		if not (H.fenster is Dialogfenster): pruef(false, "Nacht: kein Gespraech vor »%s«" % t); return
		await get_tree().process_frame; var k: Button = null
		for b in H.fenster._a.get_children(): if b.text.contains(t): k = b
		if k == null: pruef(false, "Nacht: %s/%s ohne »%s«" % [H.fenster.id, H.fenster.knoten, t]); return
		k.pressed.emit(); await w(.3)

func _abend(flaggen: Array, dinge := [], attr := {}) -> void:
	H._raeume(); start({"kraft": 5, "flink": 6, "auge": 6, "kopf": 5, "stimme": 5}.merged(attr, true)); H.reise_an("alex"); await w(.8)
	for f in ["hatice_getroffen", "krause_getroffen"] + flaggen: Spiel.flaggen[f] = true
	for d in dinge: Spiel.gib(d, 1, true)
	Spiel.quests["zaehler"] = 1; Spiel.quests["nacht"] = 1; pruef(Nacht.steht_aus(), "Nacht steht aus"); Spiel.wirke(["ruhe"]); await w(4)

func _morgen(ausgang: String, extra: Array = []) -> void:
	var z := 0.0
	while not Spiel.f("nacht_vorbei") and z < 40: await w(.3); z += .3
	await w(4); pruef(Spiel.f("nacht_vorbei") and Spiel.f(ausgang), "Ausgang " + ausgang); pruef(H.karte != null and H.karte.ort == "alex" and not H.offen() and _figur("hatice") != null, "Morgen nach " + ausgang)
	for e: String in extra: pruef(Spiel.pruefe([e]), "%s: %s" % [ausgang, e])
	pruef((_figur("nudel") == null) == Spiel.f("kalle_weg"), "Kalle nach " + ausgang)
	await _hin("hatice"); await reden("hatice", []); pruef(H.fenster is Dialogfenster and H.fenster.knoten.begins_with("morgen"), "Hatice am Morgen: " + (H.fenster.knoten if H.fenster is Dialogfenster else "-")); pruef(Spiel.f("boot_frei") and Spiel.quest("nacht") == 9, "Boot frei nach " + ausgang)
	H.schliesse(); print("NACHT ", ausgang, " ok, Leben ", Spiel.hp, " Stunden ", Spiel.stunden, " Watt ", Spiel.geld)

func nacht() -> void:
	# Das Boot: verschlossen, geknackt, bestochen
	start(); H.reise_an("alex"); await w(.8); H.seekarte(); await w(.2); pruef(not H.offen() and H.fahrt == null, "Ohne Hatice kein Boot")
	await _hin("hatice"); await reden("hatice", ["Nein. Ich", "Ich finde", "Warum legt", "von allein", "Jemand hier"]); pruef(Nacht.steht_aus() and Spiel.f("n_filter"), "Hatice weicht aus")
	H.seekarte(); await w(.2); pruef(H.fenster is Dialogfenster and H.fenster.id == "n_boot", "Kette"); H.schliesse()
	Spiel.bonus["mechanik"] = 60; H.seekarte(); await _antwort(["Schloss knacken", "Noch nicht"]); pruef(Spiel.f("boot_frei"), "Kette auf")
	H.seekarte(); await _antwort(["Ablegen", "Fahren."]); await w(.6); pruef(is_instance_valid(H.fahrt) and Spiel.f("nacht_allein") and Spiel.f("kalle_weg"), "Ohne dich gefahren"); H.an_land()
	Spiel.flaggen["boot_frei"] = true; H.reise_an("alex"); await _morgen("nacht_allein", ["kalle_weg"])
	# Vorbereitung bei allen
	start({"kraft": 5, "flink": 5, "auge": 5, "kopf": 7, "stimme": 8}, ["reden", "mechanik"]); Spiel.geld = 200; H.reise_an("alex"); await w(.8); Spiel.flaggen["dieb_geloest"] = true; Spiel.flaggen["stulle_getroffen"] = true; Spiel.flaggen["musik_an"] = true; Spiel.flaggen["rosa_getroffen"] = true
	await _hin("hatice"); await reden("hatice", ["Nein. Ich", "Ich finde", "Warum legt", "von allein", "Jemand hier"])
	await _hin("krause"); await reden("krause", ["Gute Fahrt"]); await reden("krause", ["Heute Nacht legt", "zuerst", "komme wieder"]); await reden("krause", ["wirklich mit Lore", "Kommt er", "Bleiben Sie"]); pruef(Spiel.f("n_pakt") and Spiel.f("n_summt"), "Krause sagt es")
	await _hin("linh"); await reden("linh", ["Aschelunge", "Und ich", "Danke, Doktor", "Dieses Glas", "verstecken", "Wer hat hier", "heute noch"]); pruef(Spiel.hat("aschetee") and Spiel.f("weiss_kalle"), "Voss")
	await _hin("nudel"); await reden("kalle", ["Ein andermal"]); await reden("kalle", ["saubere", "niemandem"] if false else ["Du hast eine", "niemandem"]); pruef(Spiel.f("n_kalle"), "Kalle gewarnt")
	await _hin("stulle"); await reden("stulle", ["alle Lampen", "Dieb gefunden", "Du rettest"]); pruef(Spiel.f("n_licht"), "Lampen")
	await _hin("bar1"); await reden("rosa", ["B 7, immer", "Danke, Rosa"]); pruef(Spiel.f("n_lied"), "Lied")
	await _hin("zange"); await reden("zange", ["andermal"]); await reden("zange", ["durch Stahl", "Abgemacht. (25"]); pruef(Spiel.hat("kabelschere"), "Schere")
	await _hin("milo"); await reden("milo", ["Warum sind", "Ohren zu"])
	await _hin("bolle"); await reden("bolle", ["Ich muss weiter"]); await reden("bolle", ["aus dem Wasser", "Danke"]); pruef(Spiel.f("n_wachen"), "Wachen")
	await _hin("hatice"); await reden("hatice", ["Lore Krause", "Und dieses Jahr", "Quittung", "Heute fragt"]); pruef(Spiel.hat("pakt") and Spiel.f("n_hatice"), "Quittung")
	await reden("hatice", ["Ich bin so weit", "Hinausgehen"]); await w(4); await _antwort(["Aschetee", "Auf den Platz", "Jetzt, Stulle", "Kabelschere", "geklopft"]); await _morgen("nacht_vertrieben", ["!kalle_weg", "abh_schlauch"])
	# Die anderen Ausgaenge
	await _abend(["n_tee_da", "n_kalle"], ["aschetee"]); await _antwort(["Aschetee", "Auf den Platz", "hustend", "geht zurück"]); await _morgen("nacht_getaeuscht", ["!kalle_weg"])
	await _abend(["n_tee_da"], ["aschetee"]); await _antwort(["Aschetee", "Auf den Platz", "hustend", "Nichts sagen", "Schwarz"]); await _morgen("nacht_getaeuscht", ["kalle_weg"])
	await _abend(["n_lied", "n_pakt"]); await _antwort(["Auf den Platz", "Musik", "Lore?", "Heinz", "raus", "Handschuh"]); await _morgen("nacht_erkannt", ["lore_erkannt", "hat:handschuh:1", "!kalle_weg"])
	await _hin("krause"); await reden("krause", ["Es war Lore", "Genau"]); pruef(Spiel.f("krause_weiss"), "Krause weiss es")
	await _abend(["n_lied"]); await _antwort(["Auf den Platz", "Musik", "nach Hause", "nachsehen"]); await _morgen("nacht_abgewiesen")
	await _abend([], ["pakt"]); await _antwort(["Auf den Platz", "Wer schickt", "Welcher", "Quittung", "Zeit"]); await _morgen("nacht_abgewiesen", ["!hat:pakt:1", "weiss_bestellt"])
	await _abend(["weiss_kalle"]); await _antwort(["Auf den Platz", "der Koch", "Wegsehen"]); await _morgen("nacht_verkauft", ["kalle_weg", "kalle_verraten"])
	await _abend([], [], {"flink": 9}); await _antwort(["Krauses Bus", "Liegen bleiben", "Warten"]); await _morgen("nacht_versteckt", ["kalle_weg"])
	await _abend(["n_kalle"], [], {"flink": 9}); await _antwort(["Krauses Bus", "Liegen bleiben", "Ausatmen"]); await _morgen("nacht_versteckt", ["!kalle_weg"])
	await _abend([]); await _antwort(["Auf den Platz", "Ich komme mit", "Licht folgen", "Ist da jemand", "von uns", "Woher", "Ausgang", "Scheibe einschlagen" if false else "Atem anhalten", "Schwimmen"]); await _morgen("nacht_geholt", ["weiss_elf", "weiss_liste", "!kalle_weg"])
	await _abend([], [], {"kraft": 8}); await _antwort(["Auf den Platz", "Ich komme mit", "Licht folgen", "Sofort", "Riegel", "Schwimmen"]); await _morgen("nacht_geholt")
	await _abend([], [], {"stimme": 9}); await _antwort(["Auf den Platz", "Ich komme mit", "Licht folgen", "Ist da jemand", "Wasser stehen", "freiwillig", "Luke geht"]); await _morgen("nacht_geholt", ["wort_gegeben"])
	# Wer sich nur versteckt haelt, erlebt es von weitem
	await _abend([]); await _antwort(["Auf den Platz"]); await w(5); Spiel.schleicht = true; H.karte.strippe.weg.clear(); H.karte.setze_ab("hotel1"); H.karte.get_node("Nacht")._zeit = 99.0
	await _antwort(["Nichts tun", "Warten"]); await _morgen("nacht_versteckt", ["kalle_weg"])

func nachtkampf() -> void:
	var lauf := [["allein, Anfang", [], [], {}, 0], ["Hinterhalt", ["n_hinterhalt"], [], {}, 0], ["Licht", ["n_blind"], [], {}, 0], ["mit Wachen", ["n_wachen"], [], {}, 0], ["Licht und Wachen", ["n_blind", "n_wachen"], ["tran", "tran"], {}, 0], ["stark, Stufe 3", [], ["tran", "tran", "kette"], {"kraft": 8}, 3], ["Schuetze, Stufe 3", [], ["nagler", "tran", "tran"], {"auge": 9}, 3], ["alles", ["n_blind", "n_wachen"], ["tran", "tran", "kette"], {"kraft": 7}, 3]]
	for l in lauf:
		var siege := 0; var runden := 0; var geholt := 0
		for i in 6:
			await _abend(l[1].filter(func(f): return not f in ["n_blind", "n_hinterhalt"]), l[2], l[3])
			if l[4] > 0: Spiel.stufe = l[4]; Spiel.bonus["nahkampf"] = 40; Spiel.bonus["schiessen"] = 45; Spiel.hp = Spiel.max_hp(); if Spiel.hat("kette"): Spiel.ausruesten("kette")
			if Spiel.hat("nagler"): Spiel.ausruesten("nagler"); Spiel.gib("naegel", 60, true)
			for f in l[1]: Spiel.flaggen[f] = true
			await _antwort(["Auf den Platz"]); await w(4); H.karte.kampf.schnell = true; H.karte.strippe.hp = Spiel.hp
			var z := 0.0
			while not (H.fenster is Dialogfenster) and z < 60: await w(.2); z += .2
			await _antwort(["(Angreifen"]); await w(.2); pruef(H.karte.kampf.aktiv, "Bosskampf " + l[0])
			var k: Kampf = H.karte.kampf; var s := await boss_bot(k); runden += k.runde; z = 0.0
			while not (H.fenster is Dialogfenster) and z < 40: await w(.2); z += .2
			if H.fenster is Dialogfenster and H.fenster.id == "abholer" and H.fenster.knoten == "knie": siege += 1; await _antwort([["Geh. Und", "danke gesagt"], ["Helm öffnen", "Wer sind", "schließen"], ["Es zu Ende", "schließen"]][i % 3]); await w(3); pruef(Spiel.f("nacht_vertrieben") and Spiel.f("nacht_vorbei"), "Sieg fuehrt zum Morgen")
			elif H.fenster is Dialogfenster and H.fenster.id == "glocke": geholt += 1; await _antwort(["Sofort", "Atem anhalten", "Schwimmen"]); await w(3); pruef(Spiel.f("nacht_geholt") and Spiel.f("nacht_vorbei"), "Niederlage fuehrt in die Glocke")
			else: pruef(false, "Nach dem Kampf passiert nichts: " + l[0])
		print("BOSS ", l[0], ": ", siege, "/6 Siege, ", geholt, " geholt, ", runden / 6, " Runden")

## Spielt klug: um ihn herum, dann in den Ruecken
func boss_bot(k: Kampf) -> bool:
	var L: Figur = H.karte.strippe; var r := 0
	while is_instance_valid(H.karte) and k.aktiv:
		if k.am_zug == L and not k.beschaeftigt and not L.tot:
			var z: Array = k.reihe.filter(func(f): return is_instance_valid(f) and f.feindlich and not f.tot)
			if z.is_empty(): await get_tree().process_frame; continue
			var b: Figur = z[0]
			if Spiel.hp < Spiel.max_hp() * .45 and Spiel.hat("tran") and L.ap >= 2: k.heile_im_kampf("tran"); await get_tree().process_frame; continue
			var fern := int(Daten.GEGENSTAENDE[Spiel.waffe].rw) > 2
			if Boss.hinten(L, b) and k.warum_nicht(b) == "": k.art = "gezielt" if L.ap >= k.waffe_ap() + 2 else "normal"; k.zone = "flasche"; await k.greife_an(b); k.art = "normal"
			else:
				var best := L.zelle; var bw := 1e9; var alt := L.zelle
				for q: Vector2i in k.reichweite:
					var d := Karte.abstand(q, b.zelle); L.zelle = q; var h := Boss.hinten(L, b); L.zelle = alt
					if d > (8.0 if fern else 1.6) or not H.karte.sicht(q, b.zelle): continue
					var w_: float = k.reichweite[q] + (0.0 if h else 20.0)
					if w_ < bw: bw = w_; best = q
				if best == alt:
					var p: Array = H.karte.astar.get_id_path(L.zelle, b.zelle)
					for q in p: if k.reichweite.has(q): best = q
				if best != alt and L.ap >= 2 and not (k.warum_nicht(b) == "" and bw > 15): await k.klick(best, null)
				elif k.warum_nicht(b) == "": await k.greife_an(b)
				else: k.beende_zug()
		r += 1; if r > 12000: pruef(false, "Bosskampf haengt"); k.aktiv = false; return false
		await get_tree().process_frame
	return is_instance_valid(L) and not L.tot

func nachtbilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	await _abend(["n_wachen", "n_licht", "n_lied", "n_pakt", "weiss_kalle"], ["pakt", "kabelschere"]); await foto("anfang")
	await _antwort(["Auf den Platz"]); await w(2.6); await foto("kommt"); await w(5); await foto("geht")
	var z := 0.0
	while not (H.fenster is Dialogfenster) and z < 60: await w(.2); z += .2
	await w(1.6); await foto("gespraech"); await _antwort(["Jetzt, Stulle"]); await w(.4); await foto("licht"); await _antwort(["Zuschlagen"]); await w(1.5); await foto("kampf")
	var k: Kampf = H.karte.kampf; k.art = "gezielt"; k.zonenwahl.emit(H.karte.figuren.filter(func(f): return f.id == "abholer")[0]); await w(.3); await foto("zonen"); k.beende_zug(); await w(6); await foto("kampf2")
	Boss.knie(k, H.karte.figuren.filter(func(f): return f.id == "abholer")[0]); k.am_zug = null; k.beschaeftigt = false; await w(5); await foto("knie"); await _antwort(["Helm öffnen"]); await w(1.5); await foto("helm"); await _antwort(["Lore?"]); await w(1.5); await foto("lore")
	await _abend([]); await _antwort(["Auf den Platz", "Ich komme mit", "Licht folgen"]); await w(3); await foto("glocke"); await _antwort(["Ist da jemand"]); await w(2); await foto("intendantin")

func nachtfall() -> void:
	for art in ["leben", "haken"]:
		await _abend([]); await _antwort(["Auf den Platz"]); await w(4); H.karte.kampf.schnell = art == "leben"
		await _antwort(["(Angreifen"]); await w(.2); var k: Kampf = H.karte.kampf; var L: Figur = H.karte.strippe; var b: Figur = H.karte.figuren.filter(func(f): return f.id == "abholer")[0]
		if art == "haken": L.hp = 900; Spiel.hp = 900; b.set_meta("griffe", 2); Spiel.attr.kraft = 1; Spiel.attr.flink = 1
		else: L.hp = 3; Spiel.hp = 3
		var t := 0.0
		while t < 60 and k.aktiv:
			if k.am_zug == L and not k.beschaeftigt:
				if art == "haken" and Karte.abstand(L.zelle, b.zelle) < 4: L.zelle = H.karte.freie_zelle(b.zelle + Vector2i(6, 0), b.zelle); L.position = H.karte.mitte(L.zelle)
				k.beende_zug()
			await w(.1); t += .1
		print(art, " aus nach ", t, " tot ", L.tot, " griffe ", b.get_meta("griffe", 0)); t = 0.0
		while t < 30 and not (H.fenster is Dialogfenster): await w(.2); t += .2
		print("  Fenster nach ", t, ": ", H.fenster, " ", H.fenster.id if H.fenster is Dialogfenster else "", " blende ", H.blende.color.a); pruef(H.fenster is Dialogfenster and H.fenster.id == "glocke", "Glocke nach " + art)
		await _antwort(["Sofort", "Atem anhalten", "Schwimmen"]); await _morgen("nacht_geholt")

# --- Wenn jemand stirbt, der gebraucht wird ----------------------------------------------
func _toete(marke: String) -> Figur:
	var f := _figur(marke); pruef(f != null, "nicht da: " + marke); if f == null: return null
	H.schliesse(); await _hin(marke); var k: Kampf = H.karte.kampf; k.schnell = true; Spiel.hp = 9000; H.karte.strippe.hp = 9000
	k.provoziere(f); await w(.1); f.hp = 1; k._schade(f, 99, H.karte.strippe, false); k.aktiv = false; k.am_zug = null; k.beschaeftigt = false; k.beendet.emit(true); await w(.4); H.schliesse(); return f

func tode() -> void:
	# 1. Hatice stirbt am Abend, waehrend das Boot noch an der Kette haengt. Keine Fertigkeit, kein Geld
	start({"kraft": 4, "flink": 4, "auge": 4, "kopf": 2, "stimme": 2}, [], "zaeh"); Spiel.geld = 0; H.reise_an("alex"); await w(.8)
	await _hin("hatice"); await reden("hatice", ["Nein. Ich", "Ich finde", "Bis morgen"]); await _hin("nudel"); await reden("kalle", ["Hilfe brauchen", "schon weg"]); await _hin("bar1"); await reden("rosa", ["Musiktruhe", "höre mich"])
	for q in ["suppen", "musik"]: pruef(Spiel.quest(q) == 1, "Auftrag " + q)
	var f: Figur = await _toete("hatice"); var d: Array = f.beute.map(func(b): return b[0]); print("Hatice traegt: ", d); pruef("bootsschluessel" in d and "pakt" in d, "Nachlass Hatice")
	print("Auftraege danach: ", Spiel.quests); pruef(Spiel.quest("suppen") == 8 and Spiel.quest("musik") == 8, "Auftraege am Alex gescheitert"); pruef(Spiel.quest("nacht") == 1, "Nacht steht noch aus"); pruef(Spiel.quest("zaehler") == 1 and not Spiel.quest("juno") == 8, "Hauptweg offen")
	H.reise_an("alex"); await w(.8); await _hin("kapsel"); H.karte._benutzt("kapsel"); await w(.3); await _antwort(["Luke zuziehen"]); await w(4); await _antwort(["Auf den Platz", "Ich komme mit", "Licht folgen", "Sofort", "Atem anhalten", "Schwimmen"]); await w(5)
	pruef(Spiel.f("nacht_vorbei") and Spiel.f("boot_frei") and Spiel.quest("nacht") == 9, "Nacht ohne Hatice endet sauber"); H.seekarte(); await w(.4); pruef(is_instance_valid(H.fahrt), "Boot faehrt ohne Hatice"); H.an_land()
	# 2. Weiter bis zum Ende, obwohl am Alex keiner mehr redet
	H.karten_ereignis("f_funkturm"); await _antwort(["Wärterhäuschen", "Nächster Halt"]); await w(.3); pruef(Spiel.kennung(), "Kennung ohne Krause und Juno"); H.schliesse()
	H.reise_an("teufelsberg"); await w(.8); await reden("horcher", ["Was ist der Schirm", "Dann schalte", "Ich warne"]); await reden("horcher", ["niemand mehr da", "Schalte den Schirm", "Ja. Schalte"]); await w(3); await ende("auf")
	# 3. Zorn ohne Hatices Tod: ein Passant genuegt
	H._raeume(); start(); H.reise_an("alex"); await w(.8); await _hin("hatice"); await reden("hatice", ["Nein. Ich", "Ich finde", "Bis morgen"]); await _hin("nudel"); await reden("kalle", ["Hilfe brauchen", "schon weg"]); await _toete("frau1")
	pruef(Spiel.quest("suppen") == 8 and "kalle" in Spiel.stumme() and not Spiel.f("kalle_tot"), "Ein Mord, und der Alex schweigt"); H.seekarte(); await _antwort(["Ablegen", "Fahren."]); await w(.6); pruef(is_instance_valid(H.fahrt) and Spiel.quest("nacht") == 9, "Abfahrt nach dem Mord"); H.an_land()
	Spiel.flaggen["losung"] = true; H.reise_an("teufelsberg"); await w(.8); await reden("horcher", ["Was ist der Schirm", "Dann schalte", "Ich warne"]); await reden("horcher", ["hört mir niemand", "Ich brauche noch"])
	# 4. Juno stirbt, der Chip bleibt; Edda stirbt, die Erde bleibt; Horcher stirbt
	H._raeume(); start(); Spiel.wirke(["quest:zaehler:1", "quest:juno:1", "quest:erde:1", "set:hatice_getroffen", "set:boot_frei", "quest:nacht:1"]); Spiel.flaggen["nacht_vorbei"] = true
	H.reise_an("oberbaum"); await w(.8); f = await _toete("juno"); if f: pruef(f.beute.any(func(b): return b[0] == "chip"), "Chip bei Juno"); pruef(Spiel.quest("juno") == 8, "Junoauftrag gescheitert")
	H.reise_an("kuppel"); await w(.8); f = await _toete("edda"); H.karte._benutzt("beet"); pruef(Spiel.hat("erde") and Spiel.quest("erde") == 9, "Erde ohne Edda")
	# 5. Kalle ist tot, bevor die Nacht kommt: Niemand macht mehr auf
	await _abend(["kalle_tot"], [], {"flink": 9}); await _antwort(["Krauses Bus", "Liegen bleiben", "Ausatmen"]); await w(4); pruef(not Spiel.f("kalle_weg") and Spiel.f("nacht_versteckt"), "Toter Kalle wird nicht geholt")
	await _abend(["krause_tot", "n_pakt", "n_lied"]); await _antwort(["Auf den Platz", "Musik", "Lore?", "Heinz ist tot", "raus", "Handschuh"]); await w(4); pruef(Spiel.f("nacht_erkannt"), "Lore ohne Krause")
	pruef(Nachlass.nennt_tote("Opa Krause putzt jeden Morgen den Sitz.") and not Nachlass.nennt_tote("Zweitausendeinundfünfzig: Lore Krause."), "Abspann nennt keine Toten")
	# 6. In der Welt: eine beteiligte Person faellt aus
	H._raeume(); welt_start({"kraft": 6, "flink": 6, "auge": 6, "kopf": 6, "stimme": 6}, ["reden"], "zaeh"); H.reise_an("rio"); await w(1.2); Spiel.wirke(["quest:sy_wagen:1"]); pruef(Spiel.quest("sy_wagen") == 1, "Rio-Auftrag"); await _toete(_marke_von("onca")); print("Rio: ", Spiel.quests); pruef(Spiel.quest("sy_wagen") == 8, "Rio-Auftrag scheitert")

	# 7. Istanbul ohne Fertigkeiten: ein Mord, die Stadt schweigt, das Pult geht nur noch mit Gewalt auf
	H._raeume(); welt_start({"kraft": 4, "flink": 4, "auge": 4, "kopf": 2, "stimme": 2}, [], "zaeh"); H.reise_an("istanbul"); await w(1.2); pruef(not Spiel.aufbrechbar("istanbul"), "ohne Mord keine Gewalt")
	var opfer: Array = H.karte.figuren.filter(func(x): return Daten.FIGUREN.get(x.id, {}).get("grp", "") == "istanbul" and not Daten.FIGUREN[x.id].get("kind", false)); await _toete(opfer[0].marke); pruef(Spiel.aufbrechbar("istanbul"), "nach dem Mord Gewalt moeglich"); Spiel.hp = 60; await _hin("station"); H.karte._benutzt("station"); await w(.3); await _antwort(["Klappe aufhebeln", "Aufstehen", "trotzdem freigeben", "FREI", "Weiter"]); await w(.5)
	pruef(Spiel.f("istanbul_offen") and Spiel.quest("istanbul") == 9 and Spiel.hp > 0, "Pult mit Gewalt")

func _marke_von(id: String) -> String:
	for f in H.karte.figuren: if f.id == id: return f.marke
	return id

# --- Akt 2 bis 4, Haus Stille -------------------------------------------------------------------
func _warte_auf(f: Callable, was: String, s := 40.0) -> bool:
	var z := 0.0
	while not f.call() and z < s: await w(.2); z += .2
	pruef(f.call(), was); return f.call()

func _ruhe(o := "") -> void: # nichts offen, nichts gesperrt
	await _warte_auf(func(): return not H.offen() and H.karte != null and not H.karte.kampf.aktiv and H.blende.color.a < .05 and (o == "" or H.karte.ort == o), "Ruhe nach dem Gespraech %s (offen %s, blende %.2f, ort %s)" % [o, H.fenster.id + "/" + H.fenster.knoten if H.fenster is Dialogfenster else str(H.fenster), H.blende.color.a, H.karte.ort if H.karte else "-"], 25)

func _berlin(o: String, flaggen: Array, dinge := {}, attr := {}, spez := {}) -> void:
	H._raeume(); start({"kraft": 5, "flink": 6, "auge": 6, "kopf": 6, "stimme": 6}.merged(attr, true)); H.reise_an(o); await w(.8)
	Spiel.flaggen.erase("angesteckt"); Spiel.flaggen.erase("ada_brief")
	for f in ["akt1", "nacht_vorbei", "boot_frei", "hatice_getroffen", "krause_getroffen"] + flaggen: Spiel.flaggen[f] = true
	for d in dinge: Spiel.gib(d, dinge[d], true)
	for s in spez: Spiel.bonus[s] = spez[s]
	for q in ["zaehler", "juno"]: Spiel.quests[q] = 1
	for g in H.karte.figuren: if g.id == "krabbe": g.feindlich = false; g.angst = true
	H.karte.gesperrt = false

func _gilt(l: Array, wo: String) -> void: for e: String in l: pruef(Spiel.pruefe([e]), "%s: %s" % [wo, e])
func _stelle(z: Vector2i) -> void: var L: Figur = H.karte.strippe; L.weg.clear(); L.zelle = H.karte.freie_zelle(z); L.position = H.karte.mitte(L.zelle)

func akte() -> void:
	var nur := OS.get_cmdline_user_args(); var teil: String = nur[1] if nur.size() > 1 else ""
	if teil in ["", "tor"]:
		for l in [["tausch", {"zelle": 4}, {}, ["genauer", "zurücktreten", "Vier Energiezellen", "leise gehen"], ["gm_freund", "gm_vorbei", "hat:spiegelkern:1", "quest:tor:9"]],
			["klau", {}, {"schleichen": 60}, ["genauer", "zurücktreten", "Von hinten", "Nicht umdrehen"], ["gm_kalt", "gm_vorbei", "hat:spiegelkern:1"]],
			["fisch", {"fisch": 3, "zelle": 4}, {}, ["genauer", "zurücktreten", "Spur aus Fisch", "Energiezellen dalassen", "leise gehen"], ["gm_freund", "!hat:fisch:1"]],
			["sturz", {}, {"mechanik": 60}, ["genauer", "zurücktreten", "Bolzen", "Den Kern nehmen", "Weggehen"], ["gm_tot", "quadriga_liegt"]],
			["warten", {}, {}, ["genauer", "zurücktreten", "Warten, bis", "Alles lassen"], ["!gm_vorbei"]]]:
			await _berlin("quadriga", [], l[1], {}, l[2]); H.karte._benutzt("quadriga"); await _antwort(l[3]); await _ruhe("quadriga"); _gilt(l[4], "tor " + l[0]); H.karte._benutzt("quadriga"); await w(.3); pruef(H.offen() == not Spiel.f("gm_vorbei"), "Quadriga danach"); H.schliesse(); print("AKT tor/", l[0])
		for sieg in [true, false]:
			await _berlin("quadriga", []); H.karte._benutzt("quadriga"); await _antwort(["Zugreifen", "(Kämpfen"]); await _boss(sieg)
			await _antwort(["Kern nehmen. Den Rest", "(Gehen"] if sieg else ["Hinauskriechen", "Weitergehen"]); await _ruhe("quadriga"); _gilt(["gm_vorbei", "hat:spiegelkern:1"] if sieg else ["gm_nest", "!gm_vorbei"], "tor kampf %s" % sieg); print("AKT tor/kampf ", sieg)
	if teil in ["", "kiel"]:
		for l in [["reden", ["juno_frei"], {"reden": 60}, ["Benzin", "umsehen", "Vierzehn Batterien", "Dann sagst", "hinuntergehen"], ["kiel_bleibt", "quest:meuterei:2"], "oberbaum"],
			["kabel", ["juno_frei", "vesna_freund"], {}, ["Benzin", "umsehen", "Das Kabel", "bevor sie"], ["kiel_bleibt"], "oberbaum"],
			["herz", ["juno_frei"], {"hacken": 60}, ["Benzin", "umsehen", "Herz läuft", "Den Finger liegen", "vom Knopf"], ["kiel_tot"], "oberbaum"],
			["boot", ["juno_frei"], {"schleichen": 60}, ["Benzin", "umsehen", "Ich komme mit", "Nicht umdrehen"], ["kiel_macht"], "fahrt"],
			["sprung", ["juno_frei"], {}, ["Benzin", "umsehen", "Ins Wasser", "Schwimmen"], ["kiel_macht"], "fahrt"],
			["liefern", ["juno_frei"], {}, ["Benzin", "umsehen", "Liefere mich", "Mitgehen", "Anselm", "Ich hole dich", "Woher?", "nicht in Haus Stille", "Überlegen", "Und die anderen", "Luft an", "umdrehen", "komme mit", "Augen schließen", "Zuhören", "Nein.", "Ausschalten"], ["kiel_geliefert", "anselm_mit", "ab2_geholt", "angebot_nein"], "fahrt"]]:
			await _berlin("oberbaum", l[1], {}, {}, l[2]); await H.seekarte(); await _antwort(l[3])
			if l[5] == "fahrt": await _warte_auf(func(): return is_instance_valid(H.fahrt) and not H.offen(), "auf dem Wasser nach " + l[0]); H.an_land()
			else: await _ruhe(l[5])
			_gilt(["kiel_vorbei"] + l[4], "kiel " + l[0]); print("AKT kiel/", l[0])
		await _berlin("oberbaum", ["juno_frei", "bruecke_frei", "kiel_vorbei"], {"draht": 8}); Spiel.quests["meuterei"] = 2; H.karte.aktualisiere_feinde(); await reden("vesna", ["Pontons"]); await _antwort(["Ehre"]); _gilt(["vierzehn_neu", "quest:meuterei:9"], "Vesna danach")
		for sieg in [true, false]:
			await _berlin("oberbaum", ["juno_frei"]); await H.seekarte(); await _antwort(["Benzin", "umsehen", "Vesna! Wir zwei", "(Kämpfen"]); await _boss(sieg)
			if sieg: await _antwort(["Verschwinde"]); await _antwort(["("]); await _ruhe("oberbaum"); _gilt(["kiel_vorbei"], "kiel kampf")
			else: await _antwort(["Anselm"]); _gilt(["kiel_vorbei", "kiel_geliefert"], "kiel verloren"); H.schliesse()
			print("AKT kiel/kampf ", sieg)
	if teil in ["", "ida"]:
		await _berlin("kuppel", ["edda_getroffen", "edda_belohnt"]); Spiel.quests["kuppel"] = 9; H.karte.aktualisiere_feinde(); await reden("gaertner1", ["müde", "Ich sehe nach"]); await _ruhe("kuppel"); await reden("edda", ["hintersten Beet", "Ich gehe hinunter"]); _gilt(["ida_gehoert", "quest:unterlicht:1"], "Edda"); await _ruhe("kuppel")
		for l in _ida_wege():
			await _berlin("kuppel", ["edda_getroffen", "edda_belohnt", "ida_gehoert", "ida_edda", "ida_lampen"], {}, {}, l[1]); Spiel.quests["kuppel"] = 9; Spiel.quests["unterlicht"] = 1; H.karte.aktualisiere_feinde()
			H.karte._benutzt("beet"); await _antwort(l[2]); await _ruhe("kuppel"); _gilt(l[3], "ida " + l[0]); print("AKT ida/", l[0])
		for sieg: bool in [true, false]:
			await _berlin("kuppel", ["edda_belohnt", "ida_gehoert"]); Spiel.quests["kuppel"] = 9; H.karte.aktualisiere_feinde(); H.karte._benutzt("beet"); await _antwort(["Hinuntersteigen", "mit dir passiert", "Willst du hier", "Überlegen", "Lampen zerschlagen", "Anfangen"]); await _boss(sieg); await _warte_auf(func(): return H.fenster is Dialogfenster, "Gespraech nach dem Kuppelkampf")
			await _durch(); await _ruhe("kuppel"); _gilt(["ida_vorbei"] if sieg else [], "ida kampf"); print("AKT ida/kampf ", sieg, " ", Spiel.flaggen.keys().filter(func(f): return f.begins_with("ida_") or f == "ernte_tot"))
	if teil in ["", "rauschen"]:
		await _berlin("quadriga", ["gm_vorbei", "ida_vorbei"]); H.reise_an("quadriga"); await _antwort(["Wer ist da", "ausatmen", "Sehr lange", "Anselm"]); await _ruhe("quadriga"); _gilt(["angesteckt", "rs_reden", "min:rauschen:50", "quest:kanal9:1"], "rauschen")
		Spiel.speichern(H.karte.strippe.zelle); var rv: int = Spiel.rauschen; Spiel.rauschen = 0; Spiel.laden(); pruef(rv >= 50 and Spiel.rauschen == rv, "Rauschen gespeichert %d %d" % [rv, Spiel.rauschen])
		H.reise_an("alex"); await w(1.0); Spiel.flaggen["linh_getroffen"] = true; await _hin("linh"); await reden("linh", ["Ich huste", "leiser machen", "besorge"]); Spiel.gib("schaltung", 3, true); Spiel.gib("draht", 4, true); await reden("linh", ["Hier sind Schaltkreise", "Danke, Linh"]); _gilt(["hat:daempfer:1", "quest:rauschen:9"], "Daempfer")
		for f in ["nacht_erzaehlt", "hatice_morgen"]: Spiel.flaggen[f] = true
		await _hin("hatice"); await reden("hatice", []); await _durch(); await reden("hatice", ["Kanal 9", "Danke"]); await _hin("kapsel"); H.karte._benutzt("kapsel"); await _antwort(["Weiterhören", "Ausschalten"]); _gilt(["weiss_stille"], "Ada"); await _ruhe("alex")
		H.fahre(); await w(.4); pruef(H.fahrt.orte().has("f_glocke") if H.fahrt.has_method("orte") else true, "Glocke auf der Karte"); H.karten_ereignis("f_glocke")
		await _antwort(["Zuhören", "Ich bin hier", "Woher wussten", "nicht in Haus", "Überlegen", "zwischen uns", "Luft an", "umdrehen"]); await _antwort(["Kämpfen"]); await _boss(true); await _antwort(["Beide Hebel", "zum Boot", "Draußen bleiben", "Leise gehen", "Tür zumachen", "Zuhören", "Und was", "Nein", "Ausschalten"]); await w(1.0)
		_gilt(["lore_frei", "angebot_nein", "anselm_mit", "anselm_gedeckt"], "Lore"); H.reise_an("alex"); await w(1.0); pruef(_figur("anselm") != null, "Anselm am Alex"); await _hin("krause"); await reden("krause", ["Fahren Sie"]); await _hin("anselm"); await reden("anselm", []); await _durch(); print("AKT rauschen")
	if teil in ["", "chor"]:
		for l in [["horst", ["horcher_wahr", "horcher_getroffen"], {}, ["umsehen", "Horcher! Sag", "Warten", "Ton merken"], ["chor_frei", "frequenz"]], ["oma", ["gm_freund"], {}, ["umsehen", "sehr Großes", "Danke, Oma"], ["chor_frei"]], ["regler", [], {"hacken": 60}, ["umsehen", "Verstärker", "Zum Hebel"], ["chor_aus"]], ["aushalten", [], {}, ["umsehen", "aushalten", "abnehmen"], ["chor_in_dir", "frequenz"]], ["kampf", [], {}, ["umsehen", "freikämpfen", "Trotzdem"], []], ["verloren", [], {}, ["umsehen", "freikämpfen", "Trotzdem"], ["chor_in_dir"]]]:
			await _berlin("teufelsberg", ["angesteckt", "losung", "wissen_himmel", "evakuiert"] + l[1], {}, {}, l[2]); Spiel.quests["zaehler"] = 3; H.karte.aktualisiere_feinde(); Spiel.wirke(["ende:auf"]); await _antwort(l[3])
			if l[0] == "kampf": await _boss(true); await _antwort(["Geh zur", "Warten, bis", "Es wird gut"])
			if l[0] == "verloren": await _boss(false); await _antwort(["Aufstehen"])
			await _warte_auf(func(): return H.fenster is Schlussbilder, "Schluss nach dem Chor " + l[0]); _gilt(["chor_vorbei", "quest:chor:9"] + l[4], "chor " + l[0]); print("AKT chor/", l[0])
		await _berlin("teufelsberg", ["angesteckt", "losung", "wissen_himmel", "evakuiert", "gm_freund", "juno_heim", "horcher_getroffen"]); Spiel.wirke(["ende:langsam"]); await _antwort(["umsehen", "sehr Großes", "Danke, Oma", "Horcher, noch", "Sonntag"]); await _warte_auf(func(): return H.fenster is Schlussbilder, "Schluss langsam"); _gilt(["stuhl_horcher"], "Stuhl")

## Antwortet, bis ein Kampf beginnt oder nichts mehr offen ist: immer die erste Antwort, die kaempfen will, sonst die erste
func _bis_kampf() -> void:
	for i in 14:
		await w(.3); if H.karte.kampf.aktiv: return
		if not (H.fenster is Dialogfenster): await w(1.0); if not (H.fenster is Dialogfenster): return
		var b: Array = H.fenster._a.get_children(); var k: Button = b[0]
		for x in b: if "ampf" in x.text or "ämpf" in x.text or "erschlagen" in x.text or "greif" in x.text: k = x
		k.pressed.emit()

func _durch() -> void: # freundlich zu Ende klicken
	for i in 24:
		await w(.25)
		if not (H.fenster is Dialogfenster): await w(1.2); if not (H.fenster is Dialogfenster): return
		H.fenster._a.get_children()[randi() % H.fenster._a.get_child_count()].pressed.emit()

func _ida_wege() -> Array:
	var h := ["Hinuntersteigen", "mit dir passiert", "Willst du hier", "Überlegen"]
	return [["sitzen", {}, h + ["neben dich setzen", "Sitzen bleiben", "Edda sollte"], ["ida_frei", "quest:unterlicht:9"]], ["tuer", {"reden": 60}, h + ["Du bist nicht das Nest", "aufhelfen", "Edda sollte"], ["ida_frei"]], ["lampen", {"hacken": 60}, h + ["Tageslicht umstimmen", "Klappe offen"], ["ida_schlaeft"]], ["schnitt", {"schleichen": 60}, h + ["Hauptwurzel", "Augen schließen"], ["ida_tot"]]]

## Kaempft bis zum Sieg oder laesst sich besiegen
func _boss(sieg: bool) -> void:
	await _warte_auf(func(): return H.karte != null and H.karte.kampf.aktiv, "Bosskampf beginnt"); var k: Kampf = H.karte.kampf; if not k.aktiv: return
	k.schnell = true; var L: Figur = H.karte.strippe
	if not sieg:
		L.hp = 1; Spiel.hp = 1; var z := 0.0
		while k.aktiv and z < 90:
			if k.am_zug == L and not k.beschaeftigt: k.beende_zug()
			await w(.05); z += .05
			if is_instance_valid(L) and L.hp > 1: L.hp = 1
		pruef(not k.aktiv, "Niederlage kommt"); return
	Spiel.bonus["nahkampf"] = 80; Spiel.bonus["schiessen"] = 80; L.hp = 900; L.hp_max = 900; Spiel.hp = 900; for d in {"harpune": 1, "bolzen": 200}: if not Spiel.hat(d): Spiel.gib(d, {"harpune": 1, "bolzen": 200}[d], true)
	Spiel.waffe = "harpune"; await klug(k)

## Kennt die Regeln: Beine, Lampen, Pfeifen, Solisten
func klug(k: Kampf) -> bool: # auch ohne Wissen spielbar, aber so geht es gut
	var L: Figur = H.karte.strippe; var r := 0; var karte: Karte = H.karte
	while is_instance_valid(karte) and k.aktiv:
		r += 1; if r > 9000: pruef(false, "Kampf %s haengt, Runde %d, am Zug %s, Feinde %s" % [k.gruppe, k.runde, k.am_zug.id if k.am_zug else "-", k.reihe.filter(func(f): return is_instance_valid(f) and f.feindlich and not f.tot).map(func(f): return [f.marke, f.hp, f.zelle])]); k.aktiv = false; return false
		await get_tree().process_frame
		if not is_instance_valid(k) or not is_instance_valid(L): return false
		if k.am_zug != L or k.beschaeftigt or L.tot: continue
		var z: Array = k.reihe.filter(func(f): return is_instance_valid(f) and f.feindlich and not f.tot and not f.angst)
		var zid: String = Bosse.ZIELE.get(k.gruppe, ""); if zid != "": z = karte.figuren.filter(func(f): return f.id == zid and not f.tot)
		if k.gruppe == "chor": z = z.filter(func(f): return f.get_meta("solo", false) or f.id != "chorist")
		if Spiel.hp < Spiel.max_hp() * .45 and Spiel.hat("tran") and L.ap >= 2: k.heile_im_kampf("tran"); continue
		if z.is_empty(): k.beende_zug(); continue
		if "weich" in OS.get_cmdline_user_args() and z[0].has_meta("lad") and Karte.abstand(z[0].zelle, L.zelle) <= 3.3: # weicht der Entladung aus
			var wohin := L.zelle; var am := 99; for q: Vector2i in k.reichweite: if Karte.abstand(q, z[0].zelle) > 3.3 and k.reichweite[q] < am: am = k.reichweite[q]; wohin = q
			if wohin != L.zelle:
				if L.ap - am >= k.angriff_ap() and k.warum_nicht(z[0]) == "": await k.greife_an(z[0]); continue
				await k.klick(wohin, null); if L.zelle != wohin: await get_tree().process_frame
				if int(Daten.GEGENSTAENDE[Spiel.waffe].rw) <= 2: k.beende_zug()
				continue
		z.sort_custom(func(a, b): return Karte.abstand(a.zelle, L.zelle) < Karte.abstand(b.zelle, L.zelle)); var b: Figur = z[0]; for f in z: if k.warum_nicht(f) == "": b = f; break
		k.art = "normal"; k.zone = ""
		if b.daten.get("boss", "") == "grossmutter" and not b.zonen.has("kipp"): k.art = "gezielt"; k.zone = "bein"
		if L.ap >= k.angriff_ap() and k.warum_nicht(b) == "": await k.greife_an(b); continue
		if L.ap < k.angriff_ap(): k.art = "normal"; k.beende_zug(); continue
		var best := L.zelle; var bw := 1e9; var fern := int(Daten.GEGENSTAENDE[Spiel.waffe].rw) > 2
		for q: Vector2i in k.reichweite: var d: float = Karte.abstand(q, b.zelle) + (0.0 if karte.sicht(q, b.zelle) else 12.0) + k.reichweite[q] * .1 + (30.0 if k.feuer.has(q) else 0.0) + (absf(Karte.abstand(q, b.zelle) - 5.0) if fern else 0.0); if d < bw: bw = d; best = q
		if not karte.sicht(best, b.zelle): for q in karte.astar.get_id_path(L.zelle, b.zelle): if k.reichweite.has(q): best = q
		if best == L.zelle: k.beende_zug(); continue
		var alt := L.ap; await k.klick(best, null); if L.ap == alt: k.beende_zug()
	return is_instance_valid(L) and not L.tot

func _welt(flaggen: Array, fert := {}) -> void:
	H._raeume(); welt_start(KOPF, ["reden", "hacken"], "feinmech", fert)
	for f in flaggen: Spiel.flaggen[f] = true

func hausende() -> void:
	if OS.get_cmdline_user_args().size() < 2: await _mannschaft()
	await _hauswege()

func _mannschaft() -> void:
	# Jeder aus der Mannschaft laesst sich finden und mitnehmen oder dalassen
	for o: String in Crew.PLATZ:
		var i: String = Crew.PLATZ[o][0]; await _welt(["weiss_verkauf", "weiss_vier", "anselm_mit", "weiss_stille", "lampen_da"], {"reden": 60, "mechanik": 60}); Spiel.geld = 400; Spiel.gib("tran", 6, true); Spiel.gib("erde", 1, true); Spiel.gib("liste", 1, true); H.reise_an(o); await w(1.0)
		var f := _figur("crew_" + i); pruef(f != null, "Mannschaft da: " + i); if f == null: continue
		var platz: Vector2i = H.karte.marken["crew_" + i]; pruef(Karte.abstand(f.zelle, platz) < 5 and H.karte.erreichbar(H.karte.strippe.zelle, f.zelle), "%s erreichbar, %.1f daneben" % [i, Karte.abstand(f.zelle, platz)])
		H.karte.setze_ab(Crew.PLATZ[o][1]); await reden(i, []); var z := 0
		while not Spiel.f(i + "_mit") and z < 40:
			z += 1; await w(.2); if not (H.fenster is Dialogfenster): await reden(i, []); await w(.2)
			if not (H.fenster is Dialogfenster): break
			var b: Array = H.fenster._a.get_children(); var k: Button = b[0]; for x in b: if "mit nach Haus" in x.text or "Haus Stille" in x.text or "Komm mit" in x.text or "Türen eintreten" in x.text or "sechs Flaschen" in x.text or "komm mit" in x.text or "Komm mit" in x.text: k = x
			k.pressed.emit()
		H.schliesse(); pruef(Spiel.f(i + "_da") and Spiel.f(i + "_mit"), "%s kommt mit (%d Schritte)" % [i, z]); pruef(Crew.dabei() == [i], "dabei " + i); print("CREW ", i, " ", o, " ", f.zelle)
	for l in [["kairo", "samira", ["nicht alt ist", "Er hatte Angst", "Unter freiem", "Mach's gut"], ["jaro_da", "jaro_sand"]], ["paris", "lucien", ["Handbuch", "aufschlagen", "Buch schließen"], ["paris_kapsel", "weiss_verkauf"]]]:
		await _welt([]); H.reise_an(l[0]); await w(1.0); await reden(l[1], l[2]); _gilt(l[3], "Crew " + l[0])
	# Die Drohung waechst
	await _welt(["angebot_ja"]); H.reise_an("newyork"); await w(.6)
	for o in ["newyork", "london", "paris"]: H.reise_an(o); await w(.6); Spiel.flaggen[o + "_zugang"] = true; Spiel.wirke(["station:offen"])
	pruef(Crew.REIHE.any(func(i): return Spiel.f(i + "_geholt")), "Haus Stille holt jemanden"); print("geholt: ", Crew.REIHE.filter(func(i): return Spiel.f(i + "_geholt"))); H.reise_an("istanbul"); await _antwort(["Warum erzählen", "Ausschalten"]); _gilt(["haus_ruf1", "quest:haus:1"], "Ruf")
	for o in ["istanbul", "kairo", "dubai"]: H.reise_an(o); await w(.6); Spiel.flaggen[o + "_zugang"] = true; Spiel.wirke(["station:zu"])
	H.reise_an("mumbai"); await _antwort(["Milch", "Koordinaten"]); _gilt(["haus_einladung"], "Einladung"); pruef(Haus.erreichbar(), "Haus erreichbar")

func _hauswege() -> void: # Wege hinein und alle Enden
	var wege := [
		["zahl, langsam", ["lampen_da", "elim_da", "sanne_da", "angesteckt"], {}, 10, "offen", 10, [["h_tor", ["Klingeln", "Schuhe ausziehen"]], ["intendantin", ["Sich setzen", "Eine Minute am Tag", "Dann stehen", "Dann frage"]], ["pult", ["Langsam. Tausend", "einzige Raste", "Tove? Regen", "Lachen", "Wen. Sie", "Nach Berlin"]]], ["haus_langsam", "flug_wen", "ich_berlin", "int_steht"], {"erde": 1}, ["wen_da"]],
		["tochter, alles auf", ["frequenz"], {}, 7, "offen", 0, [["h_tor", ["Klingeln", "Schuhe ausziehen"]], ["tochter", ["Den Ton summen", "Weitersummen", "Zur Seite", "Zum Pult"]], ["pult", ["Alle Leitungen", "Griff ziehen", "Hier lebt noch", "Zuhören", "Ich. Mit der Erde"]]], ["haus_auf", "flug_du", "tochter_frei"], {"erde": 1}, []],
		["leise, zu", [], {"schleichen": 60}, 6, "zu", 0, [["h_tor", ["Wäscherei", "(Weiter"]], ["intendantin", ["stehen", "Sie haben recht", "Zum Pult"]], ["pult", ["Alles so lassen", "Griff liegen", "Hier ist nichts", "Lampe ansehen", "Niemand. Er", "Weiter. Der"]]], ["haus_zu", "funk_luege", "ich_weiter"], {}, []],
		["Luft, Leitung", [], {"mechanik": 60}, 10, "offen", 0, [["h_tor", ["Aufs Dach", "Hinuntersteigen"]], ["intendantin", ["stehen", "Ich setze mich dorthin", "Zum Pult"]], ["pult", ["ab heute sitze", "Dich setzen", "Nichts sagen", "Weiteratmen", "Nur die Erde", "Ich bleibe hier"]]], ["haus_leitung", "flug_leer"], {"erde": 1}, []],
		["Sturm", ["cass_da", "cass_mit", "ragna_da", "ragna_mit", "kalle_weg", "kalle_mit", "vierzehn_neu", "mika_geholt"], {}, 6, "offen", 0, "sturm", ["haus_auf", "haus_sturm", "flug_du", "flug_hungrig"], {}, []],
		["Gefasst", ["cass_da", "cass_mit"], {}, 6, "offen", 0, "gefasst", ["haus_gefasst", "cass_geholt"], {}, []]]
	for l in wege:
		await _welt(l[1] + l[9], l[2]); for d in l[8]: Spiel.gib(d, l[8][d], true)
		for i in l[3]: var o: String = Daten.REIHE[i]; Spiel.flaggen[o + "_" + l[4]] = true; Spiel.quests[o] = 9; if i < l[5]: Spiel.flaggen[o + "_bereit"] = true
		for f in ["haus_ruf1", "haus_ruf2", "haus_leer", "haus_einladung"]: Spiel.flaggen[f] = true
		await H.reise("hausstille"); await w(.6); pruef(H.karte != null and H.karte.ort == "hausstille" and _figur("intendantin") != null, "In Haus Stille"); pruef(H.karte.figuren.all(func(f): return not f.feindlich), "Haus friedlich")
		for m in H.karte.alle_dinge(): pruef(H.karte.dinge.has(m) and H.karte.begehbar(H.karte.marken[m]) and not H.karte.astar.get_id_path(H.karte.strippe.zelle, H.karte.marken[m]).is_empty() or H.karte.marken[m] == H.karte.strippe.zelle, "Haus-Ding erreichbar: " + m)
		if l[6] is String:
			pruef(Crew.dabei().all(func(i): return H.karte.figuren.any(func(f): return f.id == i)), "Mannschaft am Anleger"); await _antwort(["Tür eintreten", "(Kämpfen"]); print("  Mitstreiter ", H.karte.kampf.reihe.filter(func(f): return f.ist_begleiter).map(func(f): return f.id)); await _boss(l[6] == "sturm")
			if l[6] == "sturm": await _antwort(["Hingehen"]); await _ruhe("hausstille"); await reden("mika", ["Gurt lösen", "hinter mir"]); await _antwort_ding("pult", ["Alle Leitungen", "Griff ziehen", "Hier lebt", "Zuhören", "leeren Händen"])
			else: await _antwort(["Aufstehen. Jetzt", "festhalten"]); await _ruhe("hausstille"); await reden("cass", []); H.schliesse(); _gilt(l[7], l[0]); print("HAUS ", l[0]); continue
		else:
			for s in l[6]:
				if s[0] == "h_tor": await _antwort(s[1]); await _ruhe("hausstille")
				elif s[0] == "pult": await _antwort_ding(s[0], s[1])
				elif s[0] == "tochter":
					await _antwort_ding(s[0], s[1]); await _ruhe("hausstille")
				else: await reden(s[0], s[1]); await _ruhe("hausstille")
		await _warte_auf(func(): return H.fenster is Schlussbilder, "Ende " + l[0]); _gilt(l[7], l[0]); if not (H.fenster is Schlussbilder): continue
		print("HAUS ", l[0], ": ", H.fenster.bilder.size(), " Bilder, freiwillig ", Haus.freiwillige()); for b in H.fenster.bilder: pruef(b[2] != "" and not "%" in b[2] and not "@" in b[2], "Bildtext " + str(b)); print("   ", b[0], " ", b[1], " ", b[2])
		for i in 40:
			if H.fenster is Schlussbilder: H.fenster.weiter()
			await w(.05)
		await w(4); pruef(H.fenster is Titel, "Titel nach Haus Stille")

func _antwort_ding(m: String, l: Array) -> void: _stelle(H.karte.marken[m]); H.karte._benutzt(m); await _antwort(l)

func aktbilder() -> void:
	if "ab2" in OS.get_cmdline_user_args(): # zweiter Abholer: Aufladen und Entladung
		Engine.time_scale = 1.0; Strippenbild.blind = false; await _berlin("see", []); Spiel.see = "abholer"; Spiel.stufe = 14; Spiel.hp = Spiel.max_hp(); H.reise_an("see"); await w(1.5); H.karte.gesperrt = false; H.karte.kampf.beginne("abholer2"); await w(3.0)
		var ab: Figur = H.karte.figuren.filter(func(f): return f.id == "abholer")[0]; ab.hp = int(ab.hp_max * .6); ab.set_meta("lad", true); H.karte.strippe.zelle = H.karte.freie_zelle(ab.zelle + Vector2i(1, 1)); H.karte.strippe.position = H.karte.mitte(H.karte.strippe.zelle); H.karte.kampf.am_zug = ab; ab.remove_meta("lad"); Boss._entladung(H.karte.kampf, ab); await w(.12); await w(1.6); H.karte.kampf.aktiv = true; H.karte.kampf.am_zug = H.karte.strippe; ab.set_meta("lad", true); await w(.2); await foto("ab2_laedt"); Boss._entladung(H.karte.kampf, ab); await w(.12); await foto("ab2_entlaedt"); return
	Engine.time_scale = 1.0; Strippenbild.blind = false; var a := OS.get_cmdline_user_args(); var teil: String = a[1] if a.size() > 1 else ""
	if teil in ["", "berlin", "berlin2"]:
		if teil != "berlin2": await _berlin("quadriga", []); H.karte._benutzt("quadriga"); await w(1.2); await foto("tor_text"); await _antwort(["Zugreifen", "(Kämpfen"]); await w(2.0); await foto("tor_kampf")
		if teil != "berlin2":
			var g: Figur = H.karte.figuren.filter(func(f): return f.id == "grossmutter")[0]; H.karte.kamera.position = g.position; await w(.8); await foto("tor_gross"); H.karte.kampf.aktiv = false
			await _berlin("oberbaum", ["juno_frei"]); _stelle(H.karte.marken["vesna"]); await H.seekarte(); await w(1.0); await foto("kiel_text"); await _antwort(["Benzin", "umsehen", "Allein kämpfen"]); await w(4.0); await foto("kiel_kampf"); H.karte.kampf.aktiv = false
		await _berlin("kuppel", ["edda_belohnt", "ida_gehoert"]); Spiel.quests["kuppel"] = 9; _stelle(H.karte.marken["beet"]); H.karte._benutzt("beet"); await _antwort(["Hinuntersteigen"]); await w(1); await foto("ida_text"); await _antwort(["mit dir passiert", "Willst du hier", "Überlegen", "Lampen zerschlagen", "Anfangen"]); await w(3); await foto("ida_kampf"); H.karte.kampf.aktiv = false
		await _berlin("teufelsberg", ["angesteckt", "losung", "wissen_himmel"]); H.karte.aktualisiere_feinde(); _stelle(H.karte.marken["pult"]); Spiel.wirke(["ende:auf"]); await w(1.5); await foto("chor_text"); await _antwort(["umsehen", "freikämpfen", "Trotzdem"]); await w(3.0); await foto("chor_kampf"); H.karte.kampf.aktiv = false
	if teil in ["", "haus"]:
		await _welt(["cass_da", "cass_mit", "ragna_da", "ragna_mit", "mika_geholt", "ivo_geholt", "kalle_weg", "haus_drin"]); for o in Daten.REIHE.slice(0, 7): Spiel.flaggen[o + "_offen"] = true
		var s := Weltkarte.new(); s.haupt = H; H.oeffne(s); H._auf(.1); await w(1.0); s._waehle("hausstille"); await w(.5); await foto("weltkarte"); H.schliesse()
		H.reise_an("hausstille"); await w(2.0); await foto("haus_an"); _stelle(H.karte.marken["intendantin"]); await w(1.0); await foto("haus_mitte"); await reden("intendantin", []); await w(1.5); await foto("haus_text"); H.schliesse()
		Spiel.flaggen.erase("haus_drin"); H.karte.setze_ab("start"); H.karte.kampf.beginne("haus"); await w(4.0); await foto("haus_kampf"); H.karte.kampf.aktiv = false
	if teil in ["", "crew"]:
		var o: String = a[2] if a.size() > 2 else "newyork"; await _welt([]); H.reise_an(o); await w(1.5); H.karte.setze_ab(Crew.PLATZ[o][1]); await w(1.5); await foto("crew_" + o); await reden(Crew.PLATZ[o][0], []); await w(1.5); await foto("crew_text_" + o)

## Wie schwer sind die grossen Kaempfe fuer eine Figur, wie man sie dort wirklich hat?
func bosse() -> void:
	var nur := OS.get_cmdline_user_args(); var teil: String = nur[1] if nur.size() > 1 else ""
	var L := {"grossmutter": ["quadriga", 10], "kiel": ["oberbaum", 10], "orchidee": ["kuppel", 10], "abholer2": ["see", 14], "chor": ["teufelsberg", 16], "haus": ["hausstille", 34]}
	for g: String in L:
		if teil != "" and g != teil: continue
		var hoch: bool = L[g][1] > 25; var talk := ["haut", "wucht", "magen", "stand", "narben", "gegen", "atem", "schwach", "unbeugsam", "henker", "dauerlauf"]; var tals := ["haut", "korn", "ruhig", "magen", "narben", "atem", "ecke", "schwach", "bolzen", "unbeugsam", "henker"]
		for art in [["Nahkampf", {"kraft": 8, "flink": 6, "auge": 4}, "klinge2" if hoch else "axt", "nahkampf", talk], ["Schuetze", {"kraft": 4, "flink": 6, "auge": 8}, "harpune2" if hoch else "harpune", "schiessen", tals], ["schwach", {"kraft": 3, "flink": 4, "auge": 5, "kopf": 8, "stimme": 8}, "nagler", "", ["sohlen", "feilscher", "name", "dietrich"]]]:
			var siege := 0; var runden := 0; var rest := 0
			for i in 6:
				var st: int = L[g][1]
				if g == "haus": await _welt(["cass_da", "cass_mit", "ragna_da", "ragna_mit"])
				else: await _berlin(L[g][0], ["angesteckt", "kiel_vorbei"] if g == "chor" else [])
				Spiel.attr.merge(art[1], true); Spiel.stufe = st
				if art[3] != "": Spiel.bonus[art[3]] = 16 + mini(60, st * 4)
				Spiel.gelernt = art[4].slice(0, st / 3)
				if hoch and art[3] != "": Spiel.talente = ["windleser", "salzhaut", "zaeh"]; Spiel.ausbau["w_" + art[2]] = 2
				Spiel.gib(art[2], 1, true); Spiel.gib("bolzen", 40, true); Spiel.gib("naegel", 60, true); Spiel.gib("tran", 4 if g != "haus" else 8, true); Spiel.waffe = art[2]; for kl in (["kette", "helm", "schienen", "knie"] if art[0] != "schwach" else ["kette"]): Spiel.gib(kl, 1, true); Spiel.ausruesten(kl)
				if g == "haus": Spiel.ausbau["platten"] = 2; Spiel.ausbau["filter"] = 2
				Spiel.hp = Spiel.max_hp(); if g == "abholer2": Spiel.see = "abholer"; Spiel.kapitel = 1
				H.reise_an(L[g][0]); await w(1.0)
				for f in H.karte.figuren: if f.id in ["krabbe", "drohne"]: f.feindlich = false; f.aus = true
				if g in ["orchidee", "chor", "grossmutter"]: _stelle(H.karte.marken[{"orchidee": "beet", "chor": "pult", "grossmutter": "quadriga"}[g]])
				H.karte.gesperrt = false; H.karte.kampf.beginne(g); var k: Kampf = H.karte.kampf; pruef(k.aktiv, "Kampf " + g); if not k.aktiv: continue
				k.schnell = true; var sieg := await klug(k); runden += k.runde; if sieg and not H.karte.strippe.tot: siege += 1; rest += Spiel.hp
				if k.beendet.is_connected(H._kampfende): pass
				H._raeume(); await w(4.0); H.schliesse()
			print("QUOTE ", g, " ", art[0], ": ", siege, "/6, Runden ", runden / 6, ", Leben uebrig ", rest / maxi(1, siege))


# --- Durchsuchen, Untersuchen, Stehlen -------------------------------------------------------
func _ort(o: String, attr := {}) -> void:
	if Daten.in_welt(o): welt_start({"kraft": 6, "flink": 6, "auge": 8, "kopf": 6, "stimme": 5}.merged(attr, true), [], "windleser"); Spiel.flaggen["%s_zugang" % Daten.heimat(o)] = true
	else:
		start({"kraft": 6, "flink": 6, "auge": 8, "kopf": 6, "stimme": 5}.merged(attr, true)); for f in ["alex_willkommen", "nacht_vorbei", "hatice_getroffen", "boot_frei"]: Spiel.flaggen[f] = true
	H._raeume(); H.reise_an(o); await w(1.0); H.schliesse(); H.karte.gesperrt = false

func suchen() -> void:
	var a := OS.get_cmdline_user_args(); var orte: Array = a.slice(1) if a.size() > 1 else ["alex", "quadriga", "kuppel", "oberbaum", "teufelsberg"] + Daten.STAEDTE.keys()
	for o: String in orte:
		await _ort(o); var k: Karte = H.karte; var mo := k.moebel; var err := mo.d.filter(func(m): return mo.erreichbar(m)).size(); var beh: Array = mo.d.filter(func(m): return Beute.behaelter(m) and mo.erreichbar(m))
		var bes := {}; for m in beh: var b := Beute.besitzer(k, m.zelle, m.haus, m.art); if b: bes[b.id] = bes.get(b.id, 0) + 1
		print("SUCHE %s: %d Dinge, %d erreichbar, %d Behälter, %d verschlossen, Safes %d, Merkwürdiges %d, Verstecke %d, Eigentum %s" % [o, mo.d.size(), err, beh.size(), beh.filter(func(m): return Beute.schloss(k, m) > 0).size(), mo.safes.size(), mo.merk.size(), mo.d.filter(func(m): return Beute.versteck(k, m) != "").size(), bes])
		for e in Merkwuerdig.L: if e.ort == o: pruef(mo.merk.values().has(e), "%s: %s hat keinen Platz" % [o, e.id])
		for m in mo.d:
			pruef(Schau.TEXTE.has(m.art) and Schau.NAMEN.has(m.art), "Kein Text für " + m.art); Blick.untersuche(k, int(m.nr), m.zelle)
			for t in Blick.taten(k, int(m.nr), m.zelle, H.hud): pruef(t.size() == 4, "Taten")
		for f in k.figuren: Blick.untersuche(k, f, f.zelle)
		for d: String in k.dinge: Blick.untersuche(k, d, Vector2i.ZERO)
		if o == "alex": pruef(Spiel.f("losung"), "Losung zusammengesetzt")
		var watt := Spiel.geld; var vor: Dictionary = Spiel.inv.duplicate(); var voll := 0; Spiel.bonus["mechanik"] = 90
		for f in k.figuren: if f != k.strippe: f.set_meta("war", f.visible); f.visible = false
		for m in beh:
			_stelle(mo.platz(m)); Blick.durchsuche(k, m); await get_tree().process_frame; if k.strippe.laeuft(): await w(.6)
			if H.fenster is Beutefenster: voll += 1; H.fenster.alles()
			H.schliesse()
			pruef(Beute.leer(k, m), "%s Nr. %d (%s) danach leer, schloss %d, platz %s steht %s" % [o, m.nr, m.art, Beute.schloss(k, m), mo.platz(m), k.strippe.zelle])
		var z := 0
		for nr: int in mo.safes:
			var m: Dictionary = mo.d[nr]; _stelle(mo.platz(m)); var s := Zahlenschloss.neu(H, k, m); H.oeffne(s); var zi: String = s.ziel; s.z = [int(s.ziel[0]), int(s.ziel[1]), int(s.ziel[2])]; s.zieh(); await get_tree().process_frame; pruef(H.fenster is Beutefenster, "Safe offen"); if H.fenster is Beutefenster: H.fenster.alles(); z += 1
			print("  Safe in %s: %s  %s" % [k.stadt.hausname(m.haus), zi, Spiel.notizen.get("zahl_%s_%d" % [o, nr], "OHNE HINWEIS")])
		var neu := {}; for d in Spiel.inv: var n2 := int(Spiel.inv[d]) - int(vor.get(d, 0)); if n2 > 0: neu[d] = n2
		print("  voll %d von %d, Safes %d, Watt +%d, %s" % [voll, beh.size(), z, Spiel.geld - watt, neu])
		for f in k.figuren: if f.has_meta("war"): f.visible = f.get_meta("war")
		for i in k.moebel.merk: for s2 in 4: if k.moebel.merk[i].get("dann", []).size() > int(Beute.akte(k, mo.d[i], true).get("s", 0)): _stelle(mo.platz(mo.d[i])); Spiel.geld = maxi(Spiel.geld, 50); Blick._schritt(k, mo.d[i]); await get_tree().process_frame
		await w(.3); H.schliesse()
	# Diebstahl: Blickrichtung und Koennen
	await _ort("alex"); var k: Karte = H.karte; var wem: Figur = null; var ziel := {}
	for m in k.moebel.d: if Beute.behaelter(m) and k.moebel.erreichbar(m) and ziel.is_empty(): var b := Beute.besitzer(k, m.zelle, m.haus, m.art); if b and not b.daten.get("wer", false): wem = b; ziel = m
	if ziel.is_empty(): for m in k.moebel.d: if Beute.behaelter(m) and k.moebel.erreichbar(m) and ziel.is_empty(): var b := Beute.besitzer(k, m.zelle, m.haus, m.art); if b: wem = b; ziel = m
	pruef(wem != null, "Jemandem gehört etwas"); if wem == null: return
	for f in k.figuren: if f != wem and f != k.strippe and not f.ist_begleiter: f.visible = false
	k.gesperrt = true; _stelle(k.moebel.platz(ziel)); wem.zelle = k.freie_zelle(k.strippe.zelle + Vector2i(2, 2)); wem.position = k.mitte(wem.zelle); wem.blicke(k.strippe.zelle); var tab := []
	for s in [0, 30, 60, 90]:
		Spiel.bonus["schleichen"] = s; var z2 := []
		for sch in [false, true]: Spiel.schleicht = sch; for r in [0, 2, 4]: var alt := wem.richtung; wem.richtung = posmod(alt + r, 8); z2.append(Beute.bemerkt(k, wem)); wem.richtung = alt
		tab.append([Spiel.fert("schleichen"), z2])
	print("BEMERKT [Schleichwert, [offen: vorn, seitlich, hinten, geduckt: vorn, seitlich, hinten]] ", tab)
	Spiel.schleicht = false; Beute.akte(k, ziel, true)["r"] = [["draht", 2], ["tang", 1]]; Beute.akte(k, ziel, true).erase("leer"); wem.blicke(k.strippe.zelle); k.pluendern_m.emit("Test", Beute.akte(k, ziel).r, ziel, wem, false); await w(.2)
	pruef(H.fenster is Beutefenster, "Fremdes Regal offen"); var draht := int(Spiel.inv.get("draht", 0)); H.fenster.alles(); await w(.3); pruef(int(Spiel.inv.get("draht", 0)) == draht and not H.offen(), "Erwischt, nichts genommen"); pruef(not Spiel.ertappt.is_empty(), "Vorfall gemerkt"); pruef(not k.kampf.aktiv, "Erst eine Warnung")
	k.kampf.schnell = true; for i in 3: if not k.kampf.aktiv: wem.blicke(k.strippe.zelle); Beute.ertappt(k, wem); await w(.3)
	pruef(k.kampf.aktiv or wem.flieht or wem.angst, "Beim zweiten, dritten Mal gibt es Ärger"); print("DIEB ", wem.id, " kampf ", k.kampf.aktiv, " flieht ", wem.flieht)
	# Spielstand
	H.schliesse(); var mk := JSON.stringify(Spiel.moebel); Spiel.speichern(k.strippe.zelle); Spiel.moebel = {}; Spiel.laden(); pruef(JSON.stringify(Spiel.moebel).length() >= mk.length() - 40 and not Spiel.moebel.is_empty(), "Möbel gespeichert")

func suchbilder() -> void:
	Engine.time_scale = 1.0; Strippenbild.blind = false; var a := OS.get_cmdline_user_args(); var o: String = a[1] if a.size() > 1 else "alex"
	await _ort(o); var k: Karte = H.karte
	var h: Array = k.moebel.d.filter(func(m): return m.art in ["regal", "buecherregal"] and m.haus > 0 and k.moebel.erreichbar(m) and Beute.besitzer(k, m.zelle, m.haus, m.art) != null); var frei: Array = k.moebel.d.filter(func(m): return m.art in ["regal", "buecherregal", "schrank"] and m.haus > 0 and k.moebel.erreichbar(m) and Beute.besitzer(k, m.zelle, m.haus, m.art) == null)
	for x in [["fremd", h], ["frei", frei]]:
		if x[1].is_empty(): continue
		var m: Dictionary = x[1][x[1].size() / 2]; _stelle(k.moebel.platz(m)); k.setze_kamera(); await w(1.6); k.schwebt = int(m.nr); k._dt = 0; await w(.4); k._dt = 9; k.schwebt = int(m.nr); await foto("such_" + x[0])
		H.hud.blicke(int(m.nr), m.zelle); await w(.4); await foto("such_menue_" + x[0]); H.hud.blick_zu(); Blick.untersuche(k, int(m.nr), m.zelle); await w(.4); k._dt = 0; k.zeige_alles = true; await w(.4); await foto("such_alles_" + x[0]); k.zeige_alles = false
		if x[0] == "fremd": hud_schleich(k); await w(.4); await foto("such_schleich"); Spiel.schleicht = false
	var f: Array = k.figuren.filter(func(g): return g.id in ["mann", "frau"] or g.daten.get("bummelt", false))
	if not f.is_empty(): _stelle(k.freie_zelle(f[0].zelle + Vector2i(1, 2))); k.setze_kamera(); k.sage(f[0], k.spruch(f[0].id)); await w(1.0); await foto("such_blase")
	if not k.funde.is_empty(): var fu: Fund = k.funde.filter(func(g): return k.haus_bei(g.zelle) == 0)[0]; _stelle(k.freie_zelle(fu.zelle + Vector2i(2, 1))); k.setze_kamera(); await w(1.4); await foto("such_fund")

	k.zeige_alles = false; Spiel.waffe = "faust"; k.kleide_an(); k.kamera.zoom = Vector2(1.7, 1.7); _stelle(k.freie_zelle(k.marken.get("uhr", k.strippe.zelle) + Vector2i(4, 4))); k.strippe.richtung = 1; k.setze_kamera(); await w(1.2); await foto("such_faust"); k.strippe.spiele(2); await w(.28); await foto("such_faust_schlag")

func hud_schleich(_k: Karte) -> void: Spiel.schleicht = true; H.hud.frisch()

## Wehren sich die Leute wirklich? Greift nacheinander Anwohner und Banden an und zaehlt, wer kaempft, flieht oder nur dasteht
func mut() -> void:
	var a := OS.get_cmdline_user_args(); var orte: Array = a.slice(1) if a.size() > 1 else ["alex", "newyork", "tokio"]
	for o: String in orte: for st in [1, 6]:
		await _ort(o); var ids := {}; for f in H.karte.figuren: if f != H.karte.strippe and not f.daten.get("kind", false) and not f.daten.has("fass") and not f.tot and not f.aus and not ids.has(f.id): ids[f.id] = f.marke
		Kampf.zuege = 0; Kampf.untaetig = []; var aus := {"besiegt": [], "geflohen": [], "gewonnen": [], "nichts": []}; var hart := 0
		for id: String in ids.keys().slice(0, 22):
			await _ort(o); var k: Karte = H.karte; Spiel.stufe = st; Spiel.hp = Spiel.max_hp(); if o == "alex": Spiel.waffe = "messer"
			var f: Figur = null; for g in k.figuren: if g.id == id and not g.tot: f = g; break
			if f == null: continue
			k.kampf.schnell = true; _stelle(f.zelle + Vector2i(1, 1)); k.kampf.provoziere(f); await w(.05); if not k.kampf.aktiv: aus.nichts.append(id); continue
			var L: Figur = k.strippe; var r := 0; var ka := k.kampf
			while ka.aktiv and r < 1500 and is_instance_valid(L) and not L.tot:
				r += 1; await get_tree().process_frame
				if ka.am_zug != L or ka.beschaeftigt: continue
				if ka.runde > 30: break
				var ziele: Array = ka.reihe.filter(func(g): return is_instance_valid(g) and g.feindlich and not g.tot and not g.flieht)
				if ziele.is_empty(): if ka.nur_fluechtende(): ka.lass_laufen()
				else: pass
				if ziele.is_empty(): ka.beende_zug(); continue
				ziele.sort_custom(func(x, y): return Karte.abstand(x.zelle, L.zelle) < Karte.abstand(y.zelle, L.zelle)); ka.art = "normal"
				if ka.warum_nicht(ziele[0]) == "": await ka.greife_an(ziele[0]); continue
				var best := L.zelle; var bw := Karte.abstand(L.zelle, ziele[0].zelle); for q: Vector2i in ka.reichweite: if Karte.abstand(q, ziele[0].zelle) < bw - .5: bw = Karte.abstand(q, ziele[0].zelle); best = q
				if best == L.zelle or L.ap < 2: ka.beende_zug(); continue
				await ka.klick(best, null)
			aus["gewonnen" if not is_instance_valid(L) or L.tot else ("besiegt" if not is_instance_valid(f) or f.tot else "geflohen")].append(id); ka.aktiv = false
		print("MUT %s Stufe %d: %s | Züge %d, untätig %d %s" % [o, st, aus, Kampf.zuege, Kampf.untaetig.size(), Kampf.untaetig.slice(0, 14)])

# --- Tracht und Inventar -------------------------------------------------------------------
func tracht() -> void:
	Strippenbild.blind = DisplayServer.get_name() == "headless"
	start(); await _ort("kuppel"); var s0 := Tracht.schutz(); var ap0 := Spiel.max_ap()
	pruef(s0 == {"hieb": 1, "stich": 1, "hitze": 2, "strom": 2}, "Anzug allein %s" % s0)
	for d in Tracht.GEGENSTAENDE:
		var g: Dictionary = Daten.GEGENSTAENDE[d]; pruef(ResourceLoader.exists(Daten.icon(d)), "Bild fehlt: " + d); Spiel.attr.kraft = 8; Spiel.gib(d, 1, true); Spiel.ausruesten(d); pruef(Spiel.tracht.get(g.platz, "") == d, "anlegen " + d); Tracht.vergleich(d); Tracht.wirkung(d); pruef(Spiel.tracht.get(g.platz, "") == d, "Vergleich veraendert nichts " + d)
		Spiel.ausruesten(d); pruef(Tracht.schutz() == s0, "ablegen " + d); Spiel.nimm(d)
	Spiel.attr.kraft = 4; Spiel.gib("taucher", 1, true); Spiel.ausruesten("taucher"); pruef(not Tracht.an("taucher"), "Kraft 6 noetig")
	for d in ["helm", "kette", "schienen", "knie"]: Spiel.gib(d, 1, true); Spiel.ausruesten(d)
	var s := Tracht.schutz(); print("KERAMIK ", s); pruef(s.hieb == 5 and s.stich == 7 and s.strom == 3, "Satz aus Keramik")
	Spiel.gib("nagler", 1, true); Spiel.gib("haken", 1, true); Spiel.ausruesten("nagler"); Spiel.waffe2 = "haken"; H.hud.wechsle_waffe(); pruef(Spiel.waffe == "haken" and Spiel.waffe2 == "nagler", "Haende tauschen")
	H.hud.wechsle_waffe(); pruef(Spiel.waffe == "nagler", "und zurueck"); Spiel.nimm("nagler"); pruef(Spiel.waffe == "haken" and Spiel.waffe2 == "", "Waffe weg, zweite rueckt nach")
	Spiel.guertel = ["tang", "", ""]; Spiel.gib("tang", 3, true); Spiel.hp = 5; H.hud.greife_guertel(0); pruef(Spiel.hp > 5, "Guertel heilt")
	Spiel.gib("harpune", 9, true); pruef(Tracht.ueberladen() and Spiel.max_ap() == ap0 - 2, "Ueberladen %.1f von %.1f" % [Tracht.last(), Tracht.traglast()]); Spiel.nimm("harpune", 9)
	pruef(Spiel.speichern(Vector2i(3, 3)), "speichern"); var war := Spiel.tracht.duplicate(); Spiel.laden(); pruef(Spiel.tracht == war and Spiel.waffe == "haken", "laden %s" % Spiel.tracht)
	var d2: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Spiel.PFAD)); d2.erase("tracht"); d2.erase("guertel"); d2.erase("waffe2"); d2["ruestung"] = "kette"; var h := FileAccess.open(Spiel.PFAD, FileAccess.WRITE); h.store_string(JSON.stringify(d2)); h.close(); Spiel.laden(); pruef(Spiel.ruestung == "kette", "alter Stand")
	# Bedienung ueber das Fenster
	Spiel.aussehen = Spiegel.KOEPFE.m[2][1].duplicate(true)
	Spiel.attr.kraft = 7; Spiel.tracht = {}; for d in ["kapuze", "maske", "oelzeug", "wickel", "gummistiefel", "seesack", "taucher", "exohelm", "tarnumhang", "zielvisier", "pistole", "axt", "tran", "leucht", "draht", "keramik", "wasser", "fisch"]: Spiel.gib(d, 3 if d in ["draht", "leucht", "tran"] else 1, true)
	var f := Tasche.neu(H, "inhalt"); H.oeffne(f); await w(.5); var i: Inventar = f._flaeche.get_child(0)
	for d in ["kapuze", "maske", "oelzeug", "wickel", "gummistiefel", "seesack"]: pruef(i.passt(d, Daten.GEGENSTAENDE[d].platz) and not i.passt(d, "hand1"), "passt " + d); i.lege(d, Daten.GEGENSTAENDE[d].platz)
	pruef(Tracht.teile().size() == 6, "sechs Teile an"); i.lege("axt", "hand2"); i.lege("tran", "guertel1"); pruef(Spiel.waffe2 == "axt" and Spiel.guertel[1] == "tran", "Hand und Guertel"); await w(.6); await foto("inventar_leicht")
	i.waehle("taucher"); await w(.2); await foto("inventar_vergleich")
	for d in ["exohelm", "taucher", "zielvisier", "tarnumhang", "schienen", "knie"]: i.benutze(d)
	i.waehle("axt"); await w(.6); await foto("inventar_schwer"); i.nimm_ab("koerper"); pruef(Spiel.ruestung == "", "Koerper abgelegt"); f._blatt = "werkbank"; f._zeige(); await w(.3); await foto("werkbank"); f._blatt = "tove"; f._zeige(); await w(.3); await foto("tove"); H.schliesse(); H.karte.kleide_an(); H.karte.strippe.kleide(); H.karte.kamera.zoom = Vector2(1.8, 1.8); H.karte.strippe.richtung = 1; _stelle(H.karte.freie_zelle(H.karte.marken["beet"] + Vector2i(3, 3))); H.karte.strippe.richtung = 1; H.karte.setze_kamera(); print("ORT ", H.karte.ort, H.karte.strippe.zelle, H.karte.strippe.position, H.karte.kamera.position); await w(.8); await foto("leiste")
	Spiel.tracht = {}; for d in ["geisterkapuze", "nachtauge", "mantel", "tastfinger", "sprungsohlen", "tarnumhang"]: Spiel.gib(d, 1, true); Spiel.ausruesten(d)
	H.karte.kleide_an(); H.karte.strippe.kleide(); H.karte.strippe.richtung = 5; await w(.6); await foto("karte"); H.karte.strippe.spiele(1); await w(.35); await foto("karte_geht")


# --- Waffenarten, Wurfsachen, Umbauten ------------------------------------------------------
func _dran() -> void:
	var k: Kampf = H.karte.kampf; var t := 0
	while k.aktiv and not (k.am_zug == H.karte.strippe and not k.beschaeftigt) and t < 4000: t += 1; await get_tree().process_frame

func waffen() -> void:
	for d in Waffen.FAM: pruef(Daten.GEGENSTAENDE.has(d), "Waffe " + d); pruef(d == "faust" or ResourceLoader.exists("res://icons/%s.png" % d), "Bild fehlt: " + d)
	for d in Daten.GEGENSTAENDE: if Daten.GEGENSTAENDE[d].art == "waffe": pruef(Waffen.FAM.has(d), "ohne Art: " + d); pruef(d == "faust" or not Ausbau.zerlegt(d).is_empty(), "zerlegen " + d)
	for d in Waffen.REZEPTE: pruef(ResourceLoader.exists("res://icons/%s.png" % d), "Bild fehlt: " + d)
	for h in Waffen.WARE: if not Daten.LADEN.has(h): print("OHNE LADEN: ", h)
	welt_start({"kraft": 7, "flink": 6, "auge": 7, "kopf": 5, "stimme": 5}, ["schiessen", "nahkampf"], "windleser"); H.reise_an("newyork"); await w(.6); var K: Karte = H.karte; var k := K.kampf; k.schnell = true; H.schliesse(); K.gesperrt = false
	var L := K.strippe; var opfer: Array = K.figuren.filter(func(f): return f.daten.get("grp", "") == "makler" and not f.daten.get("wer", false)); var q: Figur = opfer[0]; var q2: Figur = opfer[1]
	for f in opfer: f.hp = 9000; f.hp_max = 9000; f.daten = f.daten.duplicate(true); f.daten.s = [1, 1]
	Spiel.hp = Spiel.max_hp(); _stelle(q.zelle + Vector2i(1, 0)); Spiel.gib("naegel", 200, true); Spiel.gib("bolzen", 200, true); Spiel.gib("leucht", 200, true)
	k.provoziere(q); await _dran(); pruef(k.aktiv, "Kampf laeuft")
	var frei := func(z: Vector2i, a: int, b: int) -> Vector2i:
		for r in range(a, b + 1): for v in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
			var c: Vector2i = z + v * r; if K.begehbar(c) and K.wert(c) == 0 and K.sicht(c, z) and (K.figur_auf(c) == null or K.figur_auf(c) == q): return c
		return z
	# Jede Waffe: normaler und besonderer Angriff
	for d: String in Waffen.FAM:
		var fam := Waffen.fam(d); if d != "faust": Spiel.gib(d, 1, true)
		Spiel.waffe = d; Spiel.bonus["schiessen"] = 80; Spiel.bonus["nahkampf"] = 80; var weit := 4 if Daten.GEGENSTAENDE[d].f == "schiessen" else 1
		q.zelle = frei.call(L.zelle, weit, weit + 1); q.position = K.mitte(q.zelle); q.rolle = ""; var wirkt := false
		for i in 14:
			if not k.aktiv: break
			await _dran(); L.ap = 12; Spiel.hp = Spiel.max_hp(); L.hp = Spiel.hp; q.hp = 9000; q.gelaehmt = 0; q.zonen = {}; k.feuer = {}; q.brennt = 0; k.art = "spezial"; k.wegvorschau = []; q.zelle = frei.call(L.zelle, weit, weit + 1); q.position = K.mitte(q.zelle)
			var warum := k.warum_nicht(q); if warum != "": print("  ", d, " geht nicht: ", warum, " ", Karte.abstand(L.zelle, q.zelle)); continue
			var ap := L.ap; var mun := int(Spiel.inv.get(Daten.GEGENSTAENDE[d].get("mun", ""), 0)); var vz := q.zelle; await k.greife_an(q)
			if i == 0: pruef(ap - L.ap == Kampf.waffe_ap() + int(Waffen.zug()[1]), "%s kostet %d AP" % [d, ap - L.ap]); if mun > 0: pruef(mun - int(Spiel.inv.get(Daten.GEGENSTAENDE[d].mun, 0)) == {"nadler": 3, "pistole": 2, "harpune": 1}[fam], "%s Munition" % d)
			match fam:
				"faust": wirkt = q.gelaehmt >= 4 and q.zonen.has("liegt")
				"klinge": wirkt = q.zonen.has("blut")
				"stange": wirkt = q.gelaehmt >= 3
				"axt": wirkt = int(q.zonen.get("spalt", 0)) >= 3
				"nadler": wirkt = q.hp < 9000 - int(Daten.GEGENSTAENDE[d].s[0])
				"harpune": wirkt = q.gelaehmt >= 2 and Karte.abstand(L.zelle, q.zelle) < Karte.abstand(L.zelle, vz) and Karte.abstand(L.zelle, q.zelle) < 2.9
				"pistole": wirkt = k.feuer.size() > 1
			if wirkt: break
			if fam == "harpune": print("  H ", L.zelle, " ", vz, " -> ", q.zelle, " l ", q.gelaehmt, " hp ", q.hp, " ", K.linie(vz, L.zelle))
		pruef(wirkt, "Besonderer Angriff wirkt: " + d)
	# Von hinten, aus dem Schleichen
	Spiel.waffe = "messer"; q.zonen = {}; q.richtung = 0; L.zelle = q.zelle + Vector2i(-1, 0); pruef(k.von_hinten(L, q) == 2.0, "von hinten"); L.zelle = q.zelle + Vector2i(1, 0); pruef(k.von_hinten(L, q) == 1.0, "von vorn"); k._hinterhalt = true; pruef(k.von_hinten(L, q) == 3.0, "Hinterhalt"); k._hinterhalt = false
	# Umbauten
	for d in Waffen.UMBAUPREIS: Spiel.gib(d, 400, true)
	for d: String in Waffen.FAM:
		if d == "faust": continue
		for u in ["a", "b"]: Waffen.baue_um(d, u); pruef(Waffen.umbau(u, d), "Umbau %s %s" % [d, u]); Spiel.waffe = d; Waffen.akt(); Waffen.schaden(); k.wirkung(); k.angriff_ap(); H.hud.frisch(); pruef(not Waffen.umbaubar(d, u), "zweimal geht nicht")
	Spiel.waffe = "haken"; Waffen.baue_um("haken", "a"); pruef(int(Waffen.akt().rw) == 3, "Verlaengerung")
	# Werfen
	for d in Waffen.REZEPTE: Spiel.gib(d, 30, true)
	for d: String in Waffen.REZEPTE:
		var wirkt := false
		for i in 12:
			await _dran(); if not k.aktiv: break
			for f in opfer: if is_instance_valid(f): f.hp = 9000
			L.ap = 10; Spiel.hp = Spiel.max_hp(); L.hp = Spiel.hp; k.feuer = {}; k.rauch = {}; q.gelaehmt = 0; q.brennt = 0; q.zonen = {}; q.zelle = frei.call(L.zelle, 4, 6); q.position = K.mitte(q.zelle); var war := int(Spiel.inv[d]); await k.wirf(d, q.zelle)
			if int(Spiel.inv.get(d, 0)) != war - 1: print("  nicht geworfen ", d, " ", k.wurf_reicht(q.zelle), " ", L.ap); continue
			match d:
				"rauchdose": wirkt = k.rauch.size() > 6 and k.im_rauch(L.zelle, q.zelle)
				"brandflasche": wirkt = k.feuer.size() > 2 and q.brennt > 0
				"schockkugel": wirkt = q.gelaehmt >= 3 and q.hp < 9000
				"nagelbombe": wirkt = q.hp < 8996
				"fangnetz": wirkt = q.zonen.has("netz")
			if wirkt: break
		pruef(wirkt, "Wurf wirkt: " + d)
	await _dran(); q.zelle = frei.call(L.zelle, 4, 6); q.position = K.mitte(q.zelle); q.zonen["netz"] = 2; pruef(k._erreichbar(q).size() <= 1 if k.has_method("_erreichbar") else true, "Netz haelt")
	k.schnell = false; Spiel.guertel = ["nagelbombe", "rauchdose", "tang"]; Spiel.waffe = "saebel"; K.kleide_an(); H.hud.frisch(); Spiel.hp = Spiel.max_hp(); await w(.5); await foto("kampf"); await k.wirf("rauchdose", q.zelle); await _dran(); await w(.4); await foto("rauch"); L.ap = 9; await k.wirf("brandflasche", q.zelle); await _dran(); await w(.4); await foto("brand")
	k.aktiv = false; k.am_zug = null; K.kampf.zug_gewechselt.emit(); H._raeume(); await _ort("alex"); Spiel.attr.kraft = 9
	for d in Waffen.FAM: if d != "faust": Spiel.gib(d, 1, true)
	for d in Waffen.REZEPTE: Spiel.gib(d, 3, true)
	for d in Ausbau.MATERIAL: Spiel.gib(d, 9, true)
	var f := Tasche.neu(H, "inhalt"); H.oeffne(f); await w(.4); var i: Inventar = f._flaeche.get_child(0); i.lege("nagelbombe", "guertel0"); pruef(Spiel.guertel[0] == "nagelbombe", "Wurf am Guertel"); i.waehle("saebel"); i.benutze("saebel"); pruef(Spiel.waffe == "saebel", "angelegt"); await w(.5); await foto("inventar_waffe"); i.waehle("nagelbombe"); await w(.3); await foto("inventar_wurf")
	f._blatt = "werkbank"; f._zeige(); await w(.3); await foto("werkbank"); var zug: ScrollContainer = f.find_children("*", "ScrollContainer", true, false)[0]; zug.scroll_vertical = 640; await w(.2); await foto("werkbank2"); zug.scroll_vertical = 3400; await w(.2); await foto("werkbank3"); var vor := int(Spiel.inv.rauchdose); Waffen.bastle("rauchdose"); pruef(int(Spiel.inv.rauchdose) == vor + 2, "basteln"); H.schliesse()
	H.hud.greife_guertel(0); pruef(H.karte.kampf.wurf == "nagelbombe" and H.karte.zielen, "Wurf in der Hand"); H.hud.greife_guertel(0); pruef(H.karte.kampf.wurf == "", "weggesteckt")

## Welche Waffe leistet was? Ein Gegner nach dem anderen, gleiche Figur: Runden bis zum Sieg und wie viele AP der Gegner dabei verliert
func messen() -> void:
	welt_start({"kraft": 7, "flink": 6, "auge": 7, "kopf": 5, "stimme": 5}, [], "windleser"); H.reise_an("newyork"); await w(.6); var K: Karte = H.karte; var k := K.kampf; k.schnell = true; H.schliesse(); K.gesperrt = false; Engine.max_fps = 0
	var L := K.strippe; var opfer: Array = K.figuren.filter(func(f): return f.daten.get("grp", "") == "makler" and not f.daten.get("wer", false)); var q: Figur = opfer[0]; q.daten = q.daten.duplicate(true); q.daten.s = [1, 1]; q.hp = 9000; q.hp_max = 9000; _stelle(q.zelle + Vector2i(1, 0)); k.provoziere(q); await _dran()
	for f in k.reihe.duplicate(): if f != L and f != q: k.reihe.erase(f)
	k.am_zug = L; var wo := q.zelle; k.set_process(false)
	for lage in [[["schlagring", "messer", "haken", "axt", "nagler", "gummiharpune", "zuender"], 4, 42, [0, 2]], [["schockfaust", "saebel", "gabel", "hammer", "streuer", "harpune", "pistole"], 10, 75, [2, 4]], [["kolbenfaust", "klinge2", "haken2", "beil2", "nagler2", "harpune2", "pistole2"], 20, 130, [3, 6]]]:
		for d: String in lage[0]:
			var g: Dictionary = Daten.GEGENSTAENDE[d]; var nah: bool = g.f == "nahkampf"; Spiel.attr = {"kraft": 7 if nah else 4, "flink": 6, "auge": 5 if nah else 8, "kopf": 5, "stimme": 4}; Spiel.stufe = lage[1]; Spiel.bonus = {"nahkampf" if nah else "schiessen": 14 + mini(12, lage[1]) * 5}
			Spiel.inv[d] = 1; Spiel.waffe = d; var weit := 5 if not nah else 1; var t := "%-13s" % d
			for rs in lage[3]: for sp in [false, true]:
				var runden := 0; var weg := 0; var n := 24; var treff := 0; var ang := 0
				for i in n:
					q.hp = lage[2]; q.hp_max = lage[2]; q.daten.rs = rs; q.daten.boss = false; q.daten.erase("boss"); q.zonen = {}; q.brennt = 0; q.gelaehmt = 0; k.feuer = {}
					var r := 0
					while q.hp > 0 and r < 40:
						r += 1; L.ap = Spiel.max_ap(); L.zonen = {}; Spiel.hp = Spiel.max_hp(); L.hp = Spiel.hp
						while q.hp > 0:
							var x := K.freie_zelle(wo + Vector2i(weit, 0)); L.zelle = x; q.zelle = wo; L.position = K.mitte(x); q.position = K.mitte(wo); q.richtung = 0 if nah else 4; for m in ["naegel", "bolzen", "leucht"]: Spiel.inv[m] = 99
							k.art = "normal"; k.zone = ""
							if sp:
								var fam := Waffen.fam(d); if {"faust": not q.zonen.has("liegt") and not q.zonen.has("fest"), "klinge": not q.zonen.has("blut"), "stange": q.gelaehmt < 3, "axt": int(q.zonen.get("spalt", 0)) < 3, "nadler": true, "harpune": q.gelaehmt < 2, "pistole": q.brennt < 1}[fam] and L.ap >= Kampf.waffe_ap() + int(Kampf.aufschlag("spezial")[0]): k.art = "spezial"
							if L.ap < k.angriff_ap(): break
							L.ap -= k.angriff_ap(); ang += 1; var c := k.chance(L, q); treff += c; var wa := Waffen.akt(); var hp := q.hp; var s := randi_range(wa.s[0], wa.s[1]) + k.wucht(wa); if c == 0: print("WEIT ", d, " ", Karte.abstand(L.zelle, q.zelle))
							q.hp = 900 + hp
							if k.art == "spezial" and Waffen.fam(d) == "nadler":
								for z in 3: s = int((randi_range(wa.s[0], wa.s[1]) + k.wucht(wa)) * .75); await k._schlag(L, q, k.chance(L, q), s, true, wa.ton, false, 0, 12, "", k.wirkung())
							else: await k._schlag(L, q, k.chance(L, q), s, not nah, wa.ton, k.art == "spezial" and Waffen.fam(d) == "stange", int(wa.get("brand", 0)), 4 + int(Spiel.attr.auge), "", k.wirkung())
							q.hp -= 900
						weg += mini(q.gelaehmt, 7); q.gelaehmt = 0; q.zonen.erase("fest"); if q.zonen.has("liegt"): q.zonen.erase("liegt"); q.zonen["fest"] = true
						if q.zonen.has("blut"): q.hp -= int(q.zonen.blut[1]); q.zonen.blut[0] -= 1; if q.zonen.blut[0] <= 0: q.zonen.erase("blut")
						if q.brennt > 0: q.hp -= 6 if k.feuer.size() > 0 else 4; q.brennt -= 1
						k.feuer = {}
					runden += r
				t += " | rs%d %s %4.1f R  −%.1f AP %2d%%" % [rs, "sp" if sp else "no", float(runden) / n, float(weg) / runden, treff / maxi(1, ang)]
			print("MESSUNG ", t)


# --- Stufen, Talente, Implantate ------------------------------------------------------------
func _lern(t: String) -> void: if not t in Spiel.gelernt: Spiel.gelernt.append(t)

func talente() -> void:
	pruef(Talente.DATEN.size() == 45, "45 Talente"); for b in Talente.BAEUME: pruef(Talente.DATEN.values().filter(func(d): return d[0] == b).size() == 15, "15 je Baum")
	for t in Daten.TALENTE.keys() + Daten.IMPLANTATE.keys():
		pruef(Daten.GEGENSTAENDE.has("i_" + t) and ResourceLoader.exists("res://icons/i_%s.png" % t), "Implantat " + t); pruef(Implantate.WARE.keys().any(func(h): return t in Implantate.WARE[h] and Daten.LADEN.has(h)), "nirgends zu kaufen: " + t)
	for h in Implantate.WARE: pruef(Daten.LADEN.has(h), "kein Laden: " + h)
	for i in Talente.VERSCHWEIGT: if not Dialoge.D.has(i): print("KEIN GESPRAECH ", i)
	# Aufstieg
	welt_start({"kraft": 5, "flink": 6, "auge": 5, "kopf": 4, "stimme": 5}, ["schiessen", "nahkampf"], "windleser"); Spiel.gelernt = []; Spiel.lern_offen = 0; Spiel.punkte = 0; Spiel.attr_offen = 0; Spiel.stufe = 1; Spiel.xp = 0; Spiel.gib_xp(Spiel.xp_bis(49) + 500)
	pruef(Spiel.stufe == 50 and Spiel.lern_offen == 16 and Spiel.attr_offen == 10 and Spiel.punkte == 490, "Stufe 50: %d %d %d %d" % [Spiel.stufe, Spiel.lern_offen, Spiel.attr_offen, Spiel.punkte]); Spiel.gib_xp(90000); pruef(Spiel.stufe == 50, "Schluss bei 50"); print("Leben auf 50: ", Spiel.max_hp())
	Spiel.stufe = 3; Spiel.lern_offen = 1; pruef(not Talente.lernbar("atem") and Talente.lernbar("haut"), "Rang"); var hp0 := Spiel.max_hp(); Talente.lerne("haut"); pruef(Spiel.max_hp() == hp0 + 8 and Spiel.lern_offen == 0 and not Talente.lernbar("magen"), "lernen")
	# Wirkungen ohne Kampf
	Spiel.stufe = 30; Spiel.gelernt = []; var a := [Spiel.max_ap(), Tracht.traglast(), Spiel.schutz_gegen("hieb"), Spiel.schloss(50), Spiel.preis("helm", true), Spiel.preis("helm", false), Spiel.fert("reden"), Waffen.wurf_ap(), Waffen.reich(), Kampf.hack_ap()]
	for t in ["dauerlauf", "packesel", "narben", "dietrich", "feilscher", "kenner", "finger", "werfer", "hintertuer"]: _lern(t)
	var b := [Spiel.max_ap(), Tracht.traglast(), Spiel.schutz_gegen("hieb"), Spiel.schloss(50), Spiel.preis("helm", true), Spiel.preis("helm", false), Spiel.fert("reden"), Waffen.wurf_ap(), Waffen.reich(), Kampf.hack_ap()]
	pruef(b[0] == a[0] + 1 and b[1] == a[1] + 30 and b[2] == a[2] + 2 and b[3] == a[3] - 12 and b[4] < a[4] and b[5] > a[5] and b[6] == a[6] + 8 and b[7] == 2 and b[8] == 9 and b[9] == 3, "Wirkungen %s %s" % [a, b])
	Spiel.rauschen = 10; Spiel.wirke(["rausch:9"]); var r1 := Spiel.rauschen; _lern("lunge"); Spiel.rauschen = 10; Spiel.wirke(["rausch:9"]); pruef(Spiel.rauschen < r1 and Spiel.rauschen > 10, "Lunge")
	# Implantate
	Spiel.talente = ["windleser"]; Spiel.gib("i_zaeh", 1); Spiel.gib("i_wache", 1); Spiel.geld = 100; hp0 = Spiel.max_hp(); Spiel.hp = hp0; Implantate.setze_ein("zaeh", true); pruef("zaeh" in Spiel.talente and Spiel.max_hp() == hp0 + 14 and Spiel.geld == 60 and not Spiel.hat("i_zaeh"), "Einbau bei der Aerztin")
	Spiel.bonus["heilen"] = 0; Spiel.wunden = []; Implantate.setze_ein("wache"); pruef("wache" in Spiel.talente and Spiel.hp < Spiel.max_hp() and Spiel.wunden.size() == 1, "selbst eingesetzt"); Implantate.nimm_heraus("wache"); pruef(not "wache" in Spiel.talente and Spiel.hat("i_wache") and Spiel.geld == 20, "heraus"); Spiel.talente = ["a", "b", "c", "d"]; pruef(not Implantate.geht("wache"), "voll"); Spiel.talente = ["windleser"]
	Spiel.flaggen["gm_vorbei"] = true; Implantate.lohn(); Implantate.lohn(); pruef(int(Spiel.inv.get("i_hydraulik", 0)) == 1, "Lohn einmal")
	# Alter Spielstand
	Spiel.speichern(); var pf: String = Spiel.PFAD; var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(pf)); d.erase("gelernt"); d.erase("lern_offen"); d.stufe = 9; d.xp = 5000; d.talent_offen = 1; d.punkte = 3; d.attr_offen = 0; d.hp = 500; var ff := FileAccess.open(pf, FileAccess.WRITE); ff.store_string(JSON.stringify(d)); ff.close()
	Spiel.laden(); pruef(Spiel.stufe == 13 and Spiel.lern_offen == 5 and Spiel.hp == Spiel.max_hp() and Spiel.attr_offen == 1, "alter Stand: Stufe %d, %d Talente, %d Attribute" % [Spiel.stufe, Spiel.lern_offen, Spiel.attr_offen]); Spiel.speichern(); Spiel.laden(); pruef(Spiel.stufe == 13 and Spiel.lern_offen == 5, "nur einmal umgestellt")
	# Kampf
	welt_start({"kraft": 7, "flink": 6, "auge": 7, "kopf": 5, "stimme": 5}, [], "windleser"); Spiel.stufe = 30; Spiel.gelernt = []; H.reise_an("newyork"); await w(.6); var K: Karte = H.karte; var k := K.kampf; k.schnell = true; H.schliesse(); K.gesperrt = false; var L := K.strippe
	var opfer: Array = K.figuren.filter(func(f): return f.daten.get("grp", "") == "makler" and not f.daten.get("wer", false)); var q: Figur = opfer[0]; var ur := q.hp_max; Spiel.hp = Spiel.max_hp(); _stelle(q.zelle + Vector2i(1, 0)); for t in ["antritt", "voraus", "atem"]: _lern(t)
	k.provoziere(q); await _dran(); pruef(k.aktiv, "Kampf"); print("Gegner ", ur, " -> ", q.hp_max, " Schaden ", q.daten.s); pruef(q.hp_max == int(ur * (1.0 + .036 * 15)), "waechst mit"); pruef(L.ap == Spiel.max_ap() + 2 - Kampf.waffe_ap(), "Antritt %d" % L.ap)
	for f in k.reihe.duplicate(): if f != L and f != q: k.reihe.erase(f)
	q.hp_max = 9000; q.hp = 9000; q.daten.s = [1, 1]; L.ap = 1; k._berechne(); pruef(L.ap == 5, "Zweiter Atem"); L.ap = 1; k._berechne(); pruef(L.ap == 1, "nur einmal")
	var hau := func(s := 20) -> int: var v := q.hp; q.brennt = 0; await k._schlag(L, q, 100, s, false, "treffer", false, 0, 0); return v - q.hp
	var n0: int = await hau.call(); _lern("schwach"); q.daten.rs = 6; var n1: int = await hau.call(); Spiel.gelernt.erase("schwach"); var n2: int = await hau.call(); pruef(n1 == n2 + 3, "Schwachstelle %d %d" % [n1, n2]); _lern("erster"); k._einmal = {}; var n3: int = await hau.call(); pruef(n3 > n2 + 8, "Erster Eindruck %d" % n3); Spiel.gelernt.erase("erster")
	_lern("henker"); q.hp = 2000; var n4: int = await hau.call(); pruef(n4 > n2 + 6, "Kurzer Prozess"); q.hp = 9000; Spiel.gelernt.erase("henker"); _lern("doppelt"); var dz := 0
	for i in 60: if await hau.call() > n2 + 5: dz += 1
	pruef(dz > 4 and dz < 30, "Doppelschlag %d von 60" % dz); Spiel.gelernt.erase("doppelt"); _lern("gegen"); var vg := q.hp; q.zelle = L.zelle + Vector2i(1, 0); await k._schlag(q, L, 0, 5, false, "treffer"); pruef(q.hp < vg, "Gegenschlag")
	_lern("unbeugsam"); L.hp = 10; L.hp_max = 100; k._schade(L, 6, q, false); pruef(L.hp == 7, "Unbeugsam %d" % L.hp); _lern("aufstehen"); L.hp = 5; k._schade(L, 60, q, false); pruef(L.hp == 25 and not L.tot, "Noch nicht"); L.hp = Spiel.max_hp(); L.hp_max = L.hp; Spiel.hp = L.hp
	_lern("feldarzt"); Spiel.gib("tang", 3, true); L.ap = 5; Spiel.hp -= 20; L.zonen["blut"] = [2, 3]; k.heile_im_kampf("tang"); pruef(L.ap == 4 and not L.zonen.has("blut"), "Feldarzt")
	_lern("kaltstart"); Spiel.bonus["hacken"] = 90; for i in 8: L.ap = 9; k.art = "hacken"; await k._hacke(q); if q.gelaehmt > 9: break
	pruef(q.gelaehmt == 99, "Kaltstart"); k.art = "normal"
	_lern("rausch"); _lern("wuchs"); L.ap = 4; Spiel.hp = 30; L.hp = 30; q.hp = 1; await k.greife_an(q) if false else k._schade(q, 5, L, false); pruef(L.ap == 7, "Im Fluss"); k._pruefe_ende(); pruef(Spiel.hp > 30, "Nachwachsen %d" % Spiel.hp); await w(.5)
	# Drohne uebernehmen
	H._raeume(); await _berlin("kuppel", [], {}, {"kraft": 5, "flink": 5, "auge": 5, "kopf": 8, "stimme": 5}); K = H.karte; k = K.kampf; k.schnell = true; L = K.strippe; Spiel.gelernt = ["netz"]; Spiel.bonus["hacken"] = 90; Spiel.stufe = 30; Spiel.hp = Spiel.max_hp(); H.schliesse(); K.gesperrt = false
	var dr: Array = K.figuren.filter(func(f): return Wesen.art(f.id) == "maschine" and not f.tot and not f.daten.has("fass") and not f.daten.has("boss"))
	if dr.is_empty(): pruef(false, "keine Drohne")
	else:
		q = dr[0]; _stelle(q.zelle + Vector2i(2, 1)); k.provoziere(q); await _dran(); q.hp = 900; q.hp_max = 900
		for i in 12: if not q.has_meta("netz") and k.aktiv: await _dran(); L.ap = 9; k.art = "hacken"; await k._hacke(q)
		pruef(q.has_meta("netz") and q.ist_begleiter and not q.feindlich, "Stimme im Netz"); k.art = "normal"
		for f in k.reihe.duplicate(): if f.feindlich and not f.tot: k._schade(f, 5000, L, false)
		k._pruefe_ende(); pruef(q.tot and not k.aktiv, "danach brennt sie durch")
	# Bilder
	await w(.5); H._raeume(); await _ort("alex"); Spiel.stufe = 21; Spiel.xp = 12000; Spiel.gelernt = ["haut", "wucht", "sohlen", "gegen", "kenner"]; Spiel.lern_offen = 2; Spiel.punkte = 14; Spiel.attr_offen = 1; Spiel.talente = ["windleser", "zaeh", "kaltauge"]; Spiel.gib("i_nanoblut", 1, true); Spiel.gib("i_wache", 1, true); Spiel.geld = 300; Spiel.hp = Spiel.max_hp(); H.hud.frisch(); await w(.4); await foto("leiste")
	var f := Bogen.neu(H); H.oeffne(f); await w(.4); await foto("talente"); f._wahl = "atem"; f._zeige(); await w(.2); await foto("talente_wahl"); Bogen._blatt = "werte"; f._zeige(); await w(.4); await foto("werte"); Bogen._blatt = "implantate"; f._zeige(); await w(.4); await foto("implantate"); H.schliesse()
	H.oeffne(Einbau.neu(H, "linh")); await w(.4); await foto("einbau"); H.schliesse(); H.oeffne(Handel.neu(H, "linh")); await w(.3); await foto("handel"); H.schliesse(); H.rede("hatice", K.figuren[0] if false else null); await w(.6); await foto("kenner"); H.schliesse()
	var ta := Tasche.neu(H, "inhalt"); H.oeffne(ta); await w(.4); (ta._flaeche.get_child(0) as Inventar).waehle("i_nanoblut"); await w(.4); await foto("tasche_implantat"); H.schliesse()


## Banden in der Welt auf Stufe 15, 30 und 45 mit dem, was man dann hat
func bandenkampf() -> void:
	var talk := ["haut", "wucht", "magen", "stand", "erster", "narben", "gegen", "atem", "schwach", "unbeugsam", "henker", "dauerlauf", "berg", "rausch", "doppelt"]; var tals := ["haut", "korn", "ruhig", "magen", "erster", "narben", "atem", "ecke", "schwach", "bolzen", "unbeugsam", "henker", "rausch", "dauerlauf", "meister"]
	for st in ([15, 30, 45] if OS.get_cmdline_user_args().size() < 2 else [int(OS.get_cmdline_user_args()[1])]): for nah in [true, false]:
		for o in [["newyork", "makler"], ["shanghai", "pfaender"]]:
			var siege := 0; var runden := 0; var rest := 0; var n := 0
			for i in 4:
				var plus: int = st / 5; welt_start({"kraft": mini(10, 7 + plus / 2) if nah else 4, "flink": mini(10, 5 + plus / 2), "auge": 4 if nah else mini(10, 7 + plus / 2), "kopf": 4, "stimme": 4}, [], "windleser"); H._raeume(); H.reise_an(o[0]); await w(.8)
				Spiel.stufe = st; Spiel.gelernt = (talk if nah else tals).slice(0, st / 3); Spiel.bonus["nahkampf" if nah else "schiessen"] = mini(70, 16 + st * 3); Spiel.talente = ["windleser", "salzhaut", "zaeh"].slice(0, 1 + st / 15)
				var wa: String = (["axt", "hammer", "klinge2"] if nah else ["harpune", "streuer", "nagler2"])[st / 15 - 1]; for d in [wa] + ([["kette", "helm", "schienen", "knie"], ["kette", "helm", "schienen", "knie"], ["exohelm", "exofaust", "exobeine", "bastion"]][st / 15 - 1]): Spiel.gib(d, 1, true); if d != wa: Spiel.ausruesten(d)
				Spiel.waffe = wa; Spiel.ausbau["w_" + wa] = st / 15 - 1; Spiel.ausbau["platten"] = st / 15 - 1; for m in ["naegel", "bolzen"]: Spiel.gib(m, 90, true)
				Spiel.gib("tran", 3, true); Spiel.hp = Spiel.max_hp(); H.schliesse(); H.karte.gesperrt = false; var K: Karte = H.karte; var fl: Array = K.figuren.filter(func(f): return f.daten.get("grp", "") == o[1] and not f.tot and not f.aus); if fl.is_empty(): print("keine ", o); break
				_stelle(fl[0].zelle + Vector2i(5, 3)); var k := K.kampf; k.schnell = true; k.beginne(o[1]); if not k.aktiv: k.provoziere(fl[0])
				n = k.reihe.filter(func(f): return f.feindlich).size(); var sieg := await klug(k); if is_instance_valid(k): runden += k.runde
				if sieg: siege += 1; rest += 100 * Spiel.hp / Spiel.max_hp()
			print("WELT St.%d %s %s: %d/4 Siege, %.1f Runden, Rest %d %%, %d Gegner" % [st, "nah " if nah else "fern", o[0], siege, runden / 4.0, rest / maxi(1, siege), n])
