extends Node
## Ablauf: Titel, Lotse anlegen, Karten, Seekarte, Schluss. Haelt alle Fenster.

var karte: Karte
var ui := CanvasLayer.new()
var hud: Hud
var fenster: Control
var blende := ColorRect.new()
var _nach: Array = []

func _ready() -> void:
	add_child(ui)
	hud = Hud.new(); hud.haupt = self; ui.add_child(hud); hud.visible = false
	blende.color = Stil.TINTE; blende.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); blende.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var o := CanvasLayer.new(); o.layer = 20; add_child(o); o.add_child(blende)
	Spiel.aktion.connect(_aktion)
	titel()

func _auf(d := .5) -> void:
	var t := create_tween(); t.tween_property(blende, "color:a", 0.0, d); await t.finished

func _zu(d := .35) -> void:
	var t := create_tween(); t.tween_property(blende, "color:a", 1.0, d); await t.finished

func oeffne(c: Control) -> void:
	schliesse(); fenster = c; ui.add_child(c)
	if karte: karte.gesperrt = true

func schliesse() -> void:
	if is_instance_valid(fenster): fenster.queue_free()
	fenster = null
	if karte: karte.gesperrt = false

func offen() -> bool:
	return is_instance_valid(fenster)

func _raeume() -> void:
	schliesse()
	if karte: karte.queue_free(); karte = null
	hud.visible = false

func titel() -> void:
	_raeume(); Ton.musik("titel")
	var t := Titel.new(); t.haupt = self; oeffne(t); _auf(1.2)

func erstelle() -> void:
	var e := Erstellung.new(); e.haupt = self; oeffne(e)

func starte_neu() -> void:
	await _zu()
	var s := Schlussbilder.new()
	s.bilder = [
		["kielholm", .8, "Vor vierzig Jahren lag Kielholm unter Wasser. Hier fuhren Schiffe, und Lotsen brachten sie sicher durch die Untiefen."],
		["walfriedhof", .25, "Dann ging das Meer. In einer einzigen Nacht, ohne ein Wort. Zurück blieben Salz, Wracks und Menschen, die nicht wussten, wohin."],
		["turm", 0.0, "Du bist der letzte ausgebildete Lotse der Küste. Seit vierzig Jahren gibt es nichts zu lotsen. Und seit drei Nächten blinkt am Horizont Turm 9."]]
	s.fertig.connect(func(): await _zu(); reise_an("kielholm"))
	_raeume(); Ton.musik("titel"); oeffne(s); _auf()

func weiter() -> void:
	var z := Spiel.laden()
	if z.x == -2: return
	await _zu(); reise_an(Spiel.ort, z)

func reise_an(o: String, z := Vector2i(-1, -1)) -> void:
	_raeume(); Spiel.ort = o; Spiel.schleicht = false
	karte = Karte.new(); add_child(karte); move_child(karte, 0)
	karte.lade(o, z)
	karte.rede.connect(func(id, f): rede(id, f))
	karte.pluendern.connect(_pluendern); karte.ausgang.connect(seekarte)
	karte.hinweis.connect(func(t): hud.melde(t))
	karte.kampf.beendet.connect(_kampfende)
	hud.binde(karte); hud.visible = true; Spiel.speichern(karte.lotse.zelle)
	hud.ortsschild(Daten.ORTE[o].n, Daten.ORTE[o].u)
	_auf()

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
			"kampf": karte.kampf.beginne(a[1])
			"beitritt": karte.hole_grete(); hud.melde("Grete begleitet dich.")
			"austritt": karte.entlasse_grete(); hud.melde("Grete bleibt zurück.")
			"weg": karte.entferne(a[1])
			"ende": schluss(a[1])
	if karte: karte.aktualisiere_feinde()

func _pluendern(titel_: String, beute: Array, geld: int, k: String) -> void:
	oeffne(Beutefenster.neu(self, titel_, beute, geld, k))

func seekarte() -> void:
	if karte.kampf.aktiv: return
	var s := Seekarte.new(); s.haupt = self; oeffne(s)

func reise(o: String) -> void:
	var tage := Spiel.reisetage(Spiel.ort, o)
	await _zu()
	schliesse(); Spiel.tag_vergeht(tage)
	Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + 10 * tage); Spiel.grete_hp = mini(46, Spiel.grete_hp + 10 * tage)
	if Spiel.tage <= 0: return
	reise_an(o)

func _kampfende(sieg: bool) -> void:
	if sieg: hud.melde("Der Kampf ist vorbei."); karte.aktualisiere_feinde(); return
	await get_tree().create_timer(1.4).timeout
	await _zu(.8)
	_raeume(); var n := Niederlage.neu(self); oeffne(n); _auf()

func schluss(art: String) -> void:
	if Spiel.f("ende_da"): return
	Spiel.flaggen["ende_da"] = true
	Spiel.setze_quest("blinken", 9)
	await _zu(1.0)
	var s := Schlussbilder.new(); s.bilder = Dialoge.schluss(art); s.abspann = true
	s.fertig.connect(func(): await _zu(1.0); titel())
	_raeume(); Ton.musik("titel")
	if art != "zu": Ton.fx("flut", 0)
	oeffne(s); _auf(1.2)

func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or e.echo or karte == null: return
	if fenster is Dialogfenster: return
	if fenster is Schlussbilder or fenster is Niederlage: return
	match e.keycode:
		KEY_ESCAPE:
			if offen(): schliesse()
			else: oeffne(Menue.neu(self))
		KEY_I: _umschalten("Tasche", func(): return Tasche.neu(self))
		KEY_C: _umschalten("Bogen", func(): return Bogen.neu(self))
		KEY_J: _umschalten("Journal", func(): return Journal.neu(self))
		KEY_SPACE, KEY_ENTER: if not offen(): karte.kampf.beende_zug()
		KEY_S: if not offen(): hud.schleichen()
		KEY_1: if not offen(): hud.waehle_art("normal")
		KEY_2: if not offen(): hud.waehle_art("gezielt")
		KEY_3: if not offen(): hud.waehle_art("laehmen")
		KEY_M: if not offen() and not karte.kampf.aktiv: hud.melde("Zum Reisen den Weg am Kartenrand benutzen.")
		KEY_TAB: karte.zeige_alles = not karte.zeige_alles

func _umschalten(n: String, f: Callable) -> void:
	if offen() and fenster.name.begins_with(n): schliesse(); return
	if offen() and not (fenster is Fenster): return
	var c: Control = f.call(); c.name = n; oeffne(c)
