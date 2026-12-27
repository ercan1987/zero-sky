class_name Ortsplan extends Fenster
## Plan einer grossen Stadt: wo du bist, was du kennst, wer auf dich wartet. Bekannte Orte sind anklickbar.
const BREIT := 1120.0

## Haus -> Marke, an der man ankommt
const ZIELE := {"Fernsehturm, Foyer": "hatice", "Rotes Rathaus": "rat1", "Marienkirche": "kirche1", "Bahnhof Alexanderplatz": "nudel", "Zanges Werkstatt": "zange", "Kraftwerk Alex": "stulle", "Klinik Voss": "linh", "Berolinahaus": "bar1", "Alexanderhaus": "buch1", "Kaufhaus": "kauf1", "Hotel Panorama": "hotel1", "Haus des Lehrers": "schule1", "Kongresshalle": "ring_ansage", "Rathauspassage": "platte1", "Platte an der Alexanderstraße": "platte3", "Altbau, Rosenthaler Straße": "brot1", "Hinterhof": "alt2", "Altbau, Dircksenstraße": "alt3"}
## Offene Plaetze: Name, Marke
const PLAETZE := {"Deine Kapsel": "kapsel", "Weltuhr": "uhr", "Neptunbrunnen": "neptun", "Hafen": "start", "Containerdorf": "milo", "Der letzte Bus": "krause", "Markt": "markt2"}
## Kurze Namen fuer den Plan
const KURZ := {"Fernsehturm, Foyer": "Fernsehturm", "Bahnhof Alexanderplatz": "Bahnhof", "Berolinahaus": "Bar »Zum letzten Bus«", "Alexanderhaus": "Antiquariat & Herberge", "Haus des Lehrers": "Schule", "Kongresshalle": "Der Ring", "Platte an der Alexanderstraße": "Platte", "Altbau, Rosenthaler Straße": "Bäckerei", "Altbau, Dircksenstraße": "Altbau Dircksenstraße", "Zanges Werkstatt": "Zange", "Kraftwerk Alex": "Kraftwerk", "Klinik Voss": "Klinik", "Hotel Panorama": "Hotel"}

static func bekannt(o: String, n: String) -> bool: return Spiel.f("war_%s_%s" % [o, n])

static func neu(h: Node) -> Ortsplan:
	var f := Ortsplan.new(); f.haupt = h; var k: Karte = h.karte; f.baue(Daten.ORTE[k.ort].n, Vector2(BREIT + 60, 700))
	if Spiel.kapitel == 1: # Stadt und Umgebung sind zwei Karten
		var rk := Stil.knopf("Reisekarte von Berlin", func(): h.fahre(true)); rk.size_flags_vertical = SIZE_SHRINK_CENTER; var kopf := f.inhalt.get_child(0); kopf.add_child(rk); kopf.move_child(rk, 1)
	var m := BREIT / k.stadt.masse.x; var flaeche := Control.new(); flaeche.custom_minimum_size = k.stadt.masse * m; flaeche.clip_contents = true; f.inhalt.add_child(flaeche)
	var b := TextureRect.new(); b.texture = k.stadt.vorschau; b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b.size = k.stadt.masse * m; b.modulate = Color(.82, .88, .95); flaeche.add_child(b)
	var auf: Array = [] # Orte mit offenen Auftraegen
	var daten: Dictionary = Daten.gross(k.ort)
	for w in daten.WEGWEISER: if Spiel.pruefe(w[0]) and not w[1] in auf: auf.append(w[1])
	for e in _orte(k):
		var da: bool = bekannt(k.ort, e[0]); var n: String = daten.KURZ.get(e[0], e[0])
		var kn := Button.new(); kn.text = n; kn.disabled = not da; kn.focus_mode = FOCUS_NONE; kn.add_theme_font_override("font", Stil.eng_fett); kn.add_theme_font_size_override("font_size", 18)
		var fa: Color = Stil.SENF if e[0] in auf else (Stil.SALZ if da else Color(Stil.GRAU, .95))
		for s in [["normal", .86, 0.0], ["hover", 1.0, .16], ["pressed", 1.0, .05], ["disabled", .62, 0.0]]: kn.add_theme_stylebox_override(s[0], Stil.kasten(Color(Stil.TINTE.lightened(s[2]), s[1]), 4, 8, 3))
		for s in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]: kn.add_theme_color_override(s, Stil.WASSER if s == "font_hover_color" else fa)
		kn.tooltip_text = "Hingehen" if da else "Dort warst du noch nicht"
		flaeche.add_child(kn); var gr := kn.get_combined_minimum_size(); var p: Vector2 = e[1] * m; kn.position = (p - Vector2(gr.x / 2, gr.y + 5)).clamp(Vector2(2, 2), flaeche.custom_minimum_size - gr - Vector2(2, 2))
		if da: kn.pressed.connect(func(): h.springe(e[2]))
	var z := Control.new(); z.set_anchors_and_offsets_preset(PRESET_FULL_RECT); z.mouse_filter = MOUSE_FILTER_IGNORE; flaeche.add_child(z)
	z.draw.connect(func():
		for e in _orte(k): z.draw_circle(e[1] * m, 5.0 if e[0] in auf else 3.5, Stil.SENF if e[0] in auf else (Stil.WASSER if bekannt(k.ort, e[0]) else Color(Stil.GRAU, .8)))
		var p := k.strippe.position * m; var t := Time.get_ticks_msec() * .001
		z.draw_circle(p, 7, Stil.KORALLE); z.draw_arc(p, 10 + 6 * fposmod(t, 1.0), 0, TAU, 32, Color(Stil.KORALLE, 1 - fposmod(t, 1.0)), 2.5, true))
	var u := Timer.new(); u.wait_time = .04; u.autostart = true; u.timeout.connect(z.queue_redraw); f.add_child(u)
	f.inhalt.add_child(Stil.text("Rot: hier bist du. Gelb: hier wartet ein Auftrag. Wo du schon warst, kommst du mit einem Klick wieder hin. " + ("Aus dem Hafen fährt dein Boot über die Reisekarte." if Spiel.kapitel == 1 else "In andere Städte fliegt der Kormoran, unten am Steg."), 20, Stil.GRAU, Stil.schrift, true))
	return f

static func _orte(k: Karte) -> Array:
	var r: Array = []; var zi: Dictionary = Daten.gross(k.ort).ZIELE
	for i: String in k.stadt.kopf.haus:
		var h: Array = k.stadt.kopf.haus[i]
		if zi.has(h[0]): r.append([h[0], k.mitte(Vector2i(int((h[1] + h[3]) / 2) + k.OFF, int((h[2] + h[4]) / 2) + k.OFF)), zi[h[0]]])
	var pl: Dictionary = Daten.gross(k.ort).PLAETZE
	for n in pl: r.append([n, k.mitte(k.marken[pl[n]]), pl[n]])
	return r
