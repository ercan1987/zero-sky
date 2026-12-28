class_name Dialogfenster extends Control
## Gespraech: Portraet links, Text und Antworten rechts am unteren Rand.
signal vorbei
var haupt: Node
var id := ""
var figur: Figur
var knoten := ""
var anfang := ""   # anderer Einstieg als der uebliche
var _bild: TextureRect
var _por := ""
var _n: Label
var _u: Label
var _nu := ["", ""]
var _t: Label
var _a: VBoxContainer
var _zeit := 0.0
var _zweite := false
var _g: Label   # was ein Menschenkenner dazu denkt
func _baum() -> Dictionary: return Dialoge.D[id]

func setup(i: String, f: Figur) -> void:
	id = i; figur = f

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var g := ColorRect.new(); g.color = Color(Stil.TINTE, .25); g.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(g)
	var s := Schild.neu(26); s.anchor_left = .5; s.anchor_right = .5; s.anchor_top = 1; s.anchor_bottom = 1
	s.offset_left = -610; s.offset_right = 610; s.offset_top = -26; s.offset_bottom = -26; s.grow_vertical = GROW_DIRECTION_BEGIN; add_child(s)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 26); s.add_child(h)
	var por := id
	if id == "wache": por = "hai"
	if Reise.EREIGNIS.has(id): por = Reise.EREIGNIS[id].get("por", "-")
	if Spree.D.has(id): por = Spree.EREIGNIS.get(id, {}).get("por", "-")
	if figur and figur.daten.has("por") and id != "wache": por = figur.daten.por
	if ResourceLoader.exists(Daten.bild("res://portraits/" + por)):
		var p := Stil.bild(Daten.bild("res://portraits/" + por), 270); p.size_flags_vertical = SIZE_SHRINK_BEGIN; h.add_child(p); _bild = p as TextureRect
	elif [Nacht, Akt2, Akt3, Akt4, Haus].any(func(m): return m.NAMEN.has(id)): _bild = Stil.bild(Daten.bild("res://portraits/intendantin"), 270) as TextureRect; _bild.size_flags_vertical = SIZE_SHRINK_BEGIN; _bild.visible = false; h.add_child(_bild)
	_por = por
	var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 8); h.add_child(v)
	var n: String = ("Laderegler" if id == "regler" else "Steuerpult") if figur == null else ("Spreehai am Posten" if id == "wache" else figur.anzeigename())
	var u: String = ("Reichstagskuppel" if id == "regler" else "Station Teufelsberg") if figur == null else ("Vesnas Bande" if id == "wache" else str(figur.daten.get("u", "")))
	if figur == null and Alexander.DIALOGDINGE.values().has(id): n = Alexander.DINGE[Alexander.DIALOGDINGE.find_key(id)]; u = "Alexanderplatz"
	if figur == null and Daten.in_welt(Spiel.ort):
		var c: Dictionary = Daten.stadt(Spiel.ort); u = c.STADT.n
		n = "Station %d" % c.STADT.nr if id == "station" else str(Karte.DINGE[Spiel.ort].get(str(c.DIALOGDINGE.find_key(id)).get_slice("/", str(c.DIALOGDINGE.find_key(id)).count("/")), ""))
	if Nacht.NAMEN.has(id): n = Nacht.NAMEN[id][0]; u = Nacht.NAMEN[id][1]
	for m in [Akt2, Akt3, Akt4, Haus]: if m.NAMEN.has(id): n = m.NAMEN[id][0]; u = m.NAMEN[id][1]
	if Reise.EREIGNIS.has(id): n = Reise.EREIGNIS[id].n; u = Reise.EREIGNIS[id].u
	if Spree.FUNDE.has(id): n = Spree.FUNDE[id][0]; u = Spree.FUNDE[id][1]
	elif Spree.EREIGNIS.has(id): n = Spree.EREIGNIS[id].n; u = Spree.EREIGNIS[id].u
	elif id == "e_guertel": n = "Der Störgürtel"; u = "Hier hört das Wasser auf"
	var hk := HBoxContainer.new(); hk.add_theme_constant_override("separation", 14); v.add_child(hk)
	_n = Stil.text(n, 32, Stil.SALZ, Stil.schwer); hk.add_child(_n)
	var ul := Stil.text(u, 22, Stil.WASSER); ul.size_flags_vertical = SIZE_SHRINK_CENTER; hk.add_child(ul); _u = ul; _nu = [n, u]
	_t = Stil.text("", 25, Stil.SALZ, Stil.schrift, true); _t.custom_minimum_size = Vector2(840, 110); v.add_child(_t)
	_g = Stil.text("", 20, Stil.SENF, Stil.schrift, true); _g.visible = false; v.add_child(_g)
	_a = VBoxContainer.new(); _a.add_theme_constant_override("separation", 6); v.add_child(_a)
	gehe_zu(anfang if anfang != "" else Dialoge.start_knoten(id))

func gehe_zu(k: String) -> void:
	knoten = k
	var d: Dictionary = Dialoge.D[id][k]
	if d.has("do"): Spiel.wirke(d.do)
	var sp: Array = sprecher(d.get("wer", ""), _nu); _n.text = sp[0]; _u.text = sp[1]
	if _bild: # manche Saetze sagt jemand anderes
		var b: String = Daten.bild("res://portraits/" + str(d.get("bild", _por))); _bild.visible = ResourceLoader.exists(b)
		if _bild.visible: _bild.texture = load(b)
	_t.text = _text(d.t); _t.visible_ratio = 0; _zeit = 0; var ged := Talente.gedanke(d.get("wer", figur.id if figur else id)); _g.text = "Menschenkenner: " + ged; _g.visible = ged != ""; Ton.sprich(d.get("wer", id), _t.text)
	Fenster.leere(_a)
	var i := 0
	for a: Dictionary in d.a:
		if a.has("wenn") and not Spiel.pruefe(a.wenn): continue
		i += 1
		var tx := "%d.  %s" % [i, _text(a.t)]
		var ok := true
		if a.has("probe"):
			ok = Spiel.probe(a.probe); tx += "  [%s %d/%d]" % [Spiel.wertname(a.probe[0]), Spiel.wert(a.probe[0]), a.probe[1]]
		var b := Stil.knopf(tx, func(): antworte(a), 23); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if a.has("probe"): b.add_theme_color_override("font_color", Stil.WASSER if ok else Color("f3a48c"))
		if a.has("probe") and not ok and Talente.hat("kenner"): b.text += "  · Misslingen: " + Talente.folge(_baum(), a)
		_a.add_child(b)

static func sprecher(wer: String, sonst: Array) -> Array:
	if Spiel.ort == "hausstille" and wer == "ivo": return ["Ivo", "Kojennachbar"]
	for m in [Akt2, Akt3, Akt4, Nacht]: if m.SPRECHER.has(wer) and not (m == Nacht and wer == "lore" and Spiel.f("lore_frei")): return m.SPRECHER[wer]
	return sonst if wer != "lore" else ["Lore Krause", "Vorn rechts"]

func _text(t: String) -> String:
	t = Haus.text(t); t = Spree.text(Reise.text(t))
	if t.contains("@nah"): t = t.replace("@nah", {"kira": ["Ich bin noch hier, oder? Das ist meine Antwort. Frag nicht noch mal, sonst wird es peinlich.", "Müde. Aber die gute Sorte müde.", "Ich sehe dir zu. Mal sehen, was ich sehe.", "Frag mich, wenn ich nicht mehr wütend bin."],
		"zehn": ["ICH HABE HEUTE KEIN EINZIGES MAL GEWARTET. ICH HABE NACHGEZÄHLT.", "GUT. ICH HABE ZWEI NEUE LIEDER.", "ICH LERNE NOCH, WORAN MAN DAS MERKT.", "ICH VERSTEHE IHRE LETZTEN ENTSCHEIDUNGEN NICHT. ICH MÖCHTE SIE GERN VERSTEHEN."],
		"pip": ["Glänzend! Ich habe seit Tagen niemandem etwas berechnet, und es tut nicht einmal weh.", "Fabelhaft. Mir ist nur ein wenig zu viel Himmel.", "Der Hof tagt noch.", "Ich habe schon mit üblen Leuten verkehrt. Ich war meistens der übelste. Zurzeit bin ich mir da nicht sicher."]}.get(id, ["", "", "", ""])[Reise.NAH.map(func(z): return z[1]).find(Reise.naehe_wort(id))])
	if Reise.LAGE.has(id): t = t.replace("@lage", Reise.LAGE[id].get(Daten.heimat(Spiel.ort), "…"))
	if not Daten.in_welt(Spiel.ort): return t
	var c: Dictionary = Daten.stadt(Spiel.ort)
	return t.replace("@kira", c.KIRA).replace("{stadt}", c.STADT.n).replace("{nr}", str(c.STADT.nr))

func _exit_tree() -> void: Ton.schweig()

func antworte(a: Dictionary) -> void:
	var ziel: String = a.zu
	if a.has("probe"):
		if Spiel.probe(a.probe):
			var fl := "probe_%s_%s" % [id, a.zu]
			if not Spiel.f(fl): Spiel.flaggen[fl] = true; Spiel.gib_xp(20 + int(a.probe[1]) / 2 if a.probe[1] > 10 else 30)
		elif "zweitstimme" in Spiel.talente and not _zweite and Spiel.wert(a.probe[0]) + (12 if a.probe[1] > 10 else 1) >= int(a.probe[1]):
			_zweite = true; Spiel.meldung.emit("Die zweite Stimme sagt es noch einmal. Besser.", Stil.WASSER); Spiel.gib_xp(20)
		else: ziel = a.nein; Ton.fx("fehler", -10)
	if a.has("do"): Spiel.wirke(a.do)
	if ziel == "": vorbei.emit()
	elif ziel == "@": gehe_zu(Dialoge.start_knoten(id))
	else: gehe_zu(ziel)

func _process(dt: float) -> void:
	if _t.visible_ratio < 1: _zeit += dt; _t.visible_ratio = minf(1, _zeit * 95 / maxf(1, _t.text.length()))

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode >= KEY_1 and e.keycode <= KEY_9:
		var i: int = e.keycode - KEY_1
		get_viewport().set_input_as_handled()
		if i < _a.get_child_count(): (_a.get_child(i) as Button).pressed.emit()
