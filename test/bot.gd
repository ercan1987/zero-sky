extends Node
## Spielt das Spiel automatisch durch. Aufruf: godot res://test/bot.tscn -- <modus>
var H: Node
var modus := "bilder"
var n := 0
var fehler := 0

func _ready() -> void:
	var a := OS.get_cmdline_user_args(); if a.size() > 0: modus = a[0]
	if modus != "bilder": Engine.time_scale = 8.0
	H = load("res://szenen/haupt.tscn").instantiate(); add_child(H)
	await w(.6)
	if modus == "bilder": await bilder()
	elif modus == "kampf": await kaempfe()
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
	if f: H.karte.lotse.weg.clear(); H.karte.sprich_an(f)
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
	var k: Kampf = H.karte.kampf; var L: Figur = H.karte.lotse; var r := 0
	while is_instance_valid(H.karte) and k.aktiv:
		if k.am_zug == L and not k.beschaeftigt and not L.tot:
			var z: Array = k.reihe.filter(func(f): return is_instance_valid(f) and f.feindlich and not f.tot)
			if z.is_empty(): await get_tree().process_frame; continue
			z.sort_custom(func(a, b): return k.chance(L, a) * 100 - a.hp > k.chance(L, b) * 100 - b.hp)
			var heil := ""
			for d in ["tran", "tang", "wasser", "fisch"]:
				if Spiel.hat(d): heil = d; break
			if Spiel.hp < Spiel.max_hp() * .4 and heil != "" and L.ap >= 2: k.heile_im_kampf(heil)
			elif k.warum_nicht(z[0]) == "": await k.greife_an(z[0])
			else:
				var best := L.zelle; var bd := 1e9
				for q in k.reichweite:
					for f in z:
						var d: float = Karte.abstand(q, f.zelle) + (0.0 if H.karte.sicht(q, f.zelle) else 10.0) + k.reichweite[q] * .05
						if d < bd: bd = d; best = q
				if best == L.zelle or L.ap < 2: k.beende_zug()
				else:
					var alt := L.ap; await k.klick(best, null)
					if L.ap == alt: k.beende_zug()
		r += 1
		if r > 60000: pruef(false, "Kampf haengt"); return false
		await get_tree().process_frame
	return not L.tot

func kaempfe() -> void:
	for fall in [["walfriedhof", "", 1, ["nagler"]], ["riff", "duell", 3, ["axt", "kette"]], ["riff", "raeuber", 4, ["harpune", "kette"]], ["turm", "", 4, ["harpune", "kette"]], ["turm", "waerter", 5, ["harpune", "taucher"]]]:
		var siege := 0; var rest := 0
		for i in 6:
			start()
			Spiel.stufe = fall[2]; Spiel.bonus.schiessen += 14 * (fall[2] - 1); Spiel.bonus.nahkampf += 6 * (fall[2] - 1); Spiel.hp = Spiel.max_hp()
			for g in fall[3]: Spiel.gib(g, 1, true); Spiel.ausruesten(g)
			Spiel.gib("naegel", 60, true); Spiel.gib("bolzen", 30, true); Spiel.gib("tran", 2, true); Spiel.gib("tang", 3, true)
			if fall[0] != "walfriedhof": Spiel.flaggen["begleiter"] = true
			if fall[1] == "waerter": Spiel.flaggen["losung"] = true
			Spiel.flaggen["riff_frei"] = true
			H.reise_an(fall[0]); await w(.5)
			var L: Figur = H.karte.lotse; var ziel: Vector2i = H.karte.marken[{"walfriedhof": "krabbe1", "riff": "rahel", "turm": "boje3" if fall[1] == "" else "waerter"}[fall[0]]]
			L.zelle = H.karte.freie_zelle(ziel + Vector2i(-6, 1)); L.position = H.karte.mitte(L.zelle)
			if H.karte.grete: H.karte.grete.zelle = H.karte.freie_zelle(L.zelle + Vector2i(-1, 1))
			H.karte.kampf.schnell = true; H.karte.kampf.beginne(fall[1])
			if await bot_kampf(): siege += 1; rest += Spiel.hp
			await w(.2)
			if fall[1] == "duell" and siege > 0: pruef(Spiel.f("ida_frei") or Spiel.hp <= 0, "Duell befreit Ida")
			H._raeume(); await w(3.0); H._raeume()
		print("KAMPF ", fall[0], " ", fall[1], " Stufe ", fall[2], ": ", siege, "/6 Siege, Rest-Leben im Schnitt ", rest / maxi(1, siege))

func nach(o: String) -> void:
	await H.reise(o); await w(.6)
	pruef(H.karte != null and H.karte.ort == o, "Reise nach " + o)

func enden() -> void:
	# Weg 1: Diplomat, langsame Flut, alles geloest
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 6, "stimme": 8}, ["reden", "mechanik"], "taktgefuehl")
	H.reise_an("kielholm"); await w(.6)
	await reden("hauke", ["Waffe", "Danke"])
	await reden("wiebke", ["Kann niemand", "Turm 9", "Ich mache", "Bis bald"])
	await reden("mirko", ["Ich sehe", "Ich finde"])
	H.karte._benutzt("leck"); await w(.1); pruef(Spiel.quest("wasserdieb") == 2, "Spur gefunden")
	await reden("pelle", ["Ich verrate nichts", "Lotsenehre"])
	await reden("mirko", ["Dein Kessel", "Kein Wort"]); pruef(Spiel.f("dieb_geloest"), "Dieb geloest")
	await reden("brod", ["Ein Kapitän", "Nordlicht"])
	await reden("onno", ["Könnte die Henrike", "Ich bringe", "Abgemacht"])
	await reden("grete", ["Dann komm mit", "Los geht"]); await w(.2); pruef(H.karte.grete != null, "Grete dabei")
	await nach("turm")
	await reden("waerter", ["Was ist hinter", "Da unten", "Ich warne"]); pruef(Spiel.hat("logbuch"), "Logbuch")
	H.karte._benutzt("schott")
	await nach("riff")
	H.karte.sprich_an(H.karte.figuren.filter(func(f): return f.marke == "wache")[0])
	await reden("wache", ["Ich bringe Rahel", "Sofort"]); pruef(Spiel.f("riff_frei"), "Riff frei")
	await reden("rahel", ["Ich will", "Das Meer steht", "Da steht nur"]); pruef(Spiel.f("rahel_freund"), "Buendnis")
	H.karte._benutzt("teer"); await w(.1); pruef(H.fenster is Beutefenster, "Beute"); H.fenster.alles(); await w(.1)
	await reden("ida", ["Du bist frei", "Geh nach Hause"]); pruef(Spiel.f("ida_heim"), "Ida heim")
	Spiel.gib("teer", 1)
	await nach("kielholm")
	await reden("onno", ["Zwei Fässer", "Ein Lotse"]); pruef(Spiel.f("rumpf_dicht"), "Rumpf dicht")
	await reden("wiebke", ["Das Meer kommt", "Hier, das Logbuch", "Ich kümmere"]); pruef(Spiel.f("evakuiert"), "Evakuiert")
	pruef(Spiel.speichern(H.karte.lotse.zelle), "Speichern"); var x := Spiel.xp; Spiel.xp = 0; Spiel.laden(); pruef(Spiel.xp == x, "Laden")
	await nach("turm")
	print("Stufe ", Spiel.stufe, " Tage ", Spiel.tage, " Tropfen ", Spiel.geld)
	await reden("waerter", ["Reden wir", "Wir fluten", "Ja. Handbreit"]); await w(3); await ende("langsam")
	# Weg 2: offene Tore ohne Warnung
	start(); H.reise_an("turm"); await w(.5); Spiel.flaggen["losung"] = true; H.karte.aktualisiere_feinde()
	await reden("waerter", ["Was ist hinter", "Reden wir", "Öffne", "Ja. Öffnen"]); await w(3); await ende("auf")
	# Weg 3: Pumpe
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 7, "stimme": 7}, ["mechanik", "reden"], "feinmech"); Spiel.gib("spule"); Spiel.flaggen["losung"] = true
	H.reise_an("turm"); await w(.5)
	await reden("waerter", ["Was ist hinter", "Reden wir", "Wir reparieren", "Ja. Das Meer"]); await w(3); await ende("zu")
	# Weg 4: zu spaet
	start(); H.reise_an("kielholm"); await w(.5); Spiel.tage = 1
	await H.reise("turm"); await w(4); await ende("spaet")
	# Pult nach dem Kampf
	start({"kraft": 3, "flink": 4, "auge": 4, "kopf": 8, "stimme": 6}, ["mechanik", "reden"], "feinmech"); Spiel.flaggen["waerter_tot"] = true; Spiel.flaggen["ida_heim"] = true; Spiel.tote = {"turm": ["waerter"]}
	H.reise_an("turm"); await w(.5); await reden("pult", ["Langsam", "Eine Handbreit"]); await w(3); await ende("pult")

func ende(t: String) -> void:
	pruef(H.fenster is Schlussbilder, "Schluss " + t); if not (H.fenster is Schlussbilder): return
	print("ENDE ", t, ": ", H.fenster.bilder.size(), " Bilder")
	for i in 12:
		if H.fenster is Schlussbilder: H.fenster.weiter()
		await w(.1)
	await w(4); pruef(H.fenster is Titel, "zurueck zum Titel nach " + t)

func bilder() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/bilder")
	await w(1.5); await foto("titel_flut"); await w(9); await foto("titel")
	H.erstelle(); await w(.3); H.fenster._vor({"kraft": 5, "flink": 6, "auge": 8, "kopf": 3, "stimme": 3}, ["schiessen", "nahkampf"], "windleser"); await w(.3); await foto("erstellung")
	start(); H.starte_neu(); await w(3); await foto("vorspann")
	H.reise_an("kielholm"); await w(1.2); await foto("kielholm")
	H.karte.lotse.zelle = H.karte.freie_zelle(H.karte.marken["wiebke"] + Vector2i(1, 2)); H.karte.lotse.position = H.karte.mitte(H.karte.lotse.zelle); H.karte.kamera.position = H.karte._begrenzt(H.karte.lotse.position); H.karte.zeige_alles = true
	await w(2.5); await foto("namen"); H.karte.zeige_alles = false
	await reden("wiebke", ["Kann niemand"]); await w(1.5); await foto("dialog"); H.schliesse()
	Spiel.gib("nagler"); Spiel.gib("naegel", 40); Spiel.gib("kette"); Spiel.gib("tran", 2); Spiel.gib("teer", 2); Spiel.ausruesten("nagler"); H.karte.kleide_an()
	H.oeffne(Tasche.neu(H)); await w(.3); await foto("tasche"); Spiel.punkte = 9; Spiel.talent_offen = 1; H.oeffne(Bogen.neu(H)); await w(.3); await foto("bogen")
	H.oeffne(Handel.neu(H, "onno")); await w(.3); await foto("handel"); H.seekarte(); await w(.2); H.fenster._waehle("riff"); await w(.3); await foto("seekarte"); H.schliesse()
	Spiel.flaggen["begleiter"] = true
	for o in [["walfriedhof", "krabbe1", ""], ["riff", "rahel", "raeuber"], ["turm", "waerter", ""]]:
		Spiel.hp = Spiel.max_hp(); if o[0] == "riff": Spiel.flaggen["riff_frei"] = true
		H.reise_an(o[0]); await w(.3)
		var L: Figur = H.karte.lotse; L.zelle = H.karte.freie_zelle(H.karte.marken[o[1]] + Vector2i(-4, 2)); L.position = H.karte.mitte(L.zelle); H.karte.grete.zelle = H.karte.freie_zelle(L.zelle + Vector2i(0, 2)); H.karte.grete.position = H.karte.mitte(H.karte.grete.zelle)
		H.karte.kampf.beginne(o[2]); var t := 0.0
		while H.karte.kampf.aktiv and H.karte.kampf.am_zug != L and t < 25: await w(.2); t += .2
		await w(1.0); await foto(o[0])
		if H.karte.kampf.aktiv:
			var z: Array = H.karte.kampf.reihe.filter(func(f): return f.feindlich and not f.tot)
			for f in z:
				if H.karte.kampf.warum_nicht(f) == "": H.karte.kampf.greife_an(f); break
			await w(.36); await foto(o[0] + "_schuss"); await w(.35); await foto(o[0] + "_treffer")
	Spiel.flaggen["evakuiert"] = true; Spiel.flaggen["rumpf_dicht"] = true; H.schluss("auf"); await w(8); H.fenster.weiter(); await w(6); await foto("ende")
