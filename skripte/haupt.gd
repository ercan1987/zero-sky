extends Node
## Ablauf: Titel, Figur anlegen, Karten, Stadtplan, Schluss. Haelt alle Fenster.

var karte: Karte
var ui := CanvasLayer.new()
var hud: Hud
var fenster: Control
var fahrt: Fahrkarte   # die Reisekarte von Berlin, solange man auf dem Wasser ist
var blende := ColorRect.new()
var _nach: Array = []
var _wort := Stil.text("Einen Moment …", 26, Stil.GRAU)

func _ready() -> void:
	ui.layer = 2; add_child(ui); Karte.nimm_staedte()
	hud = Hud.new(); hud.haupt = self; ui.add_child(hud); hud.visible = false
	blende.color = Stil.TINTE; blende.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); blende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var o := CanvasLayer.new(); o.layer = 20; add_child(o); o.add_child(blende)
	_wort.set_anchors_and_offsets_preset(Control.PRESET_CENTER); _wort.grow_horizontal = Control.GROW_DIRECTION_BOTH; _wort.visible = false; blende.add_child(_wort)
	Spiel.aktion.connect(_aktion)
	titel()

func _auf(d := .5) -> void:
	_wort.visible = false; var t := create_tween(); t.tween_property(blende, "color:a", 0.0, d); await t.finished

func _zu(d := .35) -> void:
	var t := create_tween(); t.tween_property(blende, "color:a", 1.0, d); await t.finished
	_wort.visible = true; await get_tree().process_frame; await get_tree().process_frame

func oeffne(c: Control) -> void:
	schliesse(); fenster = c; ui.add_child(c)
	if karte and not c is Niederlage: Ton.fx("fenster_auf", -9)
	if karte: karte.ziele_an(false); karte.gesperrt = true

func schliesse() -> void:
	if is_instance_valid(fenster):
		if karte: Ton.fx("fenster_zu", -10)
		fenster.queue_free()
	fenster = null
	if karte: karte.gesperrt = is_instance_valid(fahrt)

func offen() -> bool:
	return is_instance_valid(fenster)

func _raeume() -> void:
	schliesse(); Ton.klang("")
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	if is_instance_valid(fahrt): fahrt.queue_free()
	fahrt = null
	if karte: karte.queue_free(); karte = null
	hud.visible = false

func titel() -> void:
	_raeume(); Ton.musik("titel")
	var t := Titel.new(); t.haupt = self; oeffne(t); _auf(1.2)

func erstelle(welt := false) -> void:
	Spiel.talente = []
	var s := Spiegel.new(); s.haupt = self; s.abbruch = titel; s.fertig = func(): werte(welt)
	oeffne(s)

## Zweiter Schritt nach dem Aussehen: Attribute, Fertigkeiten, Implantat
func werte(welt := false) -> void:
	var e := Erstellung.new(); e.haupt = self; e.welt = welt; oeffne(e)

## Aus dem Menue: umziehen, Haare schneiden, Dreck abwaschen
func spiegel() -> void:
	var s := Spiegel.new(); s.haupt = self; s.knopf_weiter = "Fertig"; s.anfang = false; s.abbruch = schliesse; s.fertig = func(): schliesse(); karte.strippe.kleide(); Spiel.speichern(karte.strippe.zelle)
	oeffne(s)

func starte_neu() -> void:
	await _zu()
	var s := Schlussbilder.new()
	s.bilder = Dialoge.vorspann_berlin()
	s.fertig.connect(func(): await _zu(); await _braucht("alex"); reise_an("alex"))
	_raeume(); Ton.musik("titel"); oeffne(s); _auf()

func weiter() -> void:
	var z := Spiel.laden()
	if z.x == -2: return
	if Spiel.kapitel == 2:
		await _zu(); _weltkarte_allein()
		if Spiel.ort == "berlin": return
		var w: Weltkarte = fenster; w._wahl = Daten.heimat(Spiel.ort)
		if Spiel.ort == "see": w._wahl = Spiel.flugziel
		if not await _hole(Daten.heimat(Spiel.ort)) or not await _hole(Spiel.ort): return
	if Spiel.ort == "alex" and not Spiel.f("alex_willkommen"): z = Vector2i(-1, -1) # Spielstand vom alten, kleinen Platz
	await _zu(); if Spiel.kapitel == 1: await _braucht("alex") # dort liegen auch die grossen Gegner
	await _braucht(Spiel.ort); reise_an(Spiel.ort, z)

# --- Kapitel 2: die Welt -----------------------------------------------------------
func _weltkarte_allein() -> void:
	_raeume(); Ton.musik("titel"); var s := Weltkarte.new(); s.haupt = self; oeffne(s); _auf()

func beginne_welt(offen_: bool) -> void:
	Spiel.beginne_welt(offen_); Spiel.speichern()
	var s := Schlussbilder.new(); s.bilder = Dialoge.vorspann_welt()
	s.fertig.connect(func(): await _zu(); _weltkarte_allein())
	_raeume(); Ton.musik("titel"); oeffne(s); _auf()

## Direkteinstieg ohne Berlin: erfahrene Strippe mit Ausruestung und Kira
func starte_welt() -> void:
	Spiel.gib("draht", 12, true); Spiel.gib("gewebe", 8, true); Spiel.gib("keramik", 8, true); Spiel.gib("schaltung", 6, true); Spiel.gib("zelle", 6, true)
	await _zu()
	for k in ["juno_frei", "juno_heim", "juno_code", "wissen_himmel", "begleiter", "kira_getroffen", "evakuiert", "dach_dicht"]: Spiel.flaggen[k] = true
	Spiel.team = ["kira"]
	Spiel.gib_xp(Spiel.xp_bis(14)); Spiel.geld = 260; Spiel.inv = {"messer": 1, "haken": 1, "nagler": 1, "harpune": 1, "naegel": 60, "bolzen": 14, "kette": 1, "tang": 4, "tran": 3, "schrott": 2}
	Spiel.waffe = "nagler"; Spiel.ruestung = "kette"; Spiel.hp = Spiel.max_hp()
	beginne_welt(true)

## Wartet, bis die Karte da ist, und zeigt auf der dunklen Blende, wie weit es ist
func _braucht(o: String) -> void:
	while not Pakete.da(o):
		_wort.visible = true
		if not await Pakete.hole(o, self, func(mb): _wort.text = "%s wird geladen … %d MB" % [Daten.ORTE[o].n, int(mb)]):
			_wort.text = "Keine Verbindung. Neuer Versuch …"; await get_tree().create_timer(3).timeout
	_wort.text = "Einen Moment …"

## Datenpaket der Stadt laden und dabei die Weltkarte beschriften
func _hole(o: String) -> bool:
	if Pakete.da(o): return true
	var w = fenster
	if await Pakete.hole(o, self, func(t): if is_instance_valid(w) and w is Weltkarte: w.laedt(t)): return true
	if is_instance_valid(w) and w is Weltkarte: w.fehler("%s ist gerade nicht erreichbar. Prüf deine Verbindung und versuch es noch einmal." % Daten.ORTE[o].n)
	return false

## Zu Fuss in ein anderes Viertel derselben Stadt
func durchgang(ziel: String) -> void:
	if karte.kampf.aktiv or offen(): return
	var von := karte.ort
	if not Pakete.da(ziel):
		hud.melde("Der Weg wird frei geräumt …", Stil.WASSER)
		if not await Pakete.hole(ziel, self, func(_mb): pass): hud.melde("Dort ist gerade kein Durchkommen. Prüf deine Verbindung.", Stil.KORALLE); return
		if karte == null or karte.ort != von or karte.kampf.aktiv or offen(): return
	await _zu(.25)
	reise_an(ziel, Vector2i(-1, -1), "zum_" + ("haupt" if von == Daten.heimat(von) else von.trim_prefix(Daten.heimat(von) + "_")))

## Nachbarviertel im Hintergrund laden, waehrend du dich umsiehst
func _hole_viertel(o: String) -> void:
	if Haus.erreichbar() and not Pakete.da("hausstille"): Pakete.hole("hausstille", self, func(_mb): pass)
	for v in Daten.karten(o) + ["see"]: if not Pakete.da(v): await Pakete.hole(v, self, func(_mb): pass)

## Was sich ueber dich herumgesprochen hat, seit du zuletzt hier warst
func _neuigkeiten(o: String) -> void:
	for t in Spiel.neuigkeiten(o):
		var k := "gehoert_%s_%s" % [o, t]
		if not Spiel.f(k) and hud: Spiel.flaggen[k] = true; hud.melde("In %s hat es sich herumgesprochen: %s" % [Daten.ORTE[o].n, Daten.TATEN[t].t], Stil.SENF)

## Wer beliebt ist, findet am Anleger etwas vor
func _geschenk(o: String) -> void:
	if Spiel.ansehen(o) < 40 or Spiel.f("geschenk_" + o): return
	Spiel.flaggen["geschenk_" + o] = true; hud.melde("Am Anleger steht ein Paket mit deinem Namen. Darin: etwas Warmes und etwas Nützliches.", Stil.WASSER)
	Spiel.gib("brot", 2, true); Spiel.gib("tran", 2, true); Spiel.gib(["bolzen", "naegel", "leucht"].pick_random(), 10, true)

func reise_an(o: String, z := Vector2i(-1, -1), tor := "") -> void:
	_raeume(); Spiel.ort = o; Spiel.schleicht = false
	Figur.vergiss()
	karte = Karte.new(); add_child(karte); move_child(karte, 0)
	karte.lade(o, z, tor)
	karte.rede.connect(func(id, f): rede(id, f))
	karte.pluendern_m.connect(func(t, b, m, w, v): oeffne(Beutefenster.neu(self, t, b, 0, "", m, w, v)))
	karte.pluendern.connect(_pluendern); karte.ausgang.connect(seekarte); karte.durchgang.connect(durchgang)
	karte.hinweis.connect(func(t): hud.melde(t))
	karte.betreten.connect(func(h): _betreten(o, h))
	karte.kampf.beendet.connect(_kampfende)
	Spiel.flaggen["war_" + o] = true
	hud.binde(karte); hud.visible = true; Spiel.speichern(karte.strippe.zelle)
	hud.ortsschild(Daten.ORTE[o].n, Daten.ORTE[o].u)
	if karte.stadt and Spiel.kapitel == 2 and not Spiel.f(o + "_gross"): Spiel.flaggen[o + "_gross"] = true; hud.melde("%s ist groß. Der Plan oben rechts (Taste M) zeigt dir, was du schon kennst." % Daten.ORTE[o].n, Stil.SENF)
	if Spiel.kapitel == 2: _hole_viertel(karte.heim)
	_hole_nach()
	if o == "alex" and Spiel.kapitel == 1 and not Spiel.f("alex_willkommen"): Spiel.flaggen["alex_willkommen"] = true; hud.melde("Der Boden ist weich und schmatzt. Neben dir liegt deine Kapsel. Die Frau, die dich abgeschnitten hat, heißt Hatice und wartet im Foyer des Fernsehturms. Der Plan oben rechts (Taste M) zeigt dir den Weg.", Stil.SENF)
	if o == "see" and Spiel.f("beute_feind") and not Spiel.f("beute_weg"): get_tree().create_timer(1.2).timeout.connect(func(): if karte and karte.ort == "see" and not karte.kampf.aktiv: karte.kampf.beginne("beute"))
	if Spiel.kapitel == 2 and o == karte.heim: _neuigkeiten(o); _geschenk(o); Crew.hinweis(self, o)
	if o == "hausstille": Haus.beginne(self)
	if Akt3.steckt_an(o): _spaeter("rauschen", o)
	elif Spiel.kapitel == 2 and Daten.in_welt(o) and Haus.ruft() != "": _spaeter(Haus.ruft(), o)
	_auf()

## Kurz nach der Ankunft meldet sich etwas
func _spaeter(id: String, o: String) -> void:
	await get_tree().create_timer(2.2).timeout
	if karte and karte.ort == o and not karte.kampf.aktiv and not offen() and not is_instance_valid(fahrt) and (id != "rauschen" or Akt3.steckt_an(o)): rede(id, null)

## Beim ersten Mal steht gross da, wo man ist, danach nur noch als Meldung
func _betreten(o: String, h: String) -> void:
	if h == "" or not hud: return
	var k := "war_%s_%s" % [o, h]
	if Spiel.f(k): hud.melde(h, Stil.WASSER); return
	Spiel.flaggen[k] = true; hud.ortsschild(h, Daten.gross(o).HAEUSER.get(h, "")); Spiel.gib_xp(10)

func rede(id: String, f: Figur) -> void:
	if karte.kampf.aktiv: return
	var d := Dialogfenster.new(); d.haupt = self; d.setup(id, f); oeffne(d)
	d.vorbei.connect(func(): schliesse(); _erledige())

func _aktion(art: String, w: String) -> void:
	_nach.append([art, w])
	if not offen(): _erledige.call_deferred()

func _erledige() -> void:
	var l := _nach; _nach = []
	for a in l:
		match a[0]:
			"laden": oeffne(Handel.neu(self, a[1]))
			"einbau": oeffne(Einbau.neu(self, a[1]))
			"kampf": karte.kampf.beginne(a[1])
			"nacht": Nacht.tu(self, a[1])
			"beitritt": karte.hole_begleiter(a[1]); hud.melde("%s begleitet dich." % Daten.FIGUREN[a[1]].n)
			"austritt": karte.entlasse(a[1]); hud.melde("%s bleibt zurück." % Daten.FIGUREN[a[1]].n)
			"weg": karte.entferne(a[1])
			"ende": beende(a[1])
			"akt": _akt(a[1])
			"haus": if a[1] == "leer": rede("h_leer", null)
			"sagt":
				var wer: String = a[1].get_slice("|", 0); hud.melde("%s: »%s«" % [Daten.FIGUREN[wer].n, a[1].get_slice("|", 1)], Stil.SALZ)
			"himmel": if karte: karte.himmel(a[1])
	Implantate.lohn()
	if karte: karte.aktualisiere_feinde()

func _akt(w: String) -> void:
	var was := w.get_slice(":", 1)
	match w.get_slice(":", 0):
		"2": Akt2.tu(self, was)
		"3": Akt3.tu(self, was)
		"4": Akt4.tu(self, was)

## Der Hebel am Teufelsberg: Davor steht der Chor
func beende(art: String) -> void:
	if Akt4.chor_noetig(art): Akt4.beginne(self, art); return
	schluss(art)

func _hole_nach() -> void:
	if not Pakete.kleider_da():
		await Pakete.hole_kleider(Ton)
		if is_instance_valid(karte) and is_instance_valid(karte.strippe): karte.strippe.kleide()
	Pakete.hole_sterben(Ton)

func _pluendern(titel_: String, beute: Array, geld: int, k: String) -> void:
	oeffne(Beutefenster.neu(self, titel_, beute, geld, k))

func seekarte() -> void:
	if karte.kampf.aktiv: return
	if Spiel.f("nacht_an"): hud.melde("Das Wasser ist schwarz, und es ist jemand darin. Nicht jetzt.", Stil.KORALLE); return
	if Spiel.kapitel == 1:
		if karte.ort == "alex" and not Spiel.f("hatice_getroffen") and not Spiel.wut.has("alex"): hud.melde("Das Boot liegt an einer Kette. Am Schloss hängt ein Schild: »Nur auf Wort von Hatice.« Sie wartet im Foyer des Fernsehturms.", Stil.SENF); Ton.fx("schloss_zu"); return
		if Spiel.wut.has("alex"): Spiel.flaggen["boot_frei"] = true # wer sich mit allen anlegt, fragt nicht mehr
		if karte.ort == "alex" and (Nacht.boot_zu() or Nacht.steht_aus()): rede("n_boot", null); return
		if Akt2.kiel_steht_im_weg(karte.ort): Akt2.beginne_kiel(self); return
		fahre(); return
	if karte.ort == "see": await _zu(); reise_an(Spiel.flugziel); return
	if karte.ort == "hausstille" and Spiel.f("haus_alarm"): hud.melde("Nicht jetzt. Hinter dir gehen Türen auf.", Stil.KORALLE); return
	var s := Weltkarte.new(); s.haupt = self; oeffne(s)

# --- Unterwegs in Berlin ------------------------------------------------------------------
func fahre(nur_schauen := false) -> void:
	schliesse(); hud.blick_zu()
	if is_instance_valid(fahrt): fahrt.queue_free()
	if Spree.LAGE.has(karte.ort): Spiel.boot = [Spree.LAGE[karte.ort].x, Spree.LAGE[karte.ort].y]
	fahrt = Fahrkarte.new(); fahrt.haupt = self; fahrt.nur_schauen = nur_schauen; ui.add_child(fahrt); ui.move_child(fahrt, hud.get_index() + 1)
	karte.gesperrt = true; hud.visible = false; Ton.fx("fenster_auf", -9)

func an_land() -> void:
	if not is_instance_valid(fahrt): return
	fahrt.queue_free(); fahrt = null; karte.gesperrt = false; hud.visible = true; hud.frisch(); Ton.musik(Daten.ORTE[karte.ort].musik)

func lande(o: String) -> void:
	if karte and karte.ort == o: an_land(); return
	if o == "alex": await _braucht(o)
	await _zu(); reise_an(o)

func zu_spaet() -> void: schluss("spaet")

## Etwas passiert auf dem Wasser: Fundort oder Begegnung
func karten_ereignis(id: String) -> void:
	if id in ["e_raeuber", "e_krabben", "f_flak", "f_flugfeld"]: Pakete.hole("see", self, func(_mb): pass) # koennte zum Kampf werden
	var d := Dialogfenster.new(); d.haupt = self; d.setup(id, null); _nach = []; oeffne(d)
	await d.vorbei
	var l := _nach; _nach = []; schliesse()
	for a in l:
		match a[0]:
			"laden":
				oeffne(Handel.neu(self, a[1]))
				while offen(): await get_tree().process_frame
			"ende": schluss(a[1]); return
			"akt": _akt(a[1]); return
			"see":
				await _zu(); await _braucht("see"); Spiel.see = a[1]; Spiel.tote.erase("see"); Spiel.leichen.erase("see"); Spiel.flaggen.erase("beute_weg"); Spiel.flaggen.erase("beute_feind")
				for k in Reise.TRUHE: Spiel.kisten.erase("see/" + k)
				if a[1] == "seil": Spiel.flaggen["beute_feind"] = true
				reise_an("see"); return
	if is_instance_valid(fahrt): fahrt.frisch()

func reise(o: String) -> void:
	if o == "alex": await _braucht(o)
	if not await _hole(o): return
	var stunden := Spiel.reisezeit(Spiel.ort, o)
	await _zu()
	var spaet: Array = []; var merke := func(t: String, c: Color): spaet.append([t, c]) # Meldungen unterwegs zeigt erst die Ankunft
	if Spiel.kapitel == 2: Spiel.meldung.connect(merke)
	schliesse(); Spiel.zeit_vergeht(stunden)
	Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + stunden)
	for i in Spiel.team: Spiel.team_hp[i] = mini(Spiel.team_max(i), Spiel.team_leben(i) + stunden)
	if Spiel.stunden <= 0 and Spiel.kapitel == 1: return
	var ziel := o
	if Spiel.kapitel == 2 and not ruhige_fluege:
		var e := Reise.waehle(stunden)
		if e != "": ziel = await _begegnung(e, o)
	if Spiel.meldung.is_connected(merke): Spiel.meldung.disconnect(merke)
	reise_an(ziel)
	for m in spaet.slice(-6): hud.melde(m[0], m[1])

var ruhige_fluege := false

## Etwas passiert unterwegs. Gibt zurueck, wo es weitergeht: am Ziel oder auf dem treibenden Wrack
func _begegnung(e: String, ziel: String) -> String:
	Spiel.flaggen["seen_" + e] = true; var wrack: bool = await Pakete.hole("see", self, func(_mb): pass)
	_raeume(); var p: Panorama = null; Ton.musik("wildnis")
	if wrack: p = Panorama.new(); ui.add_child(p); p.zeige("see", 0.0)
	var d := Dialogfenster.new(); d.haupt = self; d.setup(e, null); oeffne(d); _nach = []; _auf()
	await d.vorbei
	var l := _nach; _nach = []; schliesse(); var hin := ziel
	for a in l:
		match a[0]:
			"laden":
				oeffne(Handel.neu(self, a[1]))
				while offen(): await get_tree().process_frame
			"see":
				if wrack:
					Spiel.see = a[1]; Spiel.flugziel = ziel; hin = "see"; Spiel.tote.erase("see"); Spiel.leichen.erase("see"); Spiel.flaggen.erase("beute_weg"); Spiel.flaggen.erase("beute_feind")
					for k in Reise.TRUHE: Spiel.kisten.erase("see/" + k)
					if a[1] != "tanker": Spiel.flaggen["beute_feind"] = true
			"sagt": Spiel.meldung.emit("%s: »%s«" % [Daten.FIGUREN[a[1].get_slice("|", 0)].n, a[1].get_slice("|", 1)], Stil.SALZ)
	await _zu(.3)
	if p: p.queue_free()
	return hin

func _kampfende(sieg: bool) -> void:
	if karte.kampf.gruppe == "abholer": Nacht.nach_kampf(self, sieg); return
	if Bosse.ist(karte.kampf.gruppe): Bosse.nach_kampf(self, karte.kampf.gruppe, sieg); return
	if sieg:
		var fi: int = [0, 0, 6, 14][Ausbau.stufe("filter")]
		if fi > 0 and Spiel.hp > 0: Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + fi); Spiel.geaendert.emit()
		hud.melde("Der Kampf ist vorbei."); karte.aktualisiere_feinde()
		if Spiel.wut.has(karte.heim):
			hud.melde("%s vergisst das nicht. %s" % [Daten.GRUPPEN[karte.heim], "Es gab Tote. Hier redet niemand mehr mit dir." if int(Spiel.wut[karte.heim].tote) > 0 else "Bleib eine Weile weg, bis sich alle beruhigt haben."], Stil.SENF)
		return
	await get_tree().create_timer(3.4).timeout # man sieht sich fallen und liegen
	await _zu(1.4)
	_raeume(); var n := Niederlage.neu(self); oeffne(n); _auf()

func schluss(art: String) -> void:
	if Spiel.f("ende_da"): return
	Spiel.flaggen["ende_da"] = true
	if art != "welt": Spiel.setze_quest("zaehler", 9); Spiel.merke_berlin()
	await _zu(1.0)
	if art == "welt": # die Schlussbilder brauchen alle Staedte
		_weltkarte_allein(); (fenster as Weltkarte)._b.disabled = true
		for o in Daten.REIHE:
			if not Pakete.da(o): (fenster as Weltkarte)._wahl = o; await _hole(o)
		await _zu(.6)
	var s := Schlussbilder.new(); s.abspann = true
	s.bilder = Dialoge.schluss_welt() if art == "welt" else Dialoge.schluss(art); s.kapitelende = art != "welt"
	s.fertig.connect(func():
		await _zu(1.0)
		if s.weiter_gehts: beginne_welt(art != "zu")
		else: titel())
	_raeume(); Ton.musik("titel")
	if art != "zu" and (art != "welt" or Spiel.offene() >= 4): Ton.fx("flut", 0)
	oeffne(s); _auf(1.2)

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or karte == null: return
	if fenster is Dialogfenster: return
	if fenster is Schlussbilder or fenster is Niederlage: return
	if is_instance_valid(fahrt) and not e.keycode in [KEY_ESCAPE, KEY_I, KEY_C, KEY_J, KEY_M]: return
	match e.keycode:
		KEY_ESCAPE:
			if offen(): schliesse()
			elif is_instance_valid(fahrt): if fahrt._land.visible: an_land()
			elif is_instance_valid(hud._blick): hud.blick_zu()
			elif karte.zielen: karte.ziele_an(false)
			else: oeffne(Menue.neu(self))
		KEY_I: _umschalten("Tasche", func(): return Tasche.neu(self))
		KEY_C: _umschalten("Bogen", func(): return Bogen.neu(self))
		KEY_J: _umschalten("Journal", func(): return Journal.neu(self))
		KEY_SPACE, KEY_ENTER: if not offen() and karte.kampf.aktiv: hud.beende()
		KEY_A: if not offen(): hud.ziele()
		KEY_Q: if not offen(): hud.wechsle_waffe()
		KEY_H: if not offen(): hud.heile()
		KEY_S: if not offen(): hud.schleichen()
		KEY_1: if not offen(): hud.waehle_art("normal")
		KEY_2: if not offen(): hud.waehle_art("gezielt")
		KEY_3: if not offen(): hud.waehle_art("spezial")
		KEY_4: if not offen(): hud.waehle_art("hacken")
		KEY_5, KEY_6, KEY_7: if not offen(): hud.greife_guertel(e.keycode - KEY_5)
		KEY_M when is_instance_valid(fahrt): if fahrt._land.visible: an_land()
		KEY_M when karte.stadt: plan()
		KEY_M when Spiel.kapitel == 1: if not offen() and not karte.kampf.aktiv: fahre(true)
		KEY_M: if not offen() and not karte.kampf.aktiv: hud.melde("Zum Reisen den Kormoran am Anleger benutzen.")
		KEY_TAB: hud.umsehen()

## Plan der grossen Stadt
func plan() -> void:
	if karte.stadt and not karte.kampf.aktiv: _umschalten("Ortsplan", func(): return Ortsplan.neu(self))

## Vom Plan aus an einen bekannten Ort, mit allen, die dabei sind
func springe(marke: String) -> void:
	schliesse(); karte.gesperrt = true; await _zu(.3)
	karte.setze_ab(marke); karte.gesperrt = false; Ton.fx("schritt0", -8); _auf(.4)

func _umschalten(n: String, f: Callable) -> void:
	if offen() and fenster.name.begins_with(n): schliesse(); return
	if offen() and not (fenster is Fenster): return
	var c: Control = f.call(); c.name = n; oeffne(c)
