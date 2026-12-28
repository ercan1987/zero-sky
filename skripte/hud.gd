class_name Hud extends Control
## Anzeige im Spiel: Aktionsleiste (Leben, Waffe, Angriffsarten, Menue), Aktionspunkte, Windrose, Schilder, Meldungen.
var haupt: Node
var karte: Karte
var _log: VBoxContainer
var _leiste: Schild
var _waffe: Waffenkarte
var _arten := {}
var _wechsel: Aktionsknopf
var _heil: Aktionsknopf
var _schl: Aktionsknopf
var _zeig: Aktionsknopf
var _ende: Aktionsknopf
var _guertel: Array = []
var _plan: Aktionsknopf
var _pegel: Control
var _tage: Label
var _tag: Label
var _namen: Control
var _ort: Control
var _belegt: Array[Rect2] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; theme = Stil.thema
	_namen = Control.new(); _namen.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _namen.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_namen); _namen.draw.connect(_male_namen)
	_log = VBoxContainer.new(); _log.position = Vector2(26, 22); _log.custom_minimum_size.x = 560; _log.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_log)
	_leiste = Schild.neu(14); _leiste.anchor_left = .5; _leiste.anchor_right = .5; _leiste.anchor_top = 1; _leiste.anchor_bottom = 1
	add_child(_leiste)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); _leiste.add_child(h)
	_pegel = Control.new(); _pegel.custom_minimum_size = Vector2(164, 116); _pegel.draw.connect(_male_pegel.bind(_pegel)); h.add_child(_pegel); Spiel.geaendert.connect(_pegel.queue_redraw)
	_waffe = Waffenkarte.new(); _waffe.hud = self; _waffe.pressed.connect(func(): Ton.fx("klick", -10)); _waffe.pressed.connect(ziele); h.add_child(_waffe)
	var g := _raster(h, 2)
	for a: String in Kampf.ARTEN:
		var b := Aktionsknopf.neu(a, Kampf.ARTEN[a][0], str(_arten.size() + 1), func(): waehle_art(a), Vector2(122, 54)); b.farbe = Stil.KORALLE; _arten[a] = b; g.add_child(b)
	_arten.normal.tooltip_text = "Normaler Angriff zu den Kosten der Waffe"; _arten.gezielt.tooltip_text = "Rumpf, Beine, Arme oder Kopf: jede Zone wirkt anders. +2 AP"; _arten.hacken.tooltip_text = "4 AP, braucht keine Waffe. Überlastet Drohnen und Implantate"
	var v := _raster(h, 1)
	_wechsel = Aktionsknopf.neu("wechseln", "Waffe", "Q", wechsle_waffe, Vector2(138, 54)); _wechsel.tooltip_text = "Wechselt zwischen deinen beiden Händen. Ist die zweite leer, kommt die nächste Waffe aus der Tasche. Im Kampf 1 AP"; v.add_child(_wechsel)
	_heil = Aktionsknopf.neu("heilen", "Heilen", "H", heile, Vector2(138, 54)); _heil.tooltip_text = "Benutzt das passende Heilmittel aus der Tasche. Im Kampf 2 AP"; v.add_child(_heil)
	var gv := VBoxContainer.new(); gv.add_theme_constant_override("separation", 7); h.add_child(gv)
	for i in 3: var gk := Guertelknopf.neu(self, i); gv.add_child(gk); _guertel.append(gk)
	var t := ColorRect.new(); t.color = Color(Stil.WASSER, .22); t.custom_minimum_size = Vector2(2, 0); t.mouse_filter = MOUSE_FILTER_IGNORE; h.add_child(t)
	var m := _raster(h, 3); var gr := Vector2(125, 54)
	m.add_child(Aktionsknopf.neu("tasche", "Tasche", "I", func(): haupt._umschalten("Tasche", func(): return Tasche.neu(haupt)), gr))
	_wknopf = Aktionsknopf.neu("werte", "Werte", "C", func(): haupt._umschalten("Bogen", func(): return Bogen.neu(haupt)), gr); m.add_child(_wknopf)
	m.add_child(Aktionsknopf.neu("auftrag", "Aufträge", "J", func(): haupt._umschalten("Journal", func(): return Journal.neu(haupt)), gr))
	_schl = Aktionsknopf.neu("schleichen", "Schleichen", "S", schleichen, gr); m.add_child(_schl)
	_zeig = Aktionsknopf.neu("zeigen", "Umsehen", "Tab", umsehen, gr); _zeig.tooltip_text = "Zeigt alle Dinge und Personen mit Namen"; m.add_child(_zeig)
	m.add_child(Aktionsknopf.neu("menue", "Menü", "Esc", func(): haupt.oeffne(Menue.neu(haupt)), gr))
	_ende = Aktionsknopf.neu("weiter", "Zug", "", beende, Vector2(142, 116)); _ende.farbe = Stil.KORALLE; _ende.an = true; h.add_child(_ende)
	var ap := Control.new(); ap.name = "AP"; ap.anchor_left = .5; ap.anchor_right = .5; ap.anchor_top = 1; ap.anchor_bottom = 1; ap.offset_left = -520; ap.offset_right = 520; ap.offset_top = -212; ap.offset_bottom = -166; ap.mouse_filter = MOUSE_FILTER_IGNORE; ap.draw.connect(_male_ap.bind(ap)); add_child(ap)
	var r := Schild.neu(16); r.anchor_left = 1; r.anchor_right = 1; r.offset_left = -236; r.offset_right = -20; r.offset_top = 18; r.grow_horizontal = GROW_DIRECTION_BEGIN; r.name = "Ecke"; add_child(r)
	var rv := VBoxContainer.new(); rv.add_theme_constant_override("separation", 2); r.add_child(rv)
	_tage = Stil.text("", 27, Stil.KORALLE, Stil.eng_fett); _tage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rv.add_child(_tage)
	_plan = Aktionsknopf.neu("plan", "Plan", "M", func(): if karte.stadt: haupt.plan() else: haupt.fahre(true), Vector2(180, 50)); _plan.tooltip_text = "Stadtplan: bekannte Orte anklicken und hingehen"; rv.add_child(_plan)
	var wr := Control.new(); wr.name = "Wind"; wr.custom_minimum_size = Vector2(180, 142); wr.draw.connect(_male_wind.bind(wr)); rv.add_child(wr)
	_tag = Stil.text("", 23, Stil.SALZ, Stil.eng_fett); _tag.add_theme_stylebox_override("normal", Stil.kasten(Color(Stil.TINTE, .92), 5, 12, 5)); _tag.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_tag); _tag.visible = false
	Spiel.meldung.connect(melde); Spiel.geaendert.connect(frisch)

var _wknopf: Aktionsknopf
func _raster(h: Control, n: int) -> GridContainer:
	var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", 8); g.add_theme_constant_override("v_separation", 8); h.add_child(g); return g

func binde(k: Karte) -> void:
	karte = k
	for s in [k.kampf.gestartet, k.kampf.zug_gewechselt, k.zielwechsel]: s.connect(frisch)
	k.kampf.beendet.connect(func(_s): frisch())
	k.kampf.zonenwahl.connect(zonenwahl); k.kampf.zug_gewechselt.connect(_zonen_zu)
	k.kampf.gestartet.connect(func(): blick_zu(); ortsschild("Kampf", "Achte auf den Wind"))
	k.blick.connect(blicke); k.blick_zu.connect(blick_zu); blick_zu()
	Fenster.leere(_log); frisch()

func frisch() -> void:
	if karte == null or not is_instance_valid(karte): return
	var k := karte.kampf; var dran := not k.aktiv or (k.am_zug == karte.strippe)
	_waffe.frisch(); _pegel.queue_redraw(); var offen := Spiel.punkte + Spiel.attr_offen + Spiel.lern_offen; _wknopf.farbe = Stil.SENF if offen > 0 else Stil.WASSER; _wknopf.setze("Werte", "Talent frei" if Spiel.lern_offen > 0 else ("%d frei" % offen if offen > 0 else ""))
	for a in _arten:
		_arten[a].disabled = not dran; _arten[a].an = k.art == a
		_arten[a].setze(Waffen.zug()[0] if a == "spezial" else Kampf.ARTEN[a][0], "%d AP" % (Kampf.hack_ap() if a == "hacken" else Kampf.waffe_ap() + int(Kampf.aufschlag(a)[0])))
	var zu := Waffen.zug(); _arten.spezial.zeichen = "zug_" + Waffen.fam(); _arten.spezial.tooltip_text = "%s: %s.\n+%d AP%s" % [zu[0], zu[3], zu[1], ", %d %% Treffer" % zu[2] if zu[2] != 0 else ""]
	var w := _waffen(); _wechsel.disabled = not dran or w.size() < 2; for gk in _guertel: gk.frisch(dran)
	_wechsel.setze("Wechseln", Daten.GEGENSTAENDE[Spiel.waffe2].n if Spiel.waffe2 != "" else "%d dabei" % (w.size() - 1))
	var hm := _heilmittel(); _heil.disabled = not dran or hm == "" or Spiel.hp >= Spiel.max_hp()
	_heil.setze("Heilen", "%d dabei" % _heilzahl())
	_schl.disabled = k.aktiv; _schl.an = Spiel.schleicht; _zeig.an = karte.zeige_alles
	_ende.visible = k.aktiv; _ende.disabled = k.am_zug != karte.strippe
	if k.nur_fluechtende(): _ende.setze("Laufen", "lassen")
	else: _ende.setze("Zug", "beenden")
	_tage.text = "Zähler  %03d h" % maxi(0, Spiel.stunden) if Spiel.kapitel == 1 else "Stationen  %d/10" % Spiel.entschieden()
	get_node("Ecke").find_child("Wind", true, false).visible = k.aktiv; _plan.visible = (karte.stadt != null or Spiel.kapitel == 1) and not k.aktiv
	_mittig.call_deferred()

## Die Leiste wird im Kampf breiter und bleibt trotzdem in der Mitte
func _mittig() -> void:
	var m := _leiste.get_combined_minimum_size()
	_leiste.offset_left = -m.x / 2; _leiste.offset_right = m.x / 2; _leiste.offset_top = -14 - m.y; _leiste.offset_bottom = -14
	var e: Control = get_node("Ecke"); var n := e.get_combined_minimum_size()
	e.offset_left = -20 - maxf(n.x, 216); e.offset_right = -20; e.offset_bottom = e.offset_top + n.y

# --- Aktionen --------------------------------------------------------------------
## Waffe anklicken: Zielmodus an oder aus
func ziele() -> void:
	if karte.kampf.aktiv and (karte.kampf.am_zug != karte.strippe or karte.kampf.beschaeftigt): return
	karte.kampf.wurf = ""; karte.ziele_an(not karte.zielen)

func waehle_art(a: String) -> void:
	var k := karte.kampf
	if k.aktiv and k.am_zug != karte.strippe: return
	k.art = a; k.wurf = ""; Ton.fx("klick", -10)
	if not k.aktiv: karte.ziele_an(true)
	frisch()

## Gezielter Angriff: Wohin genau?
var _zonen: Control
func zonenwahl(z: Figur) -> void:
	_zonen_zu(); var s := Schild.neu(14); _zonen = s; add_child(s); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); s.add_child(v)
	v.add_child(Stil.text("Wohin zielst du?", 22, Stil.SALZ, Stil.fett)); var k := karte.kampf
	var zn := k.zonen_von(z)
	for i: String in zn:
		k.zone = i; var c := k.chance(karte.strippe, z)
		var b := Stil.knopf("%s   %d %%\n%s" % [zn[i][0], c, zn[i][2]], func(): _zonen_zu(); k.zone = i; k.greife_an(z), 19); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size.x = 270; v.add_child(b)
	k.zone = ""; v.add_child(Stil.knopf("Doch nicht", _zonen_zu, 18))
	var q: Vector2 = karte.get_viewport().get_canvas_transform() * z.scheitel(); s.reset_size.call_deferred()
	s.position = (q + Vector2(50, -60)).clamp(Vector2(10, 10), size - Vector2(330, 520))

func _zonen_zu() -> void:
	if is_instance_valid(_zonen): _zonen.queue_free()
	_zonen = null

## Rechtsklick: ansehen und benutzen
var _blick: Blickmenue
func blicke(w: Variant, z: Vector2i) -> void:
	blick_zu(); Ton.fx("klick", -12); _blick = Blickmenue.zeige(self, karte, w, z, _namen.get_local_mouse_position())

func blick_zu() -> void:
	if is_instance_valid(_blick): _blick.queue_free()
	_blick = null

func beende() -> void:
	if karte.kampf.nur_fluechtende(): karte.kampf.lass_laufen()
	else: karte.kampf.beende_zug()

func umsehen() -> void:
	karte.zeige_alles = not karte.zeige_alles; frisch()

func schleichen() -> void:
	if karte.kampf.aktiv: return
	Spiel.schleicht = not Spiel.schleicht; frisch()

func _waffen() -> Array:
	var r: Array = ["faust"]
	for d: String in Spiel.inv:
		if Daten.GEGENSTAENDE[d].art == "waffe": r.append(d)
	return r

func wechsle_waffe() -> void:
	var k := karte.kampf; var w := _waffen()
	if w.size() < 2: return
	if k.aktiv and (k.am_zug != karte.strippe or k.beschaeftigt): return
	if k.aktiv and karte.strippe.ap < 1 and not Talente.hat("finger"): melde("Zu wenig Aktionspunkte (1 nötig)."); return
	if Spiel.waffe2 != "": var a := Spiel.waffe; Spiel.waffe = Spiel.waffe2; Spiel.waffe2 = "" if a == "faust" else a
	else: Spiel.waffe = w[(w.find(Spiel.waffe) + 1) % w.size()]
	karte.kleide_an(); Ton.fx("klick"); k.waffenwechsel(); Spiel.geaendert.emit()

func _heilzahl() -> int:
	var n := 0
	for d: String in Spiel.inv:
		if Daten.GEGENSTAENDE[d].art == "heilung": n += int(Spiel.inv[d])
	return n

## Das staerkste Mittel, das nicht verschwendet wird, sonst das schwaechste
func _heilmittel() -> String:
	var fehlt := Spiel.max_hp() - Spiel.hp; var best := ""; var bw := -1; var klein := ""; var kw := 999
	for d: String in Spiel.inv:
		if Daten.GEGENSTAENDE[d].art != "heilung": continue
		var n := int(Daten.GEGENSTAENDE[d].heil)
		if n <= fehlt and n > bw: bw = n; best = d
		if n < kw: kw = n; klein = d
	return best if best != "" else klein

func heile() -> void:
	var d := _heilmittel()
	if d == "" or Spiel.hp >= Spiel.max_hp(): return
	if karte.kampf.aktiv: karte.kampf.heile_im_kampf(d)
	else: Spiel.heile(d)

## Was am Guertel haengt, ist ohne Tasche zur Hand
func greife_guertel(i: int) -> void:
	var d: String = Spiel.guertel[i]; var k := karte.kampf
	if d == "": haupt._umschalten("Tasche", func(): return Tasche.neu(haupt, "inhalt")); return
	if not Spiel.hat(d): melde("Kein %s mehr." % Daten.GEGENSTAENDE[d].n); return
	if k.aktiv and (k.am_zug != karte.strippe or k.beschaeftigt): return
	if Daten.GEGENSTAENDE[d].art == "wurf": nimm_wurf(d); return
	if Spiel.hp >= Spiel.max_hp() and Spiel.wunden.is_empty(): melde("Du hast noch alle Lebenspunkte."); return
	if k.aktiv: k.heile_im_kampf(d)
	else: Spiel.heile(d)

## Etwas zum Werfen in die Hand nehmen: danach ein Feld oder jemanden anklicken. Noch einmal steckt es wieder weg
func nimm_wurf(d: String) -> void:
	var k := karte.kampf
	if k.aktiv and (k.am_zug != karte.strippe or k.beschaeftigt): return
	if k.wurf == d: k.wurf = ""; karte.ziele_an(false); frisch(); return
	if k.aktiv and karte.strippe.ap < Waffen.wurf_ap(): melde("Zu wenig Aktionspunkte (%d nötig)." % Waffen.wurf_ap()); return
	k.wurf = d; Ton.fx("nehmen"); karte.ziele_an(true); melde("%s in der Hand. Klick wirft, Rechtsklick steckt sie weg." % Daten.GEGENSTAENDE[d].n if d != "fangnetz" else "Fangnetz in der Hand. Klick wirft, Rechtsklick steckt es weg."); frisch()

# --- Meldungen -------------------------------------------------------------------
func melde(t: String, c := Stil.SALZ) -> void:
	var l := Stil.text(t, 22, c, null, true); l.custom_minimum_size.x = 560
	l.add_theme_stylebox_override("normal", Stil.kasten(Color(Stil.TINTE, .78), 5, 12, 4)); l.mouse_filter = MOUSE_FILTER_IGNORE
	_log.add_child(l)
	while _log.get_child_count() > 7:
		var a := _log.get_child(0); _log.remove_child(a); a.queue_free()
	var tw := l.create_tween(); tw.tween_interval(maxf(7.0, t.length() * .07)); tw.tween_property(l, "modulate:a", 0.0, 1.0); tw.tween_callback(l.queue_free)

func ortsschild(a: String, b: String) -> void:
	if is_instance_valid(_ort): _ort.queue_free()
	var s := Schild.neu(26); s.anchor_left = .5; s.anchor_right = .5; s.anchor_top = .16; s.anchor_bottom = .16; s.grow_horizontal = GROW_DIRECTION_BOTH; s.mouse_filter = MOUSE_FILTER_IGNORE; _ort = s; add_child(s)
	var v := VBoxContainer.new(); s.add_child(v)
	for t in [Stil.text(a, 50, Stil.SALZ, Stil.schwer), Stil.text(b, 24, Stil.WASSER)]: t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t)
	s.modulate.a = 0; var tw := s.create_tween(); tw.tween_property(s, "modulate:a", 1.0, .4); tw.tween_interval(1.5); tw.tween_property(s, "modulate:a", 0.0, .6); tw.tween_callback(s.queue_free)

func _process(_dt: float) -> void:
	if not visible or not is_instance_valid(karte): return
	get_node("AP").queue_redraw(); _namen.queue_redraw()
	var w := get_node("Ecke").find_child("Wind", true, false)
	if w.visible: w.queue_redraw()
	if karte.zielen and not karte.kampf.aktiv: karte.strippe.ap = Spiel.max_ap()
	karte.pruefe_schwebt(); var s = karte.schwebt
	if not (s is Figur) or not is_instance_valid(s) or haupt.offen(): _tag.visible = false; return
	_tag.text = _figurtext(s); _tag.visible = true; _tag.reset_size(); var q: Vector2 = karte.get_viewport().get_canvas_transform() * s.scheitel() + Vector2(46, 4)
	if q.x + _tag.size.x > size.x - 8: q.x -= 92 + _tag.size.x
	_tag.position = q.clamp(Vector2(8, 8), size - _tag.size - Vector2(8, 170))
	_tag.add_theme_color_override("font_color", Stil.KORALLE.lightened(.35) if karte.zielen and not s.tot else Stil.SALZ)

func _figurtext(s: Figur) -> String:
	var t := s.anzeigename(); var k := karte.kampf
	if s.daten.has("fass"):
		if not karte.zielen and not (k.aktiv and k.am_zug == karte.strippe): return t + "\nExplodiert bei einem Treffer"
		var w := k.warum_nicht(s); return t + ("\n%d %% Treffer · %d AP\nSchaden im Umkreis, danach Feuer" % [k.chance(karte.strippe, s), k.angriff_ap()] if w == "" else "\n" + w)
	if s.tot: return t + "\nDurchsuchen"
	if not karte.zielen and not (k.aktiv and s.feindlich and k.am_zug == karte.strippe):
		return t if k.aktiv or s.feindlich or s.angst or s.id in ["drohne", "krabbe"] else t + "\nReden"
	if s.daten.get("kind", false): return t + "\nNein. Nicht auf ein Kind."
	var g := k.warum_nicht(s)
	t += "\n%d / %d Leben\n" % [s.hp, s.hp_max]
	if k.wurf != "": return t + ("%s werfen · %d AP" % [Daten.GEGENSTAENDE[k.wurf].n, Waffen.wurf_ap()] if k.wurf_reicht(s.zelle) else "Zu weit weg zum Werfen")
	if g == "": t += "%d %% Treffer · %d AP" % [k.chance(karte.strippe, s), k.angriff_ap()]
	elif not k.aktiv and not g.begins_with("Keine Mun"): t += "Du gehst erst näher heran"
	else: t += g
	if not s.feindlich and not s.ist_begleiter:
		t += "\n" + ("Würde sich wehren" if karte.entschluss(s) else "Würde fliehen")
		var n := karte.helfer(s)
		if n > 0: t += "\n%d %s helfen" % [n, "würde" if n == 1 else "würden"]
	elif s.flieht: t += "\nFlieht"
	if s.rolle != "" and s.feindlich: t += "\n" + str(s.daten.u)
	for zo in s.zonen: if zo != "auge" or s.zonen.auge > 0: t += "\n" + {"arm": "Arm getroffen", "bein": "Lahm", "auge": "Geblendet", "schlauch": "Schlauch gekappt", "lampe": "Lampe zerschlagen", "flasche": "Flasche leck", "blut": "Blutet", "liegt": "Am Boden", "netz": "Im Netz", "entw": "Ohne Waffe", "fest": "Steht fest", "spalt": "Rüstung −%d" % int(s.zonen.get("spalt", 0))}.get(zo, zo)
	if g == "" and Waffen.fam() == "klinge" and k.art != "hacken" and k.von_hinten(karte.strippe, s) > 1.0: t += "\nVon hinten: doppelter Schaden"
	if g == "" and k.art != "hacken" and k.im_rauch(karte.strippe.zelle, s.zelle) and Daten.GEGENSTAENDE[Spiel.waffe].f == "schiessen": t += "\nRauch −38 %"
	if s.feindlich and karte.wert(s.zelle) == 2: t += "\nSteht im Wasser"
	var wi := k.windwert(karte.strippe.zelle, s.zelle) if k.aktiv else 0
	if g == "" and k.art != "hacken" and Daten.GEGENSTAENDE[Spiel.waffe].f == "schiessen":
		if wi != 0: t += "\nWind %+d %%" % wi
		if k.deckung(karte.strippe.zelle, s.zelle): t += "\nDeckung −18 %"
	return t

## Schilder sitzen auf der Oberkante dessen, was man sieht, und weichen einander aus
func _male_namen() -> void:
	if not is_instance_valid(karte): return
	karte.pruefe_schwebt(); var tr := karte.get_viewport().get_canvas_transform(); var k := karte.kampf; _belegt.clear()
	if k.aktiv:
		for f in karte.figuren:
			if f.tot or f.angst or not f.visible or f.verborgen or not (f.feindlich or f == karte.strippe or f.ist_begleiter): continue
			if f.feindlich and not Rect2(Vector2.ZERO, size).grow_side(SIDE_BOTTOM, -150).has_point(tr * (f.position + Vector2(0, -40))): _rand(tr * f.position, f); continue
			var p := tr * f.scheitel(); var c := Stil.WASSER if not f.feindlich else (Stil.SENF if f.flieht else Stil.KORALLE)
			_namen.draw_rect(Rect2(p - Vector2(33, 9), Vector2(66, 9)), Color(Stil.TINTE, .9)); _namen.draw_rect(Rect2(p - Vector2(31, 7), Vector2(62.0 * clampf(float(f.hp) / f.hp_max, 0, 1), 5)), c)
			if f.flieht: _schildchen(p - Vector2(0, 16), "flieht", Stil.SENF, 17)
		if k.kann_ablegen() or (karte.schwebt is String and karte.schwebt == "exit"): _schildchen(tr * karte.dinge.exit.oben(), "Mit dem Boot fliehen", Stil.WASSER)
	else:
		for m: String in karte.dinge:
			var g: Ding = karte.dinge[m]; var an: bool = karte.schwebt is String and karte.schwebt == m
			var leer: bool = g.kiste and Spiel.kisten.get(karte.ort + "/" + m, false)
			var nah: bool = g.kiste and not leer and Karte.abstand(g.kern, karte.strippe.zelle) < 6
			if not (an or nah or karte.zeige_alles) or karte.zielen or g.verborgen: continue
			_schildchen(tr * g.oben(), karte.ding_name(m), Stil.GRAU if leer else (Stil.SENF if g.kiste else Stil.WASSER), 22 if an else 20, _schloss(m) if not leer else "")
		for f in karte.funde:
			if not f.verborgen and (karte.zeige_alles or Karte._gleich(karte.schwebt, f)): _schildchen(tr * (f.position + Vector2(0, -34)), f.anzeigename(), Stil.SENF if Ausbau.TOVE.has(f.ding) else Stil.WASSER, 18)
			elif Ausbau.stufe("visier") > 0 and not f.verborgen and not karte.zielen: _schildchen(tr * (f.position + Vector2(0, -34)), "·", Stil.WASSER, 14)
		for f in karte.figuren:
			if f == karte.strippe or not f.visible or f.verborgen or (karte.schwebt is Figur and f == karte.schwebt): continue
			if f.tot:
				if not f.beute.is_empty() and (karte.zeige_alles or Karte.abstand(f.zelle, karte.strippe.zelle) < 6): _schildchen(tr * f.scheitel(), "%s durchsuchen" % f.anzeigename(), Stil.SENF)
			elif karte.zeige_alles: _schildchen(tr * f.scheitel(), f.anzeigename(), Stil.KORALLE if f.feindlich else (Stil.SENF if f.daten.has("fass") else Stil.SALZ))
		if karte.schwebt is int and not karte.zielen and not haupt.offen():
			var m: Dictionary = karte.moebel.d[karte.schwebt]; var voll := Beute.behaelter(m) and karte.moebel.erreichbar(m)
			if voll: # was nur zum Ansehen ist, bekommt kein Schild
				var w := Beute.besitzer(karte, m.zelle, m.haus, m.art) if not Beute.leer(karte, m) else null; var s := Beute.schloss(karte, m)
				_schildchen(tr * karte.moebel.oben(m), Blick.moebelname(karte, m), Stil.GRAU if Beute.leer(karte, m) else (Stil.ROT.lightened(.15) if w else Stil.SENF), 22, ("Schloss %d" % s if s > maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) else "") + ("  gehört %s" % w.anzeigename() if w else ""))
		if Spiel.schleicht: _schildchen(tr * karte.strippe.scheitel(), Beute.risikotext(karte), Stil.WASSER if Beute.risiko(karte) < 15 else (Stil.SENF if Beute.risiko(karte) < 50 else Stil.ROT.lightened(.2)), 18)
	if karte.zielen and not haupt.offen():
		var p := _namen.get_local_mouse_position(); var c := Stil.KORALLE
		_namen.draw_arc(p, 19, 0, TAU, 40, c, 2.2, true)
		for i in 4: var v := Vector2.from_angle(i * PI / 2); _namen.draw_line(p + v * 13, p + v * 27, c, 2.2, true)

## Wer mitkaempft, aber gerade nicht im Bild ist, bekommt einen Pfeil am Rand
func _rand(p: Vector2, f: Figur) -> void:
	var r := Rect2(Vector2(70, 60), size - Vector2(140, 290)); var m := r.get_center(); var v := p - m
	var t := minf(r.size.x / 2 / maxf(1, absf(v.x)), r.size.y / 2 / maxf(1, absf(v.y))); var q := m + v * minf(1, t); var e := v.normalized(); var s := e.orthogonal(); var c := Stil.SENF if f.flieht else Stil.KORALLE
	_namen.draw_colored_polygon(PackedVector2Array([q + e * 26, q + s * 13, q - s * 13]), c)
	_schildchen(q + Vector2(0, 58), "%s · %d Felder" % [f.anzeigename(), int(Karte.abstand(f.zelle, karte.strippe.zelle))], c, 18)

func _schloss(m: String) -> String:
	var d: Dictionary = Daten.KISTEN.get(karte.ort + "/" + m, {})
	if not d.has("schloss"): return ""
	return "" if maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) >= Spiel.schloss(int(d.schloss)) else "Schloss %d" % Spiel.schloss(int(d.schloss))

func _schildchen(p: Vector2, t: String, c: Color, gr := 20, zusatz := "") -> void:
	var b := Stil.eng_fett.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr).x; var b2 := Stil.eng.get_string_size(zusatz, HORIZONTAL_ALIGNMENT_LEFT, -1, gr - 2).x + 10 if zusatz != "" else 0.0
	var q := Rect2((p - Vector2((b + b2) / 2 + 9, gr + 14)).round(), Vector2(b + b2 + 18, gr + 8))
	if not Rect2(Vector2.ZERO, size).grow(30).intersects(q): return
	q.position = q.position.clamp(Vector2(6, 6), size - q.size - Vector2(6, 6))
	for i in 6:
		var stoss := false
		for r in _belegt:
			if r.intersects(q): q.position.y = r.position.y - q.size.y - 3; stoss = true
		if not stoss: break
	_belegt.append(q)
	_namen.draw_style_box(Stil.kasten(Color(Stil.TINTE, .9), 4), q); _namen.draw_rect(Rect2(q.position + Vector2(0, q.size.y - 2), Vector2(q.size.x - 7, 2)), Color(c, .8))
	var x := q.position + Vector2(9, gr + 1); _namen.draw_string(Stil.eng_fett, x, t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, c)
	if zusatz != "": _namen.draw_string(Stil.eng, x + Vector2(b + 10, 0), zusatz, HORIZONTAL_ALIGNMENT_LEFT, -1, gr - 2, Stil.KORALLE.lightened(.2))

func _male_pegel(c: Control) -> void:
	# Lebenspunkte als Akkuzelle aus Segmenten
	var mx := Spiel.max_hp(); var q := clampf(float(Spiel.hp) / mx, 0, 1); var fa := Stil.WASSER if q > .3 else Stil.KORALLE
	c.draw_rect(Rect2(20, 2, 20, 6), Color(Stil.SALZ, .8)); c.draw_rect(Rect2(4, 9, 52, 104), Color(Stil.SALZ, .8), false, 2)
	for i in 10:
		var an := q * 10 > i; c.draw_rect(Rect2(9, 101 - i * 9.8, 42, 7), Color(fa, minf(1, q * 10 - i) * .9 + .1) if an else Color(1, 1, 1, .06))
	c.draw_string(Stil.eng_fett, Vector2(70, 42), str(Spiel.hp), HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Stil.SALZ if q > .3 else Stil.KORALLE)
	c.draw_string(Stil.eng, Vector2(71, 64), "von %d Leben" % mx, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stil.GRAU)
	c.draw_string(Stil.eng, Vector2(71, 86), "Überladen" if Tracht.ueberladen() else "Schutz %d" % Spiel.schutz(), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stil.KORALLE if Tracht.ueberladen() else Stil.GRAU)
	c.draw_string(Stil.eng_fett, Vector2(71, 110), "%d Watt" % Spiel.geld, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Stil.SENF)
	for i in Spiel.wunden.size(): c.draw_circle(Vector2(152 - i * 15, 96), 5, Stil.KORALLE)

func _spruch(c: Control, t: String, f: Color) -> void:
	var b := Stil.fett.get_string_size(t, 0, -1, 24).x
	c.draw_style_box(Stil.kasten(Color(Stil.TINTE, .9)), Rect2(520 - b / 2 - 16, 2, b + 32, 40)); c.draw_string(Stil.fett, Vector2(520 - b / 2, 30), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, f)

func _male_ap(c: Control) -> void:
	if not karte.kampf.aktiv:
		if karte.zielen: _spruch(c, "Wen greifst du an?  Rechtsklick bricht ab.", Stil.KORALLE.lightened(.3))
		return
	karte.pruefe_schwebt(); var f := karte.kampf.am_zug
	if f == null: return
	if f != karte.strippe: _spruch(c, "%s %s" % [f.anzeigename(), "flieht" if f.flieht else "ist am Zug"], Stil.SALZ); return
	var n := Spiel.max_ap(); var x0 := 520 - (n * 34 + 96) / 2.0
	c.draw_style_box(Stil.kasten(Color(Stil.TINTE, .9)), Rect2(x0 - 16, 2, n * 34 + 96 + 32, 40))
	var kost := karte.kampf.reichweite.get(karte.zelle_bei(karte.get_global_mouse_position()), 0) as int
	if karte.schwebt is Figur and is_instance_valid(karte.schwebt) and (karte.schwebt.feindlich or karte.zielen) and not karte.schwebt.tot: kost = karte.kampf.angriff_ap()
	elif karte.zielen: kost = karte.kampf.angriff_ap()
	for i in n:
		var x := x0 + i * 34; var an := i < f.ap; var weg := an and i >= f.ap - kost
		var po := PackedVector2Array([Vector2(x + 8, 11), Vector2(x + 30, 11), Vector2(x + 22, 33), Vector2(x, 33)]); var fa := (Stil.KORALLE if weg else Stil.WASSER) if an else Color(Stil.EMAILLE_HELL, .9)
		c.draw_colored_polygon(po, fa)
	c.draw_string(Stil.eng_fett, Vector2(x0 + n * 34 + 12, 32), "%d / %d AP" % [f.ap, n], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Stil.SALZ)

func _male_wind(c: Control) -> void:
	var m := Vector2(90, 62); var k := karte.kampf
	c.draw_circle(m, 54, Stil.TINTE); c.draw_arc(m, 54, 0, TAU, 48, Stil.SALZ, 2, true)
	for i in 8: c.draw_line(m + Vector2.from_angle(i * PI / 4) * 46, m + Vector2.from_angle(i * PI / 4) * 52, Color(Stil.SALZ, .7), 2)
	var v := Vector2.from_angle(k.wind_r * PI / 4 + sin(Time.get_ticks_msec() * .003) * .05); var q := v.orthogonal()
	if k.wind_s > 0:
		var fa: Color = [Stil.GRAU, Stil.WASSER, Stil.SENF, Stil.KORALLE][k.wind_s]
		c.draw_colored_polygon(PackedVector2Array([m + v * 42, m + v * 8 + q * 13, m - v * 34 + q * 5, m - v * 34 - q * 5, m + v * 8 - q * 13]), fa)
	else: c.draw_circle(m, 8, Stil.GRAU)
	var t: String = ["Windstill", "Brise", "Wind", "Sturm"][k.wind_s] + ("" if k.wind_s == 0 else " nach " + Kampf.WIND[k.wind_r]); var b := Stil.eng.get_string_size(t, 0, -1, 20).x
	c.draw_string(Stil.eng, Vector2(90 - b / 2, 137), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Stil.SALZ)
