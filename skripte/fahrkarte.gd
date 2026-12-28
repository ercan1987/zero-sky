class_name Fahrkarte extends Control
## Reisekarte von Berlin. Das Boot faehrt dorthin, wo man hinklickt; unterwegs vergeht Zeit, der Dunst reisst auf, und es passiert etwas.
var haupt: Node
var nur_schauen := false
var zoom := 1.0
var mitte := Vector2.ZERO
var ziel := Vector2(-1, -1)
var ziel_id := ""
var tempo_echt := 1.0
var _wahl := ""
var _bild := TextureRect.new()
var _oben := Control.new()
var _maske: ImageTexture
var _mat := ShaderMaterial.new()
var _log := VBoxContainer.new()
var _uhr: Label
var _lage: Label
var _name: Label
var _text: Label
var _knopf: Button
var _halt: Button
var _land: Button
var _t := 0.0
var _rest := 0.0
var _seit := 0.0
var _wurf := 0.0
var _blick := Vector2.RIGHT
var _frei := true          # folgt die Ansicht dem Boot
var _spur: PackedVector2Array = []
var _zieh := false

## Wohin offene Auftraege fuehren
const KURS := [[["quest:kanal9:1"], "f_glocke"], [["quest:rauschen:1", "!linh_rs"], "alex"], [["quest:unterlicht:1"], "kuppel"], [["quest:meuterei:2"], "oberbaum"], [["quest:juno:1"], "oberbaum"], [["quest:dach:1", "!hat:folie:3"], "quadriga"], [["quest:kuppel:1"], "kuppel"], [["quest:erde:1"], "kuppel"], [["quest:zaehler:2"], "teufelsberg"], [["quest:warnung:1"], "alex"], [["quest:warnung:9", "quest:zaehler:3"], "teufelsberg"], [["quest:guertel:1", "!hat:spiegelkern:1"], "quadriga"], [["quest:guertel:1", "!hat:spiegelkern:1"], "f_funkturm"], [["quest:guertel:1", "!hat:spiegelkern:1"], "f_kranich"]]

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema; mouse_filter = MOUSE_FILTER_STOP; clip_contents = true
	Spree.vorbereiten(); mitte = boot()
	var im := Image.create_empty(Spree.NX * 3, Spree.NY * 3, false, Image.FORMAT_L8); _maske = ImageTexture.create_from_image(im); _male_maske()
	_bild.texture = load("res://karten/berlin_karte.webp"); _bild.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _bild.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_bild)
	_mat.shader = load("res://shader/reisekarte.gdshader"); _mat.set_shader_parameter("maske", _maske); _mat.set_shader_parameter("rauschen", Karte.rauschbild()); _mat.set_shader_parameter("guertel", Spree.LAGE.teufelsberg); _mat.set_shader_parameter("guertel_r", Spree.GUERTEL)
	_bild.material = _mat
	_oben.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _oben.mouse_filter = MOUSE_FILTER_IGNORE; _oben.draw.connect(_male); add_child(_oben)
	var a := Schild.neu(18); a.position = Vector2(22, 18); add_child(a); var av := VBoxContainer.new(); av.add_theme_constant_override("separation", 0); a.add_child(av)
	av.add_child(Stil.text("Berlin", 34, Stil.SALZ, Stil.schwer)); _uhr = Stil.text("", 26, Stil.KORALLE, Stil.eng_fett); av.add_child(_uhr); _lage = Stil.text("", 20, Stil.WASSER); _lage.custom_minimum_size.x = 260; av.add_child(_lage)
	_log.anchor_top = 1; _log.anchor_bottom = 1; _log.offset_left = 26; _log.offset_top = -52; _log.offset_bottom = -52; _log.grow_vertical = GROW_DIRECTION_BEGIN; _log.custom_minimum_size.x = 420; _log.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_log); Spiel.meldung.connect(melde)
	var s := Schild.neu(20); s.anchor_left = 1; s.anchor_right = 1; s.offset_left = -392; s.offset_right = -22; s.offset_top = 18; add_child(s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); v.custom_minimum_size.x = 330; s.add_child(v)
	_name = Stil.text("Wohin, %s?" % Spiel.rufname, 27, Stil.SALZ, Stil.schwer, true); v.add_child(_name); _text = Stil.text("", 21, Color("c9d5df"), Stil.schrift, true); v.add_child(_text)
	_knopf = Stil.knopf("Kurs setzen", _los, 25); v.add_child(_knopf)
	_halt = Stil.knopf("Anhalten", halt, 22); v.add_child(_halt)
	_land = Stil.knopf("Zurück an Land", func(): haupt.an_land(), 22); v.add_child(_land)
	var h := Stil.text("Klick: Kurs setzen     Rechtsklick: ansehen     Mausrad: Zoom     Ziehen: Karte verschieben", 19, Stil.GRAU); h.anchor_top = 1; h.anchor_bottom = 1; h.offset_left = 26; h.offset_top = -40; h.mouse_filter = MOUSE_FILTER_IGNORE; add_child(h)
	_waehle(""); _entdecke(false); Ton.musik("wildnis")

func boot() -> Vector2: return Vector2(Spiel.boot[0], Spiel.boot[1])
func _auf_schirm(p: Vector2) -> Vector2: return (p - mitte) * zoom + size / 2
func _auf_karte(q: Vector2) -> Vector2: return (q - size / 2) / zoom + mitte

func _male_maske() -> void:
	var b := Spiel.aufgedeckt.to_ascii_buffer()
	for i in b.size(): b[i] = 255 if b[i] == 49 else 0
	var im := Image.create_from_data(Spree.NX, Spree.NY, false, Image.FORMAT_L8, b)
	im.resize(Spree.NX / 2, Spree.NY / 2, Image.INTERPOLATE_BILINEAR); im.resize(Spree.NX * 3, Spree.NY * 3, Image.INTERPOLATE_CUBIC); _maske.update(im)

## Name, Untertitel und Lage von allem, was gerade auf der Karte steht
func orte() -> Dictionary:
	var r := {}
	for o: String in Spree.LAGE: if Spree.bekannt(o): r[o] = [Daten.ORTE[o].n, Daten.ORTE[o].u, Spree.LAGE[o]]
	for f: String in Spree.FUNDE: if Spree.zu_sehen(f): r[f] = Spree.FUNDE[f]
	return r

func _bei(q: Vector2) -> String:
	var l := orte(); var best := ""; var bd := 46.0
	for o in l:
		var d := _auf_schirm(l[o][2]).distance_to(q)
		if d < bd: bd = d; best = o
	return best

func hier() -> String:
	for o: String in Spree.LAGE: if Spree.LAGE[o].distance_to(boot()) < 6 and Spree.bekannt(o): return o
	return ""

func _waehle(o: String) -> void:
	_wahl = o; var l := orte(); var h := hier()
	_land.visible = haupt.karte != null and h == haupt.karte.ort; _halt.visible = ziel.x >= 0; _knopf.visible = not nur_schauen and o != ""
	if o == "":
		_name.text = "Wohin, %s?" % Spiel.rufname if not nur_schauen else "Reisekarte"
		_text.text = "Klick auf das Wasser, und dein Boot fährt los. Wo Dunst liegt, war noch niemand für dich." if not nur_schauen else "Zum Fahren musst du an dein Boot."
		return
	if not l.has(o): _waehle(""); return
	var e: Array = l[o]; _name.text = e[0]
	if o == h: _text.text = "%s\nDu bist hier." % e[1]; _knopf.text = "An Land gehen"; return
	var n := Spree.dauer(boot(), e[2]); var fund := o.begins_with("f_")
	_text.text = "%s\n%sFahrt: %d Stunden, Zähler danach %d" % [e[1], "Schon durchsucht.\n" if fund and Spree.erledigt(o) else "", n, maxi(0, Spiel.stunden - n)]
	if o == "teufelsberg" and not Spiel.guertel_frei() and Spiel.f("guertel_gesehen"): _text.text += "\nStörgürtel: %s, %s." % ["Kennung vorhanden" if Spiel.kennung() else "Kennung fehlt", "Anzug abgeschirmt" if Ausbau.stufe("schirm") > 0 else "Anzug nicht abgeschirmt (Tasche, Werkbank)"]
	_knopf.text = "Kurs setzen"

func _los() -> void:
	if nur_schauen or not orte().has(_wahl): return
	if _wahl == hier(): haupt.lande(_wahl); return
	fahre_nach(orte()[_wahl][2], _wahl)

func fahre_nach(p: Vector2, id := "") -> void:
	if nur_schauen: return
	ziel = p.clamp(Vector2(24, 24), Spree.MASSE - Vector2(24, 24)); ziel_id = id; _frei = true; Ton.fx("platsch", -12); _halt.visible = true; _land.visible = false

func halt() -> void:
	ziel = Vector2(-1, -1); ziel_id = ""; _waehle(_wahl)

func _gui_input(e: InputEvent) -> void:
	if haupt.offen(): return
	if e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_LEFT and _druck.distance_to(e.position) > 9: _zieh = true; _frei = false; mitte -= e.relative / zoom
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if _bei(e.position) != "" else CURSOR_ARROW
	elif e is InputEventMouseButton:
		if e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and e.pressed:
			var p := _auf_karte(e.position); zoom = clampf(zoom * (1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else .893), _kleinst(), 2.0); mitte += p - _auf_karte(e.position); _frei = _frei and ziel.x >= 0
		elif e.button_index == MOUSE_BUTTON_LEFT and e.pressed: _druck = e.position; _zieh = false
		elif e.button_index == MOUSE_BUTTON_LEFT and not _zieh:
			var o := _bei(e.position); Ton.fx("klick", -10); _waehle(o)
			if o == "" and not nur_schauen: fahre_nach(_auf_karte(e.position))
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed:
			var o := _bei(e.position)
			if o != "": _waehle(o)
			else: melde(_gelaende(_auf_karte(e.position)))
var _druck := Vector2.ZERO

func _gelaende(p: Vector2) -> String:
	if not Spree.sichtbar(p): return "Dunst. Wer wissen will, was darin liegt, muss hinfahren."
	if p.distance_to(Spree.LAGE.teufelsberg) < Spree.GUERTEL: return "Der Störgürtel. Die Luft über dem Wasser flimmert, und kein Vogel fliegt hindurch. Es gibt allerdings auch keine Vögel."
	return ["Offenes Wasser, tief genug für volle Fahrt.", "Dächer, Schornsteine, Balkone. Hier geht es nur langsam voran.", "Festes Land. Hier müsstest du das Boot ziehen."][Spree.gelaende(p)]

func _kleinst() -> float: return maxf(size.x / Spree.MASSE.x, size.y / Spree.MASSE.y)

func melde(t: String, c := Stil.SALZ) -> void:
	var l := Stil.text(t, 21, c, null, true); l.custom_minimum_size.x = 420; l.add_theme_stylebox_override("normal", Stil.kasten(Color(Stil.TINTE, .82), 5, 12, 4)); l.mouse_filter = MOUSE_FILTER_IGNORE; _log.add_child(l)
	while _log.get_child_count() > 6: var a := _log.get_child(0); _log.remove_child(a); a.queue_free()
	var tw := l.create_tween(); tw.tween_interval(8.0); tw.tween_property(l, "modulate:a", 0.0, 1.0); tw.tween_callback(l.queue_free)

func _process(dt: float) -> void:
	_t += dt; zoom = clampf(zoom, _kleinst(), 2.0)
	if ziel.x >= 0 and not haupt.offen(): _fahre(minf(dt, .05) * tempo_echt)
	if _frei: mitte = mitte.lerp(boot(), 1.0 - exp(-dt * 4))
	var hb := size / zoom / 2; mitte = Vector2(clampf(mitte.x, minf(hb.x, Spree.MASSE.x / 2), maxf(Spree.MASSE.x - hb.x, Spree.MASSE.x / 2)), clampf(mitte.y, minf(hb.y, Spree.MASSE.y / 2), maxf(Spree.MASSE.y - hb.y, Spree.MASSE.y / 2)))
	_bild.position = _auf_schirm(Vector2.ZERO); _bild.size = Spree.MASSE * zoom
	_mat.set_shader_parameter("guertel_an", 0.0 if Spiel.f("horcher_tot") else 1.0)
	_uhr.text = "Zähler  %03d h" % maxi(0, Spiel.stunden)
	_lage.text = ["Volle Fahrt", "Zwischen Ruinen, halbe Kraft", "Du ziehst das Boot über Land"][Spree.gelaende(boot())] if ziel.x >= 0 else ("Das Boot liegt still" if hier() == "" else "Vor Anker: " + str(Daten.ORTE[hier()].n))
	_oben.queue_redraw()

## Eine Strecke fahren: Zeit vergeht mit dem Weg, nicht mit der Uhr
func _fahre(dt: float) -> void:
	var p := boot(); var v := ziel - p; var g := Spree.gelaende(p); var schritt := minf(v.length(), dt * [230.0, 175.0, 115.0][g] * sqrt(Ausbau.boot("motor")))
	if v.length() > .5: _blick = _blick.slerp(v.normalized(), minf(1, dt * 6)) if _blick.dot(v.normalized()) > -.98 else v.normalized()
	var neu := p + v.normalized() * schritt if v.length() > .01 else ziel
	Spiel.boot = [neu.x, neu.y]
	if _spur.is_empty() or _spur[-1].distance_to(neu) > 10: _spur.append(neu); if _spur.size() > 60: _spur.remove_at(0)
	_rest += schritt / Spree.tempo(p)
	while _rest >= 1.0:
		_rest -= 1.0; Spiel.stunden -= 1; Spiel.hp = mini(Spiel.max_hp(), Spiel.hp + 1)
		for i in Spiel.team: Spiel.team_hp[i] = mini(Spiel.team_max(i), Spiel.team_leben(i) + 1)
		if Spiel.stunden <= 0: halt(); haupt.zu_spaet(); return
	_entdecke(true)
	if not Spiel.guertel_frei() and neu.distance_to(Spree.LAGE.teufelsberg) < Spree.GUERTEL:
		var z := (neu - Spree.LAGE.teufelsberg).normalized(); neu = Spree.LAGE.teufelsberg + z * (Spree.GUERTEL + 34); Spiel.boot = [neu.x, neu.y]; halt()
		if Spiel.quest("guertel") == 0: haupt.karten_ereignis("e_guertel")
		else: Spiel.wirke(["schaden:6"]); Ton.fx("blitz", -4); melde("Der Störgürtel wirft dich zurück. %s" % ("Dir fehlt die Kennung." if not Spiel.kennung() else "Dein Anzug ist nicht abgeschirmt."), Stil.KORALLE)
		return
	if neu.distance_to(ziel) < 1.5: _da(); return
	_seit += schritt; _wurf += schritt
	if _wurf > 70 and _seit > 430 and not haupt.ruhige_fluege:
		_wurf = 0.0
		if randf() < .085 * Ausbau.boot("rumpf") and orte().values().all(func(e): return e[2].distance_to(neu) > 120):
			var e := Spree.waehle()
			if e != "": _seit = 0.0; Spiel.flaggen["seen_" + e] = true; Ton.fx("quest", -6); haupt.karten_ereignis(e)

func _da() -> void:
	var o := ziel_id; halt()
	if Spree.LAGE.has(o): haupt.lande(o)
	elif Spree.FUNDE.has(o):
		if Spree.erledigt(o): melde("%s: Hier warst du schon gründlich." % Spree.FUNDE[o][0])
		else: haupt.karten_ereignis(o)

## Dunst aufreissen und melden, was darunter liegt
func _entdecke(laut: bool) -> void:
	var p := boot()
	if not Spree.decke_auf(p, 142.0 * Ausbau.boot("lampe")): return
	_male_maske(); _melde_neues(laut)

func _melde_neues(laut: bool) -> void:
	for f: String in Spree.FUNDE:
		if Spiel.f("sah_" + f) or not Spree.zu_sehen(f): continue
		Spiel.flaggen["sah_" + f] = true
		if laut: Ton.fx("quest", -8); melde("Entdeckt: %s. %s." % [Spree.FUNDE[f][0], Spree.FUNDE[f][1]], Stil.SENF); Spiel.gib_xp(15)
	for o: String in Spree.LAGE:
		if o != "alex" and not Spree.bekannt(o) and Spree.sichtbar(Spree.LAGE[o]): Spiel.flaggen["weiss_" + o] = true; melde("Entdeckt: %s. %s." % [Daten.ORTE[o].n, Daten.ORTE[o].u], Stil.SENF); Ton.fx("quest", -8); Spiel.gib_xp(25)

func frisch() -> void:
	_male_maske(); _melde_neues(true); _waehle("")

# --- Zeichnen -----------------------------------------------------------------------------
func _male() -> void:
	var c := _oben; var l := orte(); var auf := {}; var b := _auf_schirm(boot()); var maus := get_local_mouse_position()
	for k in KURS: if Spiel.pruefe(k[0]): auf[k[1]] = true
	for q in [["Mitte", 1700, 700], ["Kreuzberg", 2030, 1300], ["Charlottenburg", 640, 960], ["Grunewald", 330, 1420], ["Tiergarten", 1060, 800], ["Prenzlauer Berg", 2090, 470], ["Friedrichshain", 2450, 840], ["Neukölln", 2160, 1640], ["Wedding", 1350, 250], ["Treptow", 2820, 1330], ["Schöneberg", 1080, 1240], ["Spandau", 330, 520]]:
		var p := Vector2(q[1], q[2])
		if Spree.sichtbar(p): c.draw_string(Stil.kursiv, _auf_schirm(p), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(clampf(26 * zoom, 18, 34)), Color(Stil.SALZ, .26))
	for i in range(1, _spur.size()): c.draw_line(_auf_schirm(_spur[i - 1]), _auf_schirm(_spur[i]), Color(Stil.SALZ, .30 * i / _spur.size()), 2.0, true)
	if ziel.x >= 0:
		var z := _auf_schirm(ziel); c.draw_dashed_line(b, z, Stil.SENF, 3, 13); c.draw_arc(z, 12 + 3 * sin(_t * 4), 0, TAU, 28, Stil.SENF, 2.5, true)
	elif _wahl != "" and l.has(_wahl): c.draw_dashed_line(b, _auf_schirm(l[_wahl][2]), Color(Stil.SENF, .55), 2.5, 13)
	var rects: Array[Rect2] = []
	for o: String in l:
		var p := _auf_schirm(l[o][2]); var ort := Spree.LAGE.has(o); var leer: bool = not ort and Spree.erledigt(o)
		if not Rect2(Vector2.ZERO, size).grow(60).has_point(p): continue
		var f: Color = Stil.SENF if o == _wahl or auf.has(o) else (Stil.GRAU if leer else (Stil.SALZ if ort else Stil.WASSER)); var r := 27.0 if ort else 19.0
		if auf.has(o): c.draw_arc(p, r + 6 + 8 * fposmod(_t * .8, 1.0), 0, TAU, 36, Color(Stil.SENF, 1 - fposmod(_t * .8, 1.0)), 2.5, true)
		c.draw_circle(p, r + 2, Color(0, 0, 0, .5)); c.draw_circle(p, r, Color(Stil.EMAILLE, .95)); c.draw_arc(p, r, 0, TAU, 40, f, 3.0 if ort else 2.2, true); _zeichen(c, o, p, f)
		var n: String = l[o][0]; var gr := 24 if ort else 19; var br := Stil.fett.get_string_size(n, 0, -1, gr).x; var q := p + Vector2(-br / 2, r + gr)
		if not ort and zoom < .72 and maus.distance_to(p) > 40 and o != _wahl: continue
		for i in 4: # Schilder weichen einander aus
			var re := Rect2(q - Vector2(4, gr), Vector2(br + 8, gr + 6)); if rects.any(func(x): return x.intersects(re)): q.y += gr + 4
		rects.append(Rect2(q - Vector2(4, gr), Vector2(br + 8, gr + 6)))
		c.draw_string_outline(Stil.fett, q, n, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, 8, Color(Stil.TINTE, .95)); c.draw_string(Stil.fett, q, n, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, f)
	# Boot
	var s := 1.15; var v := _blick * s; var w := v.orthogonal(); b += Vector2(0, sin(_t * 2.1) * 1.4)
	if ziel.x >= 0: for i in 3: var k := fposmod(_t * 1.4 + i / 3.0, 1.0); c.draw_line(b - v * (14 + k * 26) + w * (4 + k * 12), b - v * (10 + k * 22), Color(1, 1, 1, .4 * (1 - k)), 2, true); c.draw_line(b - v * (14 + k * 26) - w * (4 + k * 12), b - v * (10 + k * 22), Color(1, 1, 1, .4 * (1 - k)), 2, true)
	c.draw_circle(b, 26, Color(Stil.KORALLE, .10 + .05 * sin(_t * 3))); c.draw_colored_polygon(PackedVector2Array([b + v * 21, b + v * 8 + w * 8.5, b - v * 15 + w * 7.5, b - v * 15 - w * 7.5, b + v * 8 - w * 8.5]), Stil.TINTE)
	c.draw_colored_polygon(PackedVector2Array([b + v * 17, b + v * 7 + w * 6, b - v * 12 + w * 5.2, b - v * 12 - w * 5.2, b + v * 7 - w * 6]), Stil.KORALLE); c.draw_circle(b - v * 3, 3.6, Stil.SALZ)

func _zeichen(s: Control, o: String, p: Vector2, c: Color) -> void:
	match o:
		"alex": s.draw_arc(p + Vector2(0, 3), 12, 0, TAU, 28, c, 2.6, true); s.draw_line(p + Vector2(-12, 3), p + Vector2(12, 3), c, 2); s.draw_line(p + Vector2(7, -7), p + Vector2(16, -17), c, 2.6)
		"quadriga":
			for i in 5: s.draw_line(p + Vector2(-13 + i * 6.5, -3), p + Vector2(-13 + i * 6.5, 13), c, 2.6)
			s.draw_rect(Rect2(p + Vector2(-16, -9), Vector2(32, 5)), c); s.draw_line(p + Vector2(0, -9), p + Vector2(0, -17), c, 2.6)
		"kuppel": s.draw_arc(p + Vector2(0, 7), 15, PI, TAU, 24, c, 2.6, true); s.draw_line(p + Vector2(-17, 7), p + Vector2(17, 7), c, 2.6); s.draw_arc(p + Vector2(0, 7), 7, PI, TAU, 16, c, 2, true)
		"oberbaum":
			for i in 2: s.draw_colored_polygon(PackedVector2Array([p + Vector2(-12 + i * 16, 12), p + Vector2(-12 + i * 16, -5), p + Vector2(-8 + i * 16, -17), p + Vector2(-4 + i * 16, -5), p + Vector2(-4 + i * 16, 12)]), c)
			s.draw_line(p + Vector2(-19, 4), p + Vector2(19, 4), c, 2.6)
		"teufelsberg": s.draw_circle(p + Vector2(0, -7), 7.5, c); s.draw_rect(Rect2(p + Vector2(-4, -1), Vector2(8, 14)), c); s.draw_circle(p + Vector2(-13, 6), 5, c); s.draw_circle(p + Vector2(13, 6), 5, c)
		_:
			if Spree.erledigt(o): s.draw_polyline(PackedVector2Array([p + Vector2(-6, 0), p + Vector2(-2, 5), p + Vector2(7, -5)]), c, 2.6, true)
			else: s.draw_string(Stil.fett, p + Vector2(-5, 8), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, c)
