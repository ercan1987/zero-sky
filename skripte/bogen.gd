class_name Bogen extends Fenster
## Charakterbogen (Taste C): Werte, die drei Talentbaeume und die Implantate
var _r: HBoxContainer
var _oben: HBoxContainer
static var _blatt := "werte"
var _wahl := ""

static func neu(h: Node) -> Bogen:
	var f := Bogen.new(); f.haupt = h; f.baue(Spiel.rufname, Vector2(1500, 730))
	if Spiel.lern_offen > 0 and Spiel.stufe >= 3: _blatt = "talente"
	elif Spiel.punkte > 0 or Spiel.attr_offen > 0: _blatt = "werte"
	f._oben = HBoxContainer.new(); f._oben.add_theme_constant_override("separation", 8); f.inhalt.add_child(f._oben)
	f._r = HBoxContainer.new(); f._r.add_theme_constant_override("separation", 34); f.inhalt.add_child(f._r); f._zeige(); return f

func _zeige() -> void:
	leere(_r); leere(_oben)
	for b in [["werte", "Werte", Spiel.punkte + Spiel.attr_offen], ["talente", "Talente", Spiel.lern_offen], ["implantate", "Implantate", 0]]:
		var k := Stil.knopf("%s%s" % [b[1], "  ·  %d frei" % b[2] if b[2] > 0 else ""], func(): _blatt = b[0]; _zeige(), 22)
		if b[2] > 0: k.add_theme_color_override("font_color", Stil.SENF)
		if b[0] == _blatt: for s in ["normal", "hover"]: k.add_theme_stylebox_override(s, Stil.kasten(Stil.KORALLE.darkened(.15)))
		_oben.add_child(k)
	var st := Stil.text("Stufe %d%s" % [Spiel.stufe, "  ·  Erfahrung %d von %d" % [Spiel.xp, Spiel.xp_bis(Spiel.stufe)] if Spiel.stufe < Spiel.HOECHSTE else "  ·  höher geht es nicht"], 22, Stil.GRAU); st.size_flags_horizontal = SIZE_EXPAND_FILL; st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; st.size_flags_vertical = SIZE_SHRINK_CENTER; _oben.add_child(st)
	match _blatt:
		"talente": _talente()
		"implantate": _implantate()
		_: _werte()

# --- Werte ----------------------------------------------------------------------------------
func _werte() -> void:
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 330; a.add_theme_constant_override("separation", 6); _r.add_child(a)
	var p := Strippenblick.portraet(200); p.size_flags_horizontal = SIZE_SHRINK_BEGIN; a.add_child(p)
	for z in [["Lebenspunkte", "%d / %d" % [Spiel.hp, Spiel.max_hp()]], ["Aktionspunkte", Spiel.max_ap()], ["Schutz", Spiel.schutz()], ["Ausweichen", Spiel.ausweichen()], ["Traglast", "%d kg" % int(Tracht.traglast())]]: a.add_child(_paar(z[0], str(z[1])))
	if Spiel.kapitel == 2 and Daten.in_welt(Spiel.ort): a.add_child(_paar("Ruf in " + Daten.ORTE[Daten.heimat(Spiel.ort)].n, "%+d  %s" % [Spiel.ansehen(Daten.heimat(Spiel.ort)), Spiel.rufwort(Daten.heimat(Spiel.ort))]))
	for w in Spiel.wunden: a.add_child(Stil.text("%s: %s" % Spiel.WUNDEN[w], 20, Stil.KORALLE, null, true))
	if Spiel.kapitel == 2 and not Spiel.team.is_empty():
		a.add_child(Stil.text("Begleiter", 24, Stil.SALZ, Stil.fett))
		for i in Spiel.team: a.add_child(Stil.text("%s %s" % [Daten.FIGUREN[i].n, Reise.naehe_wort(i)], 20, Stil.WASSER, null, true))
	var b := VBoxContainer.new(); b.custom_minimum_size.x = 540; b.add_theme_constant_override("separation", 6); _r.add_child(b)
	b.add_child(Stil.text("Fertigkeiten" + ("  ·  %d Punkte frei" % Spiel.punkte if Spiel.punkte > 0 else ""), 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.FERTIGKEITEN:
		var h := _paar(Daten.FERTIGKEITEN[id][0], str(Spiel.fert(id)), Daten.FERTIGKEITEN[id][1])
		for n in [1, 5]:
			var k := Stil.knopf("+%d" % n, func(): var m := mini(n, Spiel.punkte); Spiel.punkte -= m; Spiel.bonus[id] = int(Spiel.bonus.get(id, 0)) + m; Spiel.geaendert.emit(); _zeige(), 20)
			k.disabled = Spiel.punkte <= 0 or Spiel.fert(id) >= 120; k.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(k)
		b.add_child(h)
	var c := VBoxContainer.new(); c.custom_minimum_size.x = 480; c.add_theme_constant_override("separation", 6); _r.add_child(c)
	c.add_child(Stil.text("Attribute" + ("  ·  %d Punkt%s frei" % [Spiel.attr_offen, "e" if Spiel.attr_offen > 1 else ""] if Spiel.attr_offen > 0 else ""), 26, Stil.SALZ, Stil.fett))
	for id: String in Daten.ATTRIBUTE:
		var h := _paar(Daten.ATTRIBUTE[id][0] + (" (+2)" if id == "kraft" and "hydraulik" in Spiel.talente else ""), str(Spiel.attr[id]), Daten.ATTRIBUTE[id][1]); c.add_child(h)
		if Spiel.attr_offen > 0: var k := Stil.knopf("+1", func(): Spiel.attr[id] += 1; Spiel.attr_offen -= 1; Ton.fx("stufe"); Spiel.geaendert.emit(); _zeige(), 20); k.disabled = int(Spiel.attr[id]) >= 10; k.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(k)
	c.add_child(Stil.text("Jede Stufe bringt Leben und Punkte, jede dritte ein Talent, jede fünfte ein Attribut. Bei Stufe 50 ist Schluss.", 19, Stil.GRAU, null, true))

func _paar(a: String, b: String, unten := "") -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -4); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
	v.add_child(Stil.text(a, 23)); if unten != "": v.add_child(Stil.text(unten, 17, Stil.GRAU))
	var z := Stil.text(b, 26 if unten != "" else 24, Stil.SENF, Stil.eng_fett); z.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(z); return h

# --- Talente --------------------------------------------------------------------------------
const FARBE := {"k": Color("ff8a6b"), "s": Color("ffc24a"), "h": Color("5fd6e8")}

func _talente() -> void:
	var alles := VBoxContainer.new(); alles.add_theme_constant_override("separation", 12); alles.size_flags_horizontal = SIZE_EXPAND_FILL; _r.add_child(alles)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 26); alles.add_child(h)
	for b: String in Talente.BAEUME:
		var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); v.custom_minimum_size.x = 476; v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v)
		var meine := Talente.DATEN.keys().filter(func(t): return Talente.DATEN[t][0] == b); var zahl := meine.filter(Talente.hat).size()
		var kopf := HBoxContainer.new(); kopf.add_theme_constant_override("separation", 12); v.add_child(kopf); kopf.add_child(Stil.text(Talente.BAEUME[b][0], 28, FARBE[b], Stil.schwer)); var ku := Stil.text("%s" % Talente.BAEUME[b][1] if zahl == 0 else "%d gelernt" % zahl, 18, Stil.GRAU); ku.size_flags_vertical = SIZE_SHRINK_CENTER; kopf.add_child(ku)
		for r in 3:
			var auf: bool = Spiel.stufe >= Talente.AB[r]; v.add_child(Stil.text("%s  ·  ab Stufe %d" % [Talente.RANG[r], Talente.AB[r]], 18, Stil.SALZ if auf else Stil.GRAU, Stil.fett))
			var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 6); g.add_theme_constant_override("v_separation", 6); v.add_child(g)
			for t: String in meine: if Talente.DATEN[t][1] == r: g.add_child(_kachel(t, FARBE[b]))
	var u := PanelContainer.new(); u.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .55), 6, 18, 10)); u.custom_minimum_size.y = 84; alles.add_child(u)
	var uh := HBoxContainer.new(); uh.add_theme_constant_override("separation", 20); u.add_child(uh); var uv := VBoxContainer.new(); uv.add_theme_constant_override("separation", 0); uv.size_flags_horizontal = SIZE_EXPAND_FILL; uh.add_child(uv)
	if _wahl == "":
		uv.add_child(Stil.text("%d Talent%s frei" % [Spiel.lern_offen, "e" if Spiel.lern_offen > 1 else ""] if Spiel.lern_offen > 0 else "Gerade ist kein Talent frei", 24, Stil.SENF if Spiel.lern_offen > 0 else Stil.SALZ, Stil.fett))
		uv.add_child(Stil.text("Klick ein Talent an, um zu sehen, was es tut. Jede dritte Stufe bringt eins, bis Stufe 50 sind es 16 von 45. Gelernt ist gelernt.", 20, Color("b9c7d3"), null, true)); return
	var d: Array = Talente.DATEN[_wahl]; uv.add_child(Stil.text(d[2], 26, FARBE[d[0]], Stil.fett)); uv.add_child(Stil.text(d[3], 22, Stil.SALZ, null, true))
	if Talente.hat(_wahl): var ge := Stil.text("Gelernt", 24, Stil.WASSER, Stil.fett); ge.size_flags_vertical = SIZE_SHRINK_CENTER; uh.add_child(ge); return
	var k := Stil.knopf("Lernen" if Talente.frei(_wahl) else "Ab Stufe %d" % Talente.AB[d[1]], func(): Talente.lerne(_wahl); _zeige(), 26); k.size_flags_vertical = SIZE_SHRINK_CENTER; k.custom_minimum_size.x = 170; k.disabled = not Talente.lernbar(_wahl); uh.add_child(k)
	if not k.disabled: for s in ["normal", "hover"]: k.add_theme_stylebox_override(s, Stil.kasten(Stil.KORALLE.darkened(.1 if s == "normal" else .0), 8, 26, 8))

func _kachel(t: String, f: Color) -> Button:
	var d: Array = Talente.DATEN[t]; var da := Talente.hat(t); var k := Stil.knopf(("✓  " if da else "") + d[2], func(): _wahl = t; _zeige(), 20)
	k.alignment = HORIZONTAL_ALIGNMENT_LEFT; k.custom_minimum_size = Vector2(232, 40); k.size_flags_horizontal = SIZE_EXPAND_FILL; k.tooltip_text = d[3]
	var g := Color(f.darkened(.62), .95) if da else (Stil.EMAILLE_HELL if Talente.lernbar(t) else Color(Stil.EMAILLE_HELL, .35))
	if t == _wahl: g = f.darkened(.35)
	for s in ["normal", "hover"]: k.add_theme_stylebox_override(s, Stil.kasten(g.lightened(.08) if s == "hover" else g, 6, 14, 5))
	k.add_theme_color_override("font_color", Stil.SALZ if da or t == _wahl or Talente.lernbar(t) else (Color("93a3b1") if Talente.frei(t) else Color("66747f")))
	k.gui_input.connect(func(e): if e is InputEventMouseButton and e.double_click and Talente.lernbar(t): Talente.lerne(t); _zeige.call_deferred())
	return k

# --- Implantate -----------------------------------------------------------------------------
func _implantate() -> void:
	var a := VBoxContainer.new(); a.custom_minimum_size.x = 380; a.add_theme_constant_override("separation", 8); _r.add_child(a)
	a.add_child(Strippenblick.portraet(300)); a.add_child(Stil.text("%d von %d Plätzen belegt" % [Spiel.talente.size(), Implantate.platz()], 26, Stil.SENF, Stil.fett))
	a.add_child(Stil.text("Implantate findest, kaufst oder verdienst du dir. Dr. Voss am Alex und Dr. Lin in Suzhou setzen sie ein und nehmen sie heraus. In der Tasche kannst du es selbst tun, wenn du die Zähne zusammenbeißt. Drei Punkte Kraft bringen einen Platz mehr.", 20, Color("b9c7d3"), null, true))
	var ro := rolle(Vector2(960, 560)); _r.add_child(ro.get_parent())
	if Spiel.talente.is_empty(): ro.add_child(Stil.text("Noch keins. Du bist von Kopf bis Fuß Originalteil.", 24, Stil.GRAU))
	for t: String in Spiel.talente: ro.add_child(zeile_implantat(t))
	for d: String in Spiel.inv: if Daten.GEGENSTAENDE[d].art == "implantat": var z := zeile_implantat(d.substr(2)); z.modulate.a = .6; z.tooltip_text = "Liegt in deiner Tasche"; ro.add_child(z)

static func zeile_implantat(t: String, knopf: Control = null) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", Stil.kasten(Color(Stil.EMAILLE_HELL, .55), 6, 14, 6)); p.size_flags_horizontal = SIZE_EXPAND_FILL; var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); p.add_child(h); h.add_child(Stil.bild(Daten.icon("i_" + t), 58))
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 0); v.size_flags_horizontal = SIZE_EXPAND_FILL; h.add_child(v); v.add_child(Stil.text(Implantate.name_von(t), 24, Stil.SALZ, Stil.fett))
	var d: Array = Daten.TALENTE[t] if Daten.TALENTE.has(t) else Daten.IMPLANTATE[t]; v.add_child(Stil.text(d[1], 20, Stil.WASSER, null, true))
	if d.size() > 2: v.add_child(Stil.text("Nebenwirkung behoben" if Spiel.f("mild_" + t) else d[2], 19, Stil.GRAU if Spiel.f("mild_" + t) else Color("f3a48c"), null, true))
	if knopf: knopf.size_flags_vertical = SIZE_SHRINK_CENTER; h.add_child(knopf)
	return p
