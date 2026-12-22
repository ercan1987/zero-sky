extends Node
## Ablauf: Titel, Figur anlegen, Karten, Stadtplan, Schluss. Haelt alle Fenster.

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
	if karte: karte.ziele_an(false); karte.gesperrt = true

func schliesse() -> void:
	if is_instance_valid(fenster): fenster.queue_free()
	fenster = null
	if karte: karte.gesperrt = false

func offen() -> bool:
	return is_instance_valid(fenster)

func _raeume() -> void:
	schliesse()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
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
		["teufelsberg", 0.0, "2049 schlug ein Meteorit in das Eis der Antarktis ein. Drei Tage später stand das Meer sechzig Meter höher, und der Himmel war zu. Seitdem hat ihn niemand mehr offen gesehen."],
		["quadriga", 0.0, "Von Berlin blieb, was hoch genug war: Dächer, Türme, ein paar Sturköpfe. Dazwischen hängen Kabel. Wer Strom und Netz hat, lebt. Wer keins hat, ist Treibgut."],
		["alex", 0.0, "Du bist eine Strippe. Du ziehst die Kabel zwischen den Inseln der Stadt. Und seit drei Nächten läuft in jedem Auge, das ein Implantat hat, derselbe Zähler rückwärts."]]
	s.fertig.connect(func(): await _zu(); reise_an("alex"))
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
	hud.binde(karte); hud.visible = true; Spiel.speichern(karte.strippe.zelle)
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
			"beitritt": karte.hole_kira(); hud.melde("Kira begleitet dich.")
			"austritt": karte.entlasse_kira(); hud.melde("Kira bleibt zurück.")
			"weg": karte.entferne(a[1])
			"ende": schluss(a[1])
	if karte: karte.aktualisiere_feinde()

func _pluendern(titel_: String, beute: Array, geld: int, k: String) -> void:
	oeffne(Beutefenster.neu(self, titel_, beute, geld, k))

func seekarte() -> void:
	if karte.kampf.aktiv: return
	var s := Seekarte.new(); s.haupt = self; oeffne(s)

func reise(o: String) -> void:
	var stunden := Spiel.reisezeit(Spiel.ort, o)
	await _zu()
	schliesse(); Spiel.zeit_vergeht(stunden)
	Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + stunden); Spiel.kira_hp = mini(46, Spiel.kira_hp + stunden)
	if Spiel.stunden <= 0: return
	reise_an(o)

func _kampfende(sieg: bool) -> void:
	if sieg:
		hud.melde("Der Kampf ist vorbei."); karte.aktualisiere_feinde()
		if Spiel.wut.has(karte.ort):
			hud.melde("%s vergisst das nicht. %s" % [Daten.GRUPPEN[karte.ort], "Es gab Tote. Hier redet niemand mehr mit dir." if int(Spiel.wut[karte.ort].tote) > 0 else "Bleib eine Weile weg, bis sich alle beruhigt haben."], Stil.SENF)
		return
	await get_tree().create_timer(1.4).timeout
	await _zu(.8)
	_raeume(); var n := Niederlage.neu(self); oeffne(n); _auf()

func schluss(art: String) -> void:
	if Spiel.f("ende_da"): return
	Spiel.flaggen["ende_da"] = true
	Spiel.setze_quest("zaehler", 9)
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
		KEY_3: if not offen(): hud.waehle_art("laehmen")
		KEY_4: if not offen(): hud.waehle_art("hacken")
		KEY_M: if not offen() and not karte.kampf.aktiv: hud.melde("Zum Reisen dein Boot am Steg benutzen.")
		KEY_TAB: hud.umsehen()

func _umschalten(n: String, f: Callable) -> void:
	if offen() and fenster.name.begins_with(n): schliesse(); return
	if offen() and not (fenster is Fenster): return
	var c: Control = f.call(); c.name = n; oeffne(c)
