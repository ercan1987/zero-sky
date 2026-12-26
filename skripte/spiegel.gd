class_name Spiegel extends Control
## Der Figuren-Builder: links die Strippe in 3D, rechts die Regler. Vor dem Spielstart und spaeter ueber das Menue.
var haupt: Node
var fertig: Callable
var abbruch: Callable
var knopf_weiter := "Weiter"
var a := {}
var blick := Strippenblick.new()
var _rechts: VBoxContainer
var _reiter := "Person"
var _knoepfe := {}
var _dirty := false
const REITER := {"Person": 0.0, "Gesicht": 1.0, "Haare": .92, "Haltung": 0.0, "Narben": .9, "Kleidung": 0.0}
var anfang := true    # vor dem Spielstart: Anzug ist gesetzt, keine Spuren der Erde
const KOEPFE := {
	"m": [
		["Jonne", {}],
		["Gärtner", {"alter": 52, "bart": 4, "frisur": 9, "haarfarbe": 1, "auge": 4, "gesicht": {"nase_lang": .5, "nase_breit": .4, "saecke": .5, "ohren_gross": .5}, "haltung": {"ruecken": -.4, "kopf": .1, "stand": .2}}],
		["Neuling", {"alter": 21, "bart": 0, "frisur": 3, "haarfarbe": 5, "groesse": .2, "gesicht": {"kinn_breit": -.5, "augen_gross": .5, "ohren_ab": .8, "kiefer": -.5}, "auge": 1, "ton": 0}],
		["Bohrmeister", {"alter": 46, "bart": 2, "frisur": 0, "herkunft": "af", "ton": 1, "statur": .9, "groesse": .9, "auge": 4, "haarfarbe": 0, "gesicht": {"kiefer": .7, "kinn_breit": .6, "nase_schief": .5}, "braue": 3, "haltung": {"ruecken": 1.0, "kopf": .5, "stand": 0.0}}],
		["Navigator", {"alter": 38, "bart": 0, "frisur": 9, "herkunft": "as", "ton": 1, "auge": 5, "haarfarbe": 0, "gesicht": {"wangenknochen": .6, "augen_offen": -.4, "kopf_lang": .3}}],
		["Funker", {"alter": 30, "bart": 4, "frisur": 7, "herkunft": "af", "ton": 2, "auge": 4, "haarfarbe": 0, "gesicht": {"lippe_oben": .4, "lippe_unten": .4, "wangenknochen": .5, "stirn": .2}, "statur": .3, "haltung": {"ruecken": -.1, "kopf": .3, "stand": .9}}]],
	"w": [
		["Jette", {"g": "w", "braue": 1, "frisur": 10, "haarfarbe": 2}],
		["Kommandantin", {"g": "w", "alter": 55, "frisur": 9, "haarfarbe": 6, "braue": 0, "gesicht": {"mund_winkel": -.4, "saecke": .5, "nase_hoecker": .6}, "auge": 3, "haltung": {"ruecken": 1.0, "kopf": .7, "stand": 0.0}}],
		["Pilotin", {"g": "w", "alter": 24, "frisur": 8, "haarfarbe": 0, "herkunft": "as", "ton": 0, "groesse": .15, "braue": 1, "auge": 5, "gesicht": {"augen_gross": .5, "kinn_breit": -.4, "nase_breit": -.3}}],
		["Technikerin", {"g": "w", "alter": 38, "frisur": 6, "herkunft": "af", "ton": 1, "haarfarbe": 0, "auge": 4, "statur": .6, "braue": 1, "gesicht": {"lippe_unten": .4, "wangen_voll": .5}}],
		["Ärztin", {"g": "w", "alter": 44, "frisur": 5, "haarfarbe": 4, "braue": 2, "auge": 1, "gesicht": {"kiefer": .4, "kopf_kantig": .4}}],
		["Rotfuchs", {"g": "w", "alter": 29, "frisur": 7, "haarfarbe": 3, "braue": 1, "auge": 2, "gesicht": {"wangenknochen": .5, "augen_schraeg": .5, "nase_spitze": .5}, "haltung": {"ruecken": -.1, "kopf": .3, "stand": .9}}]]}

func _ready() -> void:
	theme = Stil.thema; set_anchors_and_offsets_preset(PRESET_FULL_RECT); a = Aussehen.voll(Spiel.aussehen)
	var p := Panorama.new(); add_child(p); p.zeige("alex", 0.0)
	var d := ColorRect.new(); d.color = Color(Stil.TINTE, .42); d.set_anchors_and_offsets_preset(PRESET_FULL_RECT); d.mouse_filter = MOUSE_FILTER_IGNORE; add_child(d)
	blick.m.zeige(a, Spiel.talente); blick.set_anchors_preset(PRESET_FULL_RECT); blick.anchor_right = .54; blick.offset_left = 0; blick.offset_right = 0; blick.offset_top = 0; blick.offset_bottom = 0; add_child(blick)
	var li := HBoxContainer.new(); li.add_theme_constant_override("separation", 10); li.set_anchors_preset(PRESET_BOTTOM_LEFT); li.offset_left = 34; li.offset_top = -82; li.offset_bottom = -34; li.grow_vertical = GROW_DIRECTION_END; add_child(li)
	li.add_child(Stil.knopf("Gesicht", func(): blick.nah(1.0), 21)); li.add_child(Stil.knopf("Ganze Figur", func(): blick.nah(0.0), 21)); li.add_child(Stil.text("  Ziehen dreht, Mausrad zoomt", 19, Stil.GRAU))
	var s := Schild.neu(26); s.anchor_left = .54; s.anchor_right = 1; s.anchor_bottom = 1; s.offset_right = -30; s.offset_top = 30; s.offset_bottom = -30; add_child(s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); s.add_child(v)
	var k := HBoxContainer.new(); k.add_theme_constant_override("separation", 10); v.add_child(k)
	var t := Stil.text("Wer bist du?", 38, Stil.SALZ, Stil.schwer); t.size_flags_horizontal = SIZE_EXPAND_FILL; k.add_child(t)
	k.add_child(Stil.knopf("Würfeln", _wuerfle)); k.add_child(Stil.knopf("Zurücksetzen", func(): _nimm(KOEPFE[a.g][0][1])))
	var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 6); v.add_child(r)
	for n: String in REITER: if n != "Kleidung" or not anfang: var b := Stil.knopf(n, func(): _oeffne(n), 23); b.size_flags_horizontal = SIZE_EXPAND_FILL; r.add_child(b); _knoepfe[n] = b
	var ro := ScrollContainer.new(); ro.size_flags_vertical = SIZE_EXPAND_FILL; ro.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(ro)
	_rechts = VBoxContainer.new(); _rechts.size_flags_horizontal = SIZE_EXPAND_FILL; _rechts.add_theme_constant_override("separation", 8); var mr := MarginContainer.new(); mr.add_theme_constant_override("margin_right", 20); mr.size_flags_horizontal = SIZE_EXPAND_FILL; ro.add_child(mr); mr.add_child(_rechts)
	var u := HBoxContainer.new(); v.add_child(u); u.add_child(Stil.knopf("Zurück", func(): abbruch.call(), 24)); var z := Control.new(); z.size_flags_horizontal = SIZE_EXPAND_FILL; u.add_child(z)
	var w := Stil.knopf(knopf_weiter, func(): Spiel.aussehen = a.duplicate(true); fertig.call(), 30); w.add_theme_stylebox_override("normal", Stil.kasten(Stil.KORALLE.darkened(.1), 8, 26, 8)); w.add_theme_stylebox_override("hover", Stil.kasten(Stil.KORALLE, 8, 26, 8)); u.add_child(w)
	_oeffne("Person")

func _process(_dt: float) -> void:
	if _dirty: _dirty = false; blick.m.zeige(a, Spiel.talente); blick._richte()

func _oeffne(n: String) -> void:
	_reiter = n; blick.nah(REITER[n])
	for k in _knoepfe: _markiere(_knoepfe[k], k == n)
	_baue()

func _markiere(b: Button, an: bool) -> void:
	for z in ["normal", "hover"]:
		if an: b.add_theme_stylebox_override(z, Stil.kasten(Stil.KORALLE.darkened(.15)))
		else: b.remove_theme_stylebox_override(z)

func _nimm(x: Dictionary) -> void:
	var g: String = x.get("g", "m"); a = Aussehen.voll(x.duplicate(true)); a.g = g; _dirty = true; _baue()

func _setze(k: String, w: Variant, neu := true) -> void:
	a[k] = w; _dirty = true
	if neu: _baue.call_deferred()

func _baue() -> void:
	Fenster.leere(_rechts)
	match _reiter:
		"Person":
			_kopf("Fertige Figuren"); var g := GridContainer.new(); g.columns = 6; g.add_theme_constant_override("h_separation", 8); _rechts.add_child(g); var i := 0
			for x in KOEPFE[a.g]: g.add_child(_kopfkarte(a.g, i, x[0], x[1])); i += 1
			_wahl("Körper", [["m", "Mann"], ["w", "Frau"]], a.g, func(w): _nimm(KOEPFE[w][0][1]))
			_regler("Alter", 20, 55 if anfang else 75, a.alter, func(w): _setze("alter", w, false), "%d Jahre", 1); _regler("Statur", 0, 1, a.statur, func(w): _setze("statur", w, false), "", .01, ["hager", "kräftig"]); _regler("Größe", 0, 1, a.groesse, func(w): _setze("groesse", w, false), "", .01, ["klein", "groß"])
			_wahl("Gesichtszüge", [["ca", "Europäisch"], ["as", "Ostasiatisch"], ["af", "Afrikanisch"]], a.herkunft, func(w): _setze("herkunft", w))
			var f := []; for t in 3: var h: Array = Aussehen.HAUT[a.herkunft][t]; var grund: Color = {"ca": Color(.80, .62, .52), "as": Color(.80, .64, .50), "af": Color(.50, .34, .26)}[a.herkunft]; f.append([t, "", Color(grund.r * sqrt(h[0]), grund.g * sqrt(h[1]), grund.b * sqrt(h[2]))])
			_farben("Hautton", f, a.ton, func(w): _setze("ton", w))
		"Gesicht":
			for g: String in Aussehen.GESICHT:
				_kopf(g); var r := GridContainer.new(); r.columns = 2; r.add_theme_constant_override("h_separation", 26); r.add_theme_constant_override("v_separation", 2); _rechts.add_child(r)
				if g == "Augen": pass
				for x in Aussehen.GESICHT[g]: r.add_child(_schieber(x[1], -1, 1, float(a.gesicht.get(x[0], 0.0)), func(w): a.gesicht[x[0]] = w; _dirty = true, 150))
			var f := []; for i in Aussehen.AUGEN.size(): f.append([i, Aussehen.AUGEN[i][1], [Color("#a9c3cc"), Color("#4f7fa8"), Color("#5f8a5c"), Color("#8a9096"), Color("#6e4526"), Color("#2c1c12")][i]])
			_farben("Augenfarbe", f, a.auge, func(w): _setze("auge", w)); _wahl("Brauen", [[0, "Gerade"], [1, "Schmal"], [2, "Weich"], [3, "Buschig"]], a.braue, func(w): _setze("braue", w))
		"Haare":
			var l := []; for i in Aussehen.FRISUREN.size(): l.append([i, Aussehen.FRISUREN[i]])
			_wahl("Frisur", l, a.frisur, func(w): _setze("frisur", w))
			if a.g == "m": l = []; for i in Aussehen.BAERTE.size(): l.append([i, Aussehen.BAERTE[i]])
			if a.g == "m": _wahl("Bart", l, a.bart, func(w): _setze("bart", w))
			var f := []; for i in Aussehen.HAARFARBEN.size(): f.append([i, Aussehen.HAARFARBEN[i][0], Color(Aussehen.HAARFARBEN[i][1]).lightened(.08)])
			_farben("Haarfarbe", f, a.haarfarbe, func(w): _setze("haarfarbe", w)); _rechts.add_child(Stil.text("Natürliche Farben werden mit dem Alter von selbst grau.", 19, Stil.GRAU, null, true))
		"Haltung":
			_wahl("Wie du dastehst", Aussehen.HALTUNGEN.map(func(x): return [x[0], x[0]]), Aussehen.HALTUNGEN.reduce(func(r, x): return x[0] if x[1] == a.haltung else r, ""), func(w): _setze("haltung", Aussehen.HALTUNGEN.filter(func(x): return x[0] == w)[0][1].duplicate()))
			for x in Aussehen.HALTUNG: _regler(x[1], -1, 1, a.haltung.get(x[0], 0.0), func(w): a.haltung[x[0]] = w; _dirty = true, "", .01, [x[2], x[3]])
			_regler("Statur", 0, 1, a.statur, func(w): _setze("statur", w, false), "", .01, ["hager", "kräftig"]); _regler("Größe", 0, 1, a.groesse, func(w): _setze("groesse", w, false), "", .01, ["klein", "groß"])
			_rechts.add_child(Stil.text("Auf dem Mars wiegst du ein gutes Drittel. Hier trägt dich das Gestell an deinen Beinen, und man sieht dir an, wie du damit zurechtkommst.", 19, Stil.GRAU, null, true))
		"Narben":
			_mehrfach("Narben", Aussehen.NARBEN, "narben")
			if anfang: _rechts.add_child(Stil.text("Mehr Spuren hast du noch nicht. Die Erde holt das nach.", 19, Stil.GRAU, null, true)); return
			_mehrfach("Verbrennungen", Aussehen.BRAND, "brand"); _mehrfach("Verbände", Aussehen.VERBAENDE, "verband")
			_regler("Dreck und Schorf", 0, 1.3, a.dreck, func(w): _setze("dreck", w, false), "", .01, ["gewaschen", "nie gewaschen"])
			_rechts.add_child(Stil.text("Implantate sieht man auch. Dein erstes suchst du dir gleich im nächsten Schritt aus." if knopf_weiter == "Weiter" else "Deine Implantate sind ebenfalls sichtbar.", 20, Stil.GRAU, null, true))
		"Kleidung":
			_wahl("Was du trägst", [["anzug", "Anzug aus Tiefhall"], ["erde", "Kleidung der Erde"]], a.kleidung, func(w): _setze("kleidung", w))
			if a.kleidung == "anzug": _rechts.add_child(Stil.text("Der Anzug schützt vor dem Rauschen. Und jeder sieht sofort, dass du nicht von hier bist.", 19, Stil.GRAU, null, true)); return
			_farben("Mantel", _stoff(Aussehen.MANTEL, Color("#6b5640")), a.mantel, func(w): _setze("mantel", w)); _farben("Hose", _stoff(Aussehen.HOSE, Color("#5e5340")), a.hose, func(w): _setze("hose", w))
			_wahl("Kopf", Aussehen.HUETE, a.hut, func(w): _setze("hut", w)); _wahl("Schal", [[true, "An"], [false, "Aus"]], a.schal, func(w): _setze("schal", w)); _farben("Schal und Mütze", _stoff(Aussehen.SCHAL, Color("#5a4a3a")), a.tuch, func(w): _setze("tuch", w))
			_wahl("Flicken", [[true, "Aufgenäht"], [false, "Abgerissen"]], a.flicken, func(w): _setze("flicken", w)); _rechts.add_child(Stil.text("Die Kabeltrommel bleibt. Ohne Trommel glaubt dir keiner den Kabelzieher.", 19, Stil.GRAU, null, true))

func _stoff(l: Array, ohne: Color) -> Array:
	var r := []; for i in l.size(): r.append([i, l[i][0], Color(l[i][1]) if l[i][1] != "" else ohne])
	return r
func _kopf(t: String) -> void: _rechts.add_child(Stil.text(t, 25, Stil.SENF, Stil.fett))
func _fluss() -> HFlowContainer:
	var f := HFlowContainer.new(); f.add_theme_constant_override("h_separation", 8); f.add_theme_constant_override("v_separation", 8); _rechts.add_child(f); return f

func _wahl(t: String, l: Array, ist: Variant, f: Callable) -> void:
	_kopf(t); var h := _fluss()
	for x in l: var b := Stil.knopf(x[1], func(): f.call(x[0]), 21); _markiere(b, typeof(x[0]) == typeof(ist) and x[0] == ist or (x[0] is int and ist is float and int(ist) == x[0])); h.add_child(b)

func _mehrfach(t: String, l: Array, k: String) -> void:
	_kopf(t); var h := _fluss()
	for x in l:
		var an: bool = x[0] in a[k]
		var b := Stil.knopf(x[1], _tausche.bind(k, x[0]), 21)
		_markiere(b, an); h.add_child(b)

func _tausche(k: String, w: Variant) -> void:
	var n: Array = a[k].duplicate()
	if w in n: n.erase(w)
	else: n.append(w)
	_setze(k, n)

func _farben(t: String, l: Array, ist: Variant, f: Callable) -> void:
	var name_ := ""
	for x in l: if int(x[0]) == int(ist): name_ = x[1]
	_kopf(t + ("  ·  " + name_ if name_ != "" else "")); var h := _fluss()
	for x in l:
		var b := Stil.knopf("", func(): f.call(x[0])); b.custom_minimum_size = Vector2(50, 44); b.tooltip_text = x[1]
		for z in ["normal", "hover", "pressed"]:
			var s := Stil.kasten(x[2] if z != "hover" else x[2].lightened(.15), 6); s.set_border_width_all(3 if int(x[0]) == int(ist) else 1); s.border_color = Stil.WASSER if int(x[0]) == int(ist) else Color(Stil.GRAU, .5); b.add_theme_stylebox_override(z, s)
		h.add_child(b)

func _schieber(t: String, von: float, bis: float, ist: float, f: Callable, breit := 190, einheit := "", stufe := .01, enden := []) -> Control:
	var h := HBoxContainer.new(); h.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_theme_constant_override("separation", 10); var l := Stil.text(t, 21); l.custom_minimum_size.x = breit; h.add_child(l)
	if not enden.is_empty(): h.add_child(Stil.text(enden[0], 18, Stil.GRAU))
	var s := HSlider.new(); s.min_value = von; s.max_value = bis; s.step = stufe; s.value = ist; s.focus_mode = FOCUS_NONE; s.size_flags_horizontal = SIZE_EXPAND_FILL; s.custom_minimum_size = Vector2(110, 38); h.add_child(s)
	var p: Label = null
	if einheit != "": p = Stil.text(einheit % int(ist), 21, Stil.WASSER); p.custom_minimum_size.x = 84; h.add_child(p)
	if not enden.is_empty(): h.add_child(Stil.text(enden[1], 18, Stil.GRAU))
	s.value_changed.connect(func(w: float): f.call(w); if p: p.text = einheit % int(w)); return h
func _regler(t: String, von: float, bis: float, ist: float, f: Callable, einheit := "", stufe := .01, enden := []) -> void: _rechts.add_child(_schieber(t, von, bis, float(ist), f, 170, einheit, stufe, enden))

func _kopfkarte(g: String, i: int, n: String, x: Dictionary) -> Control:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 2); var b := Stil.knopf("", func(): _nimm(x)); b.custom_minimum_size = Vector2(94, 94); v.add_child(b); v.size_flags_horizontal = SIZE_EXPAND_FILL
	var t := Stil.bild("res://strippe3d/kopf_%s%d.png" % [g, i], 84); t.set_anchors_and_offsets_preset(PRESET_FULL_RECT); t.offset_left = 4; t.offset_top = 4; t.offset_right = -4; t.offset_bottom = -4; b.add_child(t)
	var l := Stil.text(n, 17, Stil.GRAU); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l); return v

func _wuerfle() -> void:
	var g: String = a.g; var n := Aussehen.voll({"g": g}); var gl := func(s: float) -> float: return clampf(randfn(0, s), -1, 1)
	n.alter = float(randi_range(20, 54 if anfang else 74)); n.statur = maxf(0, randfn(.2, .35)); n.statur = minf(n.statur, 1); n.groesse = randf(); n.herkunft = ["ca", "ca", "as", "af"].pick_random(); n.ton = randi() % 3; n.gesicht = {}
	for k: String in Aussehen.GESICHT_ALLE: n.gesicht[k] = snappedf(gl.call(.36), .01)
	n.frisur = randi() % Aussehen.FRISUREN.size(); n.bart = randi() % Aussehen.BAERTE.size() if g == "m" else 0; n.haarfarbe = randi() % Aussehen.HAARFARBEN.size() if randf() < .35 else randi() % 6; n.auge = randi() % Aussehen.AUGEN.size(); n.braue = randi() % 4
	n.hut = Aussehen.HUETE.pick_random()[0]; n.schal = randf() < .7; n.flicken = randf() < .8; n.mantel = randi() % Aussehen.MANTEL.size(); n.hose = randi() % Aussehen.HOSE.size(); n.tuch = randi() % Aussehen.SCHAL.size(); n.dreck = randf_range(.3, 1.2)
	n.narben = [1, 2, 3].filter(func(_x): return randf() < .25); n.brand = [1, 2].filter(func(_x): return randf() < .22); n.verband = ["verbandkopf", "augenklappe", "verbandarm"].filter(func(x): return randf() < (.12 if x != "verbandarm" else .5))
	if n.hut != "" and n.hut != "brille": n.verband.erase("verbandkopf")
	n.haltung = {"ruecken": snappedf(gl.call(.5), .01), "kopf": snappedf(gl.call(.4), .01), "stand": snappedf(gl.call(.4), .01)}
	if anfang: n.hut = ""; n.dreck = .12; n.brand = []; n.verband = []
	else: n.kleidung = a.kleidung
	a = n; _dirty = true; _baue()
