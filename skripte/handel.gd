class_name Handel extends Fenster
var wer := ""
var _l: VBoxContainer
var _r: VBoxContainer
var _g: Label
static var lager := {}

static func neu(h: Node, w: String) -> Handel:
	var f := Handel.new(); f.haupt = h; f.wer = w
	if not lager.has(w): lager[w] = Daten.LADEN[w].duplicate(true)
	f.baue("Handel mit %s" % Daten.FIGUREN[w].n if Daten.FIGUREN.has(w) else "Einkaufen", Vector2(1120, 640))
	f._g = Stil.text("", 24, Stil.SENF, Stil.eng_fett); f.inhalt.add_child(f._g)
	var hb := HBoxContainer.new(); hb.add_theme_constant_override("separation", 26); f.inhalt.add_child(hb)
	for i in 2:
		var v := VBoxContainer.new(); v.size_flags_horizontal = SIZE_EXPAND_FILL; hb.add_child(v)
		v.add_child(Stil.text(["Kaufen", "Verkaufen"][i], 26, Stil.SALZ, Stil.fett))
		var ro := f.rolle(Vector2(510, 470)); v.add_child(ro.get_parent())
		if i == 0: f._l = ro
		else: f._r = ro
	f._zeige(); return f

func _zeige() -> void:
	_g.text = "Du hast %d Watt" % Spiel.geld
	leere(_l); leere(_r)
	for e in lager[wer]:
		if e[1] <= 0: continue
		var p := Spiel.preis(e[0], true)
		var n := 10 if Daten.GEGENSTAENDE[e[0]].art == "munition" else 1
		n = mini(n, e[1])
		var b := zeile(e[0], n, str(p * n), func(): _kauf(e, p * n, n)); b.disabled = Spiel.geld < p * n; b.tooltip_text = _info(e[0]); _l.add_child(b)
	for d: String in Spiel.inv:
		if Daten.GEGENSTAENDE[d].wert == 0 or (int(Spiel.inv[d]) < 2 and (d in [Spiel.waffe, Spiel.waffe2] or Tracht.an(d))): continue
		var p := Spiel.preis(d, false)
		var b := zeile(d, int(Spiel.inv[d]), str(p), func(): _verkauf(d, p)); b.tooltip_text = _info(d); _r.add_child(b)

static func _info(d: String) -> String:
	var g: Dictionary = Daten.GEGENSTAENDE[d]; var t: String = g.get("txt", "")
	if g.art == "waffe": t = "%s. Schaden %d bis %d, %d AP, Reichweite %d\n%s.\n%s" % [Waffen.ART[Waffen.fam(d)].n, g.s[0], g.s[1], g.ap, g.rw, Waffen.ART[Waffen.fam(d)].immer, t]
	if g.art == "wurf": t = "%s.\n%s" % [Waffen.WURFTEXT[d], t]
	if g.art == "ruestung": t = "%s, %s. %s\n%s" % [Tracht.PLAETZE[g.platz], Tracht.BAU[g.bau], ", ".join(Tracht.vergleich(d).map(func(x): return "%s %d → %d" % x)), t]
	return t

func _kauf(e: Array, p: int, n: int) -> void:
	if Spiel.geld < p: return
	Spiel.geld -= p; e[1] -= n; Spiel.gib(e[0], n, true); Ton.fx("nehmen"); _zeige()

func _verkauf(d: String, p: int) -> void:
	Spiel.geld += p; Spiel.nimm(d, 1); Ton.fx("nehmen")
	var da := false
	for e in lager[wer]:
		if e[0] == d: e[1] += 1; da = true
	if not da: lager[wer].append([d, 1])
	_zeige()
