class_name Inventar extends HBoxContainer
## Anziehen und bewaffnen: links die Tasche, in der Mitte die Figur mit ihren Plaetzen, rechts Werte und das gewaehlte Ding.
const FILTER := {"alles": ["Alles", []], "waffen": ["Waffen", ["waffe", "wurf", "munition"]], "kleidung": ["Kleidung", ["ruestung"]], "heilung": ["Heilung", ["heilung"]], "rest": ["Sonstiges", ["implantat", "material", "quest", "kram", "tove"]]}
static var _filter := "alles"
var t: Tasche
var wahl := ""
var _links := VBoxContainer.new()
var _gitter: GridContainer
var _reiter := HBoxContainer.new()
var _last := Control.new()
var _figur: Strippenblick
var _plaetze := {}      # "kopf", "hand1", "guertel0" ... -> Platz
var _rechts := VBoxContainer.new()
var _werte := Control.new()
var _ding := VBoxContainer.new()

## Ein Feld fuer genau eine Sache
class Platz extends Button:
	var inv: Inventar
	var ort := ""
	var leer := ""
	var ding := ""
	var _b: TextureRect
	static func neu(i: Inventar, o: String, l: String, gr: Vector2) -> Platz:
		var p := Platz.new(); p.inv = i; p.ort = o; p.leer = l; p.custom_minimum_size = gr; p.focus_mode = FOCUS_NONE
		for s in ["normal", "hover", "pressed", "disabled", "focus"]: p.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		p._b = Stil.bild("", 10); p._b.set_anchors_and_offsets_preset(PRESET_FULL_RECT); p._b.offset_left = 6; p._b.offset_right = -6; p._b.offset_top = 5; p._b.offset_bottom = -20; p.add_child(p._b)
		p.pressed.connect(func(): Ton.fx("klick", -10); i.waehle(p.ding)); p.mouse_entered.connect(p.queue_redraw); p.mouse_exited.connect(p.queue_redraw); return p
	func setze(d: String) -> void:
		ding = d; _b.texture = load(Daten.icon(d)) if d != "" and d != "faust" else null; tooltip_text = Daten.GEGENSTAENDE[d].n if d != "" else leer; queue_redraw()
	func _draw() -> void:
		var passt := false; var z: Variant = get_viewport().gui_get_drag_data() if get_viewport().gui_is_dragging() else null
		if z is Dictionary and z.has("ding"): passt = inv.passt(z.ding, ort)
		var g := Color(Stil.EMAILLE_HELL, .92 if ding != "" else .55)
		if is_hovered(): g = g.lightened(.08)
		if passt: g = Stil.WASSER.darkened(.62)
		draw_style_box(Stil.kasten(g, 6), Rect2(Vector2.ZERO, size))
		if ding != "" and ding == inv.wahl or passt: draw_polyline(PackedVector2Array([Vector2(1, 1), Vector2(size.x - 11, 1), Vector2(size.x - 1, 11), Vector2(size.x - 1, size.y - 1), Vector2(11, size.y - 1), Vector2(1, size.y - 11), Vector2(1, 1)]), Stil.WASSER, 2, true)
		if ding == "" or ding == "faust":
			if ort == "hand1" and ding == "faust": draw_set_transform(Vector2(size.x / 2 - 20, 14), 0, Vector2(1.6, 1.6)); Aktionsknopf.zeichne(self, "normal", Stil.GRAU); draw_set_transform(Vector2.ZERO)
		var u := leer
		if ding != "" and ort.begins_with("guertel"): u = "%d dabei" % int(Spiel.inv.get(ding, 0))
		draw_string(Stil.eng, Vector2(0, size.y - 6), u, HORIZONTAL_ALIGNMENT_CENTER, size.x, 16, Color(Stil.SALZ if ding != "" else Stil.GRAU, .85))
	func _get_drag_data(_p: Vector2) -> Variant: return inv.ziehe(self, ding, ort)
	func _can_drop_data(_p: Vector2, d: Variant) -> bool: return d is Dictionary and d.has("ding") and inv.passt(d.ding, ort)
	func _drop_data(_p: Vector2, d: Variant) -> void: inv.lege(d.ding, ort)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and ding != "" and (e.button_index == MOUSE_BUTTON_RIGHT or e.double_click): inv.nimm_ab(ort); accept_event()
	func _notification(w: int) -> void:
		if w == NOTIFICATION_DRAG_BEGIN or w == NOTIFICATION_DRAG_END: queue_redraw()

## Ein Ding in der Tasche
class Stueck extends Button:
	var inv: Inventar
	var ding := ""
	func _get_drag_data(_p: Vector2) -> Variant: return inv.ziehe(self, ding, "")
	func _can_drop_data(_p: Vector2, d: Variant) -> bool: return d is Dictionary and d.get("von", "") != ""
	func _drop_data(_p: Vector2, d: Variant) -> void: inv.nimm_ab(d.von)
	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_RIGHT or e.double_click): inv.benutze(ding); accept_event()

static func neu(f: Tasche) -> Inventar:
	var i := Inventar.new(); i.t = f; i.wahl = f._wahl; i._baue(); return i

func _baue() -> void:
	add_theme_constant_override("separation", 22)
	# Tasche
	_links.custom_minimum_size = Vector2(486, 0); _links.add_theme_constant_override("separation", 9); add_child(_links); _reiter.add_theme_constant_override("separation", 5); _links.add_child(_reiter)
	var ro := t.rolle(Vector2(486, 584)); _links.add_child(ro.get_parent()); _gitter = GridContainer.new(); _gitter.columns = 5; _gitter.add_theme_constant_override("h_separation", 7); _gitter.add_theme_constant_override("v_separation", 7); ro.add_child(_gitter)
	(ro.get_parent() as Control).set_drag_forwarding(Callable(), func(_p, d): return d is Dictionary and d.get("von", "") != "", func(_p, d): nimm_ab(d.von))
	_last.custom_minimum_size = Vector2(486, 44); _last.draw.connect(_male_last); _links.add_child(_last)
	# Figur
	var m := VBoxContainer.new(); m.add_theme_constant_override("separation", 10); add_child(m)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); m.add_child(h)
	h.add_child(_spalte(["kopf", "gesicht", "koerper"]))
	var rahmen := Panel.new(); rahmen.custom_minimum_size = Vector2(330, 516); rahmen.clip_contents = true; rahmen.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.TINTE, .9), 8)); h.add_child(rahmen)
	var hg := TextureRect.new(); hg.texture = load("res://strippe3d/hinten.png"); hg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; hg.modulate = Color(.55, .60, .68); hg.mouse_filter = MOUSE_FILTER_IGNORE; hg.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 3); rahmen.add_child(hg)
	_figur = Strippenblick.new(); _figur.m.waffe = Strippe3D.WAFFEN.get(int(Daten.GEGENSTAENDE[Spiel.waffe].spr), "haken"); _figur.m.ding = Spiel.waffe; _figur.m.trage(Spiel.tracht); _figur.m.zeige(Spiel.aussehen, Spiel.talente); _figur.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 3); rahmen.add_child(_figur)
	_figur.set_drag_forwarding(Callable(), func(_p, d): return d is Dictionary and d.has("ding") and Daten.GEGENSTAENDE[d.ding].art in ["ruestung", "waffe", "heilung", "wurf"], func(_p, d): if d.get("von", "") == "": benutze(d.ding, false))
	var hin := Stil.text("Ziehen dreht, Mausrad zoomt", 16, Color(Stil.SALZ, .5)); hin.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE); hin.offset_top = -24; hin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hin.mouse_filter = MOUSE_FILTER_IGNORE; rahmen.add_child(hin)
	h.add_child(_spalte(["arme", "beine", "ruecken"]))
	var u := HBoxContainer.new(); u.add_theme_constant_override("separation", 8); m.add_child(u)
	for p in [["hand1", "In der Hand", 122], ["hand2", "Zweite Waffe", 122], ["guertel0", "Gürtel  5", 88], ["guertel1", "Gürtel  6", 88], ["guertel2", "Gürtel  7", 88]]: _platz(u, p[0], p[1], Vector2(p[2], 104))
	# Werte und Ding
	_rechts.custom_minimum_size = Vector2(410, 0); _rechts.add_theme_constant_override("separation", 12); add_child(_rechts)
	_werte.custom_minimum_size = Vector2(410, 212); _werte.draw.connect(_male_werte); _rechts.add_child(_werte)
	_ding.add_theme_constant_override("separation", 7); var rd := t.rolle(Vector2(410, 440)); _rechts.add_child(rd.get_parent()); _ding.size_flags_horizontal = SIZE_EXPAND_FILL; rd.add_child(_ding); frisch()

func _spalte(l: Array) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); v.alignment = BoxContainer.ALIGNMENT_CENTER
	for p: String in l: _platz(v, p, Tracht.PLAETZE[p], Vector2(104, 122))
	return v
func _platz(n: Node, o: String, l: String, gr: Vector2) -> void: var p := Platz.neu(self, o, l, gr); n.add_child(p); _plaetze[o] = p

var _warte := not Pakete.kleider_da()
func _process(_dt: float) -> void:
	if _warte and Pakete.kleider_da(): _warte = false; _figur.m.zeige(_figur.m.aus, Spiel.talente)

# --- Zeigen ---------------------------------------------------------------------------------
func waehle(d: String) -> void: wahl = d; t._wahl = d; frisch()

func frisch() -> void:
	if wahl != "" and not Spiel.inv.has(wahl): wahl = ""
	Fenster.leere(_reiter)
	for k: String in FILTER:
		var b := Stil.knopf(FILTER[k][0], func(): _filter = k; frisch(), 19)
		if k == _filter: for s in ["normal", "hover"]: b.add_theme_stylebox_override(s, Stil.kasten(Stil.WASSER.darkened(.6)))
		_reiter.add_child(b)
	Fenster.leere(_gitter)
	var liste: Array = Spiel.inv.keys().filter(func(d): return _filter == "alles" or Daten.GEGENSTAENDE[d].art in FILTER[_filter][1]); liste.sort_custom(func(a, b): return Tasche._rang(a) < Tasche._rang(b))
	for d: String in liste:
		var s := Stueck.new(); s.inv = self; s.ding = d; s.focus_mode = FOCUS_NONE; s.custom_minimum_size = Vector2(88, 88); s.tooltip_text = Daten.GEGENSTAENDE[d].n; s.pressed.connect(func(): Ton.fx("klick", -10); waehle(d))
		if d == wahl: for x in ["normal", "hover"]: s.add_theme_stylebox_override(x, Stil.kasten(Stil.WASSER.darkened(.6)))
		var b := Stil.bild(Daten.icon(d), 60); b.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 7); s.add_child(b)
		if int(Spiel.inv[d]) > 1: var n := Stil.text(str(int(Spiel.inv[d])), 19, Stil.SALZ, Stil.eng_fett); n.position = Vector2(7, 62); n.mouse_filter = MOUSE_FILTER_IGNORE; s.add_child(n)
		if traegt(d): var p := ColorRect.new(); p.color = Stil.WASSER; p.size = Vector2(11, 11); p.position = Vector2(71, 7); p.mouse_filter = MOUSE_FILTER_IGNORE; s.add_child(p)
		_gitter.add_child(s)
	if liste.is_empty(): _gitter.add_child(Stil.text("Nichts davon dabei.", 21, Stil.GRAU))
	for p: String in Tracht.PLAETZE: _plaetze[p].setze(Spiel.tracht.get(p, ""))
	_plaetze.hand1.setze(Spiel.waffe); _plaetze.hand2.setze(Spiel.waffe2)
	for i in 3: _plaetze["guertel%d" % i].setze(Spiel.guertel[i])
	_werte.queue_redraw(); _last.queue_redraw(); _zeige_ding()

func traegt(d: String) -> bool: return d in [Spiel.waffe, Spiel.waffe2] or Tracht.an(d) or d in Spiel.guertel

func _male_last() -> void:
	var l := Tracht.last(); var m := Tracht.traglast(); var zu := l > m + .05; var c := Stil.KORALLE if zu else (Stil.SENF if l > m * .85 else Stil.WASSER)
	_last.draw_string(Stil.eng, Vector2(0, 17), "Du trägst %.1f von %d kg%s" % [l, int(m), ".  Überladen: −2 AP, langsam" if zu else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, c if zu else Stil.SALZ)
	_last.draw_string(Stil.eng_fett, Vector2(0, 17), "%d Watt" % Spiel.geld, HORIZONTAL_ALIGNMENT_RIGHT, 486, 20, Stil.SENF)
	_last.draw_rect(Rect2(0, 27, 486, 9), Color(Stil.TINTE, .9)); _last.draw_rect(Rect2(0, 27, 486 * clampf(l / m, 0, 1), 9), c)

func _male_werte() -> void:
	var s := Tracht.schutz(); var x := 0.0; _werte.draw_string(Stil.fett, Vector2(0, 22), "Schutz", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Stil.SALZ)
	for a: String in Tracht.ARTEN:
		_werte.draw_style_box(Stil.kasten(Color(Stil.EMAILLE_HELL, .55), 6), Rect2(x, 34, 97, 84)); _werte.draw_rect(Rect2(x, 115, 89, 3), Tracht.ARTFARBE[a])
		_werte.draw_string(Stil.eng_fett, Vector2(x, 80), str(s[a]), HORIZONTAL_ALIGNMENT_CENTER, 97, 42, Tracht.ARTFARBE[a]); _werte.draw_string(Stil.eng, Vector2(x, 105), Tracht.ARTNAME[a], HORIZONTAL_ALIGNMENT_CENTER, 97, 18, Stil.SALZ); x += 104
	x = 0
	for z in [["Aktionspunkte", Spiel.max_ap()], ["Ausweichen", Spiel.ausweichen()], ["Schleichen", Spiel.fert("schleichen")]]:
		_werte.draw_string(Stil.eng, Vector2(x, 146), z[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Stil.GRAU); _werte.draw_string(Stil.eng_fett, Vector2(x, 170), str(z[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Stil.SENF); x += 138
	var sz := ""; var bz := 0
	for b: String in Tracht.BAU: if Tracht.zahl(b) > bz: bz = Tracht.zahl(b); sz = b
	_werte.draw_string(Stil.eng, Vector2(0, 200), "Drei Teile einer Bauart geben einen Vorteil dazu." if bz == 0 else "%s, %d von 3 Teilen: %s" % [Tracht.BAU[sz], mini(bz, 3), Tracht.SATZ[sz]], HORIZONTAL_ALIGNMENT_LEFT, 410, 18, Stil.WASSER if bz >= 3 else Stil.GRAU)

func _zeige_ding() -> void:
	Fenster.leere(_ding); var k: Kampf = t.haupt.karte.kampf
	if wahl == "": _ding.add_child(Stil.text("Wähle etwas aus oder zieh es auf die Figur. Rechtsklick legt es sofort an oder ab.", 21, Stil.GRAU, null, true)); return
	var d: Dictionary = Daten.GEGENSTAENDE[wahl]; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); _ding.add_child(h); h.add_child(Stil.bild(Daten.icon(wahl), 92))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(Stil.text(d.n, 27, Stil.SALZ, Stil.fett, true))
	var kg := Tracht.gewicht(wahl); var u: String = {"waffe": "Waffe", "wurf": "Zum Werfen", "munition": "Munition", "heilung": "Heilmittel", "material": "Material", "quest": "Für einen Auftrag", "implantat": "Implantat", "tove": "Für Tove"}.get(d.art, "Allerlei")
	if d.art == "ruestung": u = "%s, %s" % [Tracht.PLAETZE[d.platz], Tracht.BAU[d.bau].to_lower()]
	v.add_child(Stil.text(u + ("" if kg <= 0 else "  ·  %s kg" % (("%.2f" if kg < .1 else "%.1f") % kg).replace(".", ",")), 19, Stil.GRAU))
	match d.art:
		"waffe":
			var s := Ausbau.stufe("w_" + wahl); d = Waffen.akt(wahl); var sch := Waffen.schaden(wahl); var ar: String = d.typ if Waffen.umbau("b", wahl) and d.has("typ") else Tracht.art_von(d.ton, d.f == "schiessen", wahl); var fa: Dictionary = Waffen.ART[Waffen.fam(wahl)]
			_ding.add_child(Stil.text("Schaden %d bis %d (%s)" % [sch[0], sch[1], Tracht.ARTNAME[ar]], 21, Tracht.ARTFARBE[ar])); _ding.add_child(Stil.text("%d Aktionspunkte  ·  Reichweite %d%s" % [d.ap, d.rw, "  ·  Ausbau %d" % s if s > 0 else ""], 20, Stil.SALZ))
			_ding.add_child(Stil.text(fa.immer + ".", 19, Stil.WASSER, null, true)); _ding.add_child(Stil.text("%s (Taste 3, +%d AP): %s." % [fa.zug[0], fa.zug[1], fa.zug[3]], 19, Stil.SENF, null, true))
			for ub in ["a", "b"]: if Waffen.umbau(ub, wahl): _ding.add_child(Stil.text("Umbau %s: %s." % Waffen.UMBAU[Waffen.fam(wahl)][ub], 19, Stil.SALZ, null, true))
			if d.has("mun"): _ding.add_child(Stil.text("%s: %d dabei" % [Daten.GEGENSTAENDE[d.mun].n, int(Spiel.inv.get(d.mun, 0))], 20, Stil.SENF))
		"ruestung":
			for w in Tracht.wirkung(wahl): _ding.add_child(Stil.text(w, 20, Stil.KORALLE.lightened(.25) if (w as String).begins_with("-") or (w as String).begins_with("Braucht") else Stil.WASSER, null, true))
			var ver := Tracht.vergleich(wahl)
			if not ver.is_empty():
				_ding.add_child(Stil.text("Beim Ablegen" if Tracht.an(wahl) else ("Statt %s" % Daten.GEGENSTAENDE[Spiel.tracht[d.platz]].n if Spiel.tracht.get(d.platz, "") != "" else "Beim Anlegen"), 18, Stil.GRAU)); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 26); g.add_theme_constant_override("v_separation", 0); _ding.add_child(g)
				for x in ver: var l := Stil.text("%s  %d → %d" % x, 20, Color("6fe08a") if x[2] > x[1] else Stil.KORALLE.lightened(.2), Stil.eng_fett); l.custom_minimum_size.x = 180; g.add_child(l)
		"wurf":
			if d.has("s"): _ding.add_child(Stil.text("Schaden %d bis %d (%s)" % [d.s[0], d.s[1], Tracht.ARTNAME[d.typ]], 21, Tracht.ARTFARBE[d.typ]))
			_ding.add_child(Stil.text(Waffen.WURFTEXT[wahl] + ".", 20, Stil.WASSER, null, true)); _ding.add_child(Stil.text("%d Aktionspunkte  ·  %d Felder weit" % [Waffen.wurf_ap(), Waffen.reich()], 20, Stil.SALZ))
		"heilung": _ding.add_child(Stil.text("Heilt %d Lebenspunkte" % int(d.heil), 21, Stil.WASSER))
	_ding.add_child(Stil.text(d.get("txt", ""), 20, Color("c9d5df"), Stil.schrift, true))
	var kr := HFlowContainer.new(); kr.add_theme_constant_override("h_separation", 8); kr.add_theme_constant_override("v_separation", 8); _ding.add_child(kr); var dran: bool = not k.aktiv or k.am_zug == t.haupt.karte.strippe
	match d.art:
		"waffe":
			_knopf(kr, "Weglegen" if wahl == Spiel.waffe else "In die Hand", dran, func(): lege(wahl, "hand1") if wahl != Spiel.waffe else nimm_ab("hand1"))
			if wahl != Spiel.waffe: _knopf(kr, "Zweite Waffe" if wahl != Spiel.waffe2 else "Nicht mehr zweite", dran, func(): lege(wahl, "hand2") if wahl != Spiel.waffe2 else nimm_ab("hand2"))
			if k.aktiv: _ding.add_child(Stil.text("Im Kampf kostet das 1 AP.", 18, Stil.GRAU))
		"ruestung":
			_knopf(kr, "Ablegen" if Tracht.an(wahl) else "Anlegen", not k.aktiv and (Tracht.an(wahl) or Tracht.kraft_da(wahl)), func(): benutze(wahl))
			if k.aktiv: _ding.add_child(Stil.text("Umziehen geht nur außerhalb des Kampfes.", 18, Stil.GRAU))
		"heilung":
			_knopf(kr, "Benutzen" + (" (2 AP)" if k.aktiv else ""), dran and (Spiel.hp < Spiel.max_hp() or not Spiel.wunden.is_empty()), func(): benutze(wahl))
			if wahl in Spiel.guertel: _knopf(kr, "Vom Gürtel nehmen", true, func(): nimm_ab("guertel%d" % Spiel.guertel.find(wahl)))
			else: _knopf(kr, "An den Gürtel", true, func(): lege(wahl, "guertel%d" % maxi(0, Spiel.guertel.find(""))))
		"wurf":
			_knopf(kr, "Werfen", dran, func(): benutze(wahl))
			if wahl in Spiel.guertel: _knopf(kr, "Vom Gürtel nehmen", true, func(): nimm_ab("guertel%d" % Spiel.guertel.find(wahl)))
			else: _knopf(kr, "An den Gürtel", true, func(): lege(wahl, "guertel%d" % maxi(0, Spiel.guertel.find(""))))
		"implantat":
			var im: String = wahl.substr(2); var drin: bool = im in Spiel.talente
			_ding.add_child(Stil.text("Schon eingebaut." if drin else ("Dein Körper verträgt nicht mehr als %d Implantate." % Implantate.platz() if Implantate.voll() else "Eine Ärztin setzt es für %d Watt ein. Selbst kostet es dich ein Drittel Leben%s." % [Implantate.KOSTEN, "" if Spiel.fert("heilen") >= 45 else ", und ohne Heilen 45 verletzt du dich"]), 19, Stil.SENF, null, true))
			_knopf(kr, "Selbst einsetzen", Implantate.geht(im) and not t.haupt.karte.kampf.aktiv, func(): Implantate.setze_ein(im); t.haupt.karte.strippe.kleide(); t._zeige())
		"material": _knopf(kr, "Zur Werkbank", true, func(): t._blatt = "werkbank"; t._zeige())
	if not Ausbau.zerlegt(wahl).is_empty() and not k.aktiv and not (traegt(wahl) and int(Spiel.inv[wahl]) < 2):
		var aus: Dictionary = Ausbau.zerlegt(wahl); var z := _knopf(kr, "Zerlegen", true, func(): Ausbau.zerlege(wahl); _angezogen()); z.tooltip_text = "Gibt " + ", ".join(aus.keys().map(func(m): return "%d %s" % [aus[m], Daten.GEGENSTAENDE[m].n]))

func _knopf(n: Node, s: String, an: bool, f: Callable) -> Button:
	var b := Stil.knopf(s, f, 22); b.disabled = not an; n.add_child(b); return b

# --- Tun ------------------------------------------------------------------------------------
func ziehe(von: Control, d: String, ort: String) -> Variant:
	if d == "" or d == "faust": return null
	var b := Stil.bild(Daten.icon(d), 84); b.modulate.a = .9; var c := Control.new(); c.add_child(b); b.position = Vector2(-42, -42); b.size = Vector2(84, 84); von.set_drag_preview(c); waehle.call_deferred(d); return {"ding": d, "von": ort}

func passt(d: String, ort: String) -> bool:
	var g: Dictionary = Daten.GEGENSTAENDE[d]; var k: Kampf = t.haupt.karte.kampf
	if ort.begins_with("hand"): return g.art == "waffe" and (not k.aktiv or k.am_zug == t.haupt.karte.strippe)
	if ort.begins_with("guertel"): return g.art in ["heilung", "wurf"]
	return g.art == "ruestung" and g.platz == ort and not k.aktiv

func lege(d: String, ort: String) -> void:
	if not passt(d, ort): return
	match ort:
		"hand1": if Spiel.waffe != d: Spiel.ausruesten(d); _gewechselt()
		"hand2":
			if Spiel.waffe == d: var a := Spiel.waffe2; Spiel.waffe2 = d; Spiel.waffe = a if a != "" else "faust"; _gewechselt()
			else: Spiel.waffe2 = d; Ton.fx("nehmen")
		_:
			if ort.begins_with("guertel"):
				for i in 3: if Spiel.guertel[i] == d: Spiel.guertel[i] = ""
				Spiel.guertel[int(ort.right(1))] = d; Ton.fx("nehmen")
			elif not Tracht.an(d): Spiel.ausruesten(d)
	_angezogen()

func nimm_ab(ort: String) -> void:
	var k: Kampf = t.haupt.karte.kampf
	match ort:
		"hand1": if Spiel.waffe != "faust" and passt(Spiel.waffe, ort): Spiel.waffe = "faust"; Ton.fx("nehmen"); _gewechselt()
		"hand2": Spiel.waffe2 = ""; Ton.fx("nehmen")
		_:
			if ort.begins_with("guertel"): Spiel.guertel[int(ort.right(1))] = ""; Ton.fx("nehmen")
			elif not k.aktiv and Spiel.tracht.get(ort, "") != "": Spiel.ausruesten(Spiel.tracht[ort])
	_angezogen()

## Rechtsklick oder Doppelklick: das Naheliegende tun. ab = darf auch ablegen
func benutze(d: String, ab := true) -> void:
	var k: Kampf = t.haupt.karte.kampf
	if k.aktiv and k.am_zug != t.haupt.karte.strippe: return
	match Daten.GEGENSTAENDE[d].art:
		"waffe": lege(d, "hand1") if d != Spiel.waffe else (nimm_ab("hand1") if ab else null)
		"ruestung":
			if k.aktiv: Spiel.meldung.emit("Umziehen geht nur außerhalb des Kampfes.", Stil.SALZ); return
			if ab or not Tracht.an(d): Spiel.ausruesten(d)
			_angezogen()
		"wurf": var h: Node = t.haupt; h.schliesse(); h.hud.nimm_wurf(d)
		"heilung":
			if Spiel.hp >= Spiel.max_hp() and Spiel.wunden.is_empty(): return
			if k.aktiv: k.heile_im_kampf(d)
			else: Spiel.heile(d)
			_angezogen()

func _gewechselt() -> void: t.haupt.karte.kampf.waffenwechsel()
func _angezogen() -> void:
	var w: String = Strippe3D.WAFFEN.get(int(Daten.GEGENSTAENDE[Spiel.waffe].spr), "haken")
	_figur.m.setze_waffe(w, Spiel.waffe); _figur.m.trage(Spiel.tracht); t.haupt.karte.kleide_an(); t.haupt.karte.strippe.kleide(); Spiel.geaendert.emit(); frisch()
