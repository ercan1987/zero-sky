class_name Karte extends Node2D
## Ein Schauplatz: Hintergrund, Raster, Figuren, Eingabe und Erkundung.
## Marken (Figuren, Kisten, Ausgang) liegen als Marker2D in szenen/karten/<ort>.tscn und lassen sich im Editor verschieben.

signal rede(id: String, figur: Figur)
signal pluendern(titel: String, beute: Array, geld: int, schluessel: String)
signal ausgang
signal hinweis(text: String)
signal ende(art: String)
signal verloren

const N := 88
const OFF := 44
const BREITE := 3200.0
const HOEHE := 2000.0

const BESETZUNG := {
	"kielholm": {"wiebke": "wiebke", "onno": "onno", "suder": "suder", "grete": "grete", "pelle": "pelle", "hauke": "hauke", "mirko": "mirko", "brod": "brod", "frau1": "frau", "frau2": "frau", "mann1": "mann", "mann2": "mann"},
	"walfriedhof": {"krabbe1": "krabbe", "krabbe2": "krabbe", "krabbe3": "krabbe", "krabbe4": "krabbe"},
	"riff": {"wache": "pirat", "pirat1": "pirat", "pirat2": "messerfrau", "schuetze1": "schuetze", "rahel": "rahel", "ida": "ida"},
	"turm": {"boje1": "wachboje", "boje2": "wachboje", "boje3": "wachboje", "waerter": "waerter"},
}
const DINGE := {
	"kielholm": {"leck": "Feuchter Boden", "rumpf": "Rumpf der Henrike", "exit": "Weg ins Becken"},
	"walfriedhof": {"grab": "Grab unter dem Anker", "exit": "Weg ins Becken"},
	"riff": {"kaefig": "Käfig", "exit": "Weg ins Becken"},
	"turm": {"pult": "Steuerpult", "tuer": "Tür von Turm 9", "schott": "Schottrad", "exit": "Weg ins Becken"},
}

var ort := ""
var tiefe: Texture2D
var raster := PackedByteArray()
var licht := PackedByteArray()
var marken := {}
var figuren: Array[Figur] = []
var lotse: Figur
var grete: Figur
var astar := AStarGrid2D.new()
var kamera := Camera2D.new()
var kampf: Kampf
var gesperrt := false
var _ebene := Node2D.new()
var _unten: Bodenzeichner
var _oben := Node2D.new()
var _ziel: Callable
var _sonne := Color.WHITE
var _schatten := Color.GRAY
var _folge := true
var _wander := 3.0
var schwebt: Variant = null
var zeige_alles := false

func lade(o: String, start := Vector2i(-1, -1)) -> void:
	ort = o
	var info: Dictionary = Daten.ORTE[o]
	_sonne = info.sonne; _schatten = info.schatten
	tiefe = load("res://karten/%s_tiefe.png" % o)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://karten/%s.json" % o))
	raster = (d.grid as String).to_ascii_buffer()
	for i in raster.size(): raster[i] -= 48
	licht = PackedByteArray(); licht.resize(N * N * 4)
	for i in N * N * 4: licht[i] = int(d.light[i])
	var sz: Node2D = load("res://szenen/karten/%s.tscn" % o).instantiate()
	add_child(sz)
	var bild: Sprite2D = sz.get_node("Bild")
	var m := ShaderMaterial.new(); m.shader = load("res://shader/karte.gdshader")
	m.set_shader_parameter("tiefe", tiefe); m.set_shader_parameter("rauschen", rauschbild())
	bild.material = m
	astar.region = Rect2i(0, 0, N, N); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for j in N: for i in N:
		var v := raster[j * N + i]
		if v == 1 or v == 3: astar.set_point_solid(Vector2i(i, j))
		elif v == 2: astar.set_point_weight_scale(Vector2i(i, j), 1.6)
	for k in sz.get_node("Marken").get_children(): marken[str(k.name)] = zelle_bei(k.position)
	_unten = Bodenzeichner.new(); _unten.karte = self; add_child(_unten)
	_ebene.y_sort_enabled = true; add_child(_ebene)
	add_child(_oben)
	kampf = Kampf.new(); kampf.karte = self; add_child(kampf)
	add_child(kamera); kamera.make_current(); kamera.position_smoothing_enabled = true; kamera.position_smoothing_speed = 7
	_bevoelkere(start)
	kamera.position = _begrenzt(lotse.position); kamera.reset_smoothing()
	Ton.musik(info.musik)

static var _rb: Texture2D
static func rauschbild() -> Texture2D:
	if _rb == null:
		var fn := FastNoiseLite.new(); fn.frequency = .016; fn.fractal_octaves = 4; fn.seed = 4
		var im := fn.get_seamless_image(256, 256, false, false, .5); im.generate_mipmaps(); _rb = ImageTexture.create_from_image(im)
	return _rb

# --- Raster -------------------------------------------------------------------
func mitte(z: Vector2i) -> Vector2:
	var x := z.x - OFF + .5
	var y := z.y - OFF + .5
	return Vector2(BREITE / 2 + (x - y) * 48, HOEHE / 2 + (x + y) * 24)

func zelle_bei(p: Vector2) -> Vector2i:
	var a := (p.x - BREITE / 2) / 48.0
	var b := (p.y - HOEHE / 2) / 24.0
	return Vector2i(floori((a + b) / 2) + OFF, floori((b - a) / 2) + OFF)

func wert(z: Vector2i) -> int:
	if z.x < 0 or z.y < 0 or z.x >= N or z.y >= N: return 3
	return raster[z.y * N + z.x]

func begehbar(z: Vector2i) -> bool:
	var v := wert(z)
	return v == 0 or v == 2

func lichtfarbe(z: Vector2i) -> Color:
	if z.x < 0 or z.y < 0 or z.x >= N or z.y >= N: return Color.WHITE
	var i := (z.y * N + z.x) * 4
	var c := _schatten.lerp(_sonne, licht[i] / 100.0)
	var l := (licht[i + 1] + licht[i + 2] + licht[i + 3]) / 3.0
	return Color(c.r + (licht[i + 1] + l) * .0007, c.g + (licht[i + 2] + l) * .0007, c.b + (licht[i + 3] + l) * .0007)

func figur_auf(z: Vector2i, ausser: Figur = null) -> Figur:
	for f in figuren:
		if f != ausser and not f.tot and f.visible and f.zelle == z: return f
	return null

func freie_zelle(um: Vector2i, von := Vector2i(-1, -1)) -> Vector2i:
	var best := um; var bd := 1e9
	for r in range(0, 9):
		for j in range(-r, r + 1): for i in range(-r, r + 1):
			if maxi(absi(i), absi(j)) != r: continue
			var z := um + Vector2i(i, j)
			if not begehbar(z) or figur_auf(z): continue
			var d := Vector2(i, j).length() * 3.0 + (Vector2(z - von).length() * .5 if von.x >= 0 else 0.0)
			if von.x >= 0 and von != z and astar.get_id_path(von, z).is_empty(): continue
			if d < bd: bd = d; best = z
		if bd < 1e8: return best
	return best

func sicht(a: Vector2i, b: Vector2i) -> bool:
	for z in linie(a, b):
		if wert(z) == 3: return false
	return true

func linie(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	var n := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(1, n):
		r.append(Vector2i((Vector2(a) + Vector2(b - a) * (float(i) / n)).round()))
	return r

static func abstand(a: Vector2i, b: Vector2i) -> float:
	return Vector2(a - b).length()

# --- Figuren --------------------------------------------------------------------
func _neu(id: String, z: Vector2i, m := "") -> Figur:
	var f := Figur.new()
	f.setup(self, id, z, m); _ebene.add_child(f); figuren.append(f)
	return f

func _bevoelkere(start: Vector2i) -> void:
	lotse = Figur.new(); lotse.ist_lotse = true
	var sz := freie_zelle(start if start.x >= 0 else marken["start"])
	lotse.setup(self, "lotse", sz); _ebene.add_child(lotse); figuren.append(lotse)
	lotse.schritt.connect(_nach_schritt)
	kleide_an()
	var tote: Array = Spiel.tote.get(ort, [])
	for m in BESETZUNG[ort]:
		var id: String = BESETZUNG[ort][m]
		if m in tote: continue
		if id == "grete" and Spiel.f("begleiter"): continue
		if id == "ida" and Spiel.f("ida_heim"): continue
		var f := _neu(id, freie_zelle(marken[m]), m)
		f.richtung = randi() % 8 if id in ["krabbe", "frau", "mann"] else 1
	if ort == "kielholm" and Spiel.f("ida_heim"): _neu("ida", freie_zelle(marken["grete"] + Vector2i(2, 1)), "ida")
	if Spiel.f("begleiter"): hole_grete()
	aktualisiere_feinde()

func hole_grete() -> void:
	for f in figuren:
		if f.id == "grete": grete = f
	if grete == null: grete = _neu("grete", freie_zelle(lotse.zelle + Vector2i(1, 1)), "grete")
	grete.ist_begleiter = true; grete.hp = Spiel.grete_hp; grete._aktualisiere()

func entlasse_grete() -> void:
	if grete == null: return
	grete.ist_begleiter = false
	if ort != "kielholm":
		figuren.erase(grete); grete.queue_free()
	grete = null

func aktualisiere_feinde() -> void:
	for f in figuren:
		if f.tot: continue
		if f.id == "krabbe": f.feindlich = true
		elif f.id == "wachboje":
			f.feindlich = not (Spiel.f("losung") or Spiel.f("bojen_aus"))
			if Spiel.f("bojen_aus"): f.set_process(false)
		elif f.id in ["pirat", "messerfrau", "schuetze", "rahel"]: f.feindlich = Spiel.f("riff_feind")

func kleide_an() -> void:
	lotse.setze_bild("lotse_%d" % int(Daten.GEGENSTAENDE[Spiel.waffe].spr))

func entferne(marke: String) -> void:
	for f in figuren:
		if f.marke == marke or f.id == marke:
			figuren.erase(f); f.queue_free(); return

func ausblenden() -> void:
	gesperrt = true; lotse.halt()

# --- Erkundung ---------------------------------------------------------------------
func _process(dt: float) -> void:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if not gesperrt and v != Vector2.ZERO:
		_folge = false; kamera.position = _begrenzt(kamera.position + v * 900 * dt)
	if lotse and lotse.laeuft() and _folge: kamera.position = _begrenzt(lotse.position)
	if kampf.aktiv or lotse == null: return
	lotse.geschw = 2.6 if Spiel.schleicht else 4.6
	if grete and not grete.tot and not grete.laeuft() and abstand(grete.zelle, lotse.zelle) > 3.2:
		var z := freie_zelle(lotse.zelle, grete.zelle)
		var p := astar.get_id_path(grete.zelle, z)
		if p.size() > 1: p.pop_front(); grete.geschw = 4.9; grete.gehe(p)
	_wander -= dt
	if _wander < 0:
		_wander = randf_range(1.5, 4)
		var w: Array = figuren.filter(func(f): return f.id in ["frau", "mann", "krabbe"] and not f.laeuft() and not f.tot)
		if not w.is_empty() and not gesperrt:
			var f: Figur = w.pick_random()
			var z := f.zelle + Vector2i(randi_range(-4, 4), randi_range(-4, 4))
			if begehbar(z) and figur_auf(z) == null and abstand(z, marken.get(f.marke, z)) < 7:
				var p := astar.get_id_path(f.zelle, z)
				if p.size() > 1 and p.size() < 12: p.pop_front(); f.geschw = 2.2; f.gehe(p)
		if not gesperrt: _wahrnehmung()

func _begrenzt(p: Vector2) -> Vector2:
	var h := get_viewport_rect().size / kamera.zoom / 2
	return Vector2(clampf(p.x, minf(h.x, BREITE / 2), maxf(BREITE - h.x, BREITE / 2)), clampf(p.y, minf(h.y, HOEHE / 2), maxf(HOEHE - h.y, HOEHE / 2)))

func zoome(f: float) -> void:
	var g := get_viewport_rect().size
	var mn := maxf(g.x / BREITE, g.y / HOEHE)
	var z := clampf(kamera.zoom.x * f, maxf(mn, .7), 1.7)
	kamera.zoom = Vector2(z, z); kamera.position = _begrenzt(kamera.position)

func sichtweite() -> float:
	return 10.0 - (Spiel.fert("schleichen") / 17.0 if Spiel.schleicht else 0.0)

func _nach_schritt() -> void:
	if kampf.aktiv: return
	_wahrnehmung()

func _wahrnehmung() -> void:
	if gesperrt or kampf.aktiv: return
	for f in figuren:
		if f.feindlich and not f.tot and abstand(f.zelle, lotse.zelle) < sichtweite() and sicht(f.zelle, lotse.zelle):
			lotse.halt(); hinweis.emit("%s hat dich bemerkt!" % f.anzeigename()); kampf.beginne(""); return
	if ort == "riff" and not Spiel.f("riff_frei") and not Spiel.f("riff_feind") and not Spiel.f("rahel_freund"):
		for f in figuren:
			if f.tot or not f.id in ["pirat", "messerfrau", "schuetze", "rahel"]: continue
			var d := abstand(f.zelle, lotse.zelle)
			if f.marke == "wache":
				if d < 5.5 * sichtweite() / 10.0 and not Spiel.f("wache_gesprochen"):
					lotse.halt(); f.blicke(lotse.zelle); rede.emit("wache", f); return
			elif d < sichtweite() * .75 and sicht(f.zelle, lotse.zelle):
				lotse.halt(); hinweis.emit("Ein Fremder im Lager! Die Räuber greifen an."); kampf.beginne("raeuber"); return

func laufe_zu(z: Vector2i, danach := Callable()) -> void:
	_folge = true; _ziel = danach
	if z == lotse.zelle:
		if danach.is_valid(): danach.call()
		return
	var p := astar.get_id_path(lotse.zelle, z)
	if p.is_empty():
		hinweis.emit("Dort kommst du nicht hin."); return
	p.pop_front()
	if lotse.angekommen.is_connected(_da): lotse.angekommen.disconnect(_da)
	lotse.angekommen.connect(_da, CONNECT_ONE_SHOT)
	lotse.gehe(p)

func _da() -> void:
	var z := _ziel; _ziel = Callable()
	if z.is_valid() and not kampf.aktiv: z.call()

func nahe(z: Vector2i, reich := 1.6) -> Vector2i:
	if abstand(lotse.zelle, z) <= reich: return lotse.zelle
	return freie_zelle(z, lotse.zelle)

func ding_name(m: String) -> String:
	var k := ort + "/" + m
	if Daten.KISTEN.has(k): return Daten.KISTEN[k].n + (" (leer)" if Spiel.kisten.get(k, false) else "")
	return DINGE[ort].get(m, m)

func alle_dinge() -> Array:
	var r: Array = DINGE[ort].keys()
	for k: String in Daten.KISTEN:
		if k.begins_with(ort + "/"): r.append(k.get_slice("/", 1))
	return r

func _unter_maus(p: Vector2) -> Variant:
	var best: Figur = null
	for f in figuren:
		if f == lotse or not f.visible: continue
		if f.tot and f.beute.is_empty(): continue
		if f.getroffen_von_maus(p) and (best == null or (best.tot and not f.tot) or (f.position.y > best.position.y and f.tot == best.tot)): best = f
	if best: return best
	if not kampf.aktiv:
		for m in alle_dinge():
			if marken.has(m) and mitte(marken[m]).distance_to(p + Vector2(0, 14)) < 58: return m
	return null

func _unhandled_input(e: InputEvent) -> void:
	if gesperrt or lotse == null: return
	if e is InputEventMouseMotion:
		var p := get_global_mouse_position()
		var n = _unter_maus(p)
		if n is Figur != schwebt is Figur or n != schwebt:
			if schwebt is Figur and is_instance_valid(schwebt): schwebt.saum(Color(0, 0, 0, 0))
			schwebt = n
			if n is Figur: n.saum(Stil.KORALLE if n.feindlich and not n.tot else Stil.SENF)
		kampf.maus(zelle_bei(p)); _unten.queue_redraw()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoome(1.1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoome(.91)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			var p := get_global_mouse_position()
			schwebt = _unter_maus(p); klick(p)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			var w = _unter_maus(get_global_mouse_position())
			if w is Figur: hinweis.emit(beschreibe(w))
			elif w is String: hinweis.emit(ding_name(w))

func beschreibe(f: Figur) -> String:
	if f.tot: return "%s. Rührt sich nicht mehr." % f.anzeigename()
	var z := "unverletzt" if f.hp >= f.hp_max else ("angeschlagen" if f.hp > f.hp_max * .6 else ("schwer verletzt" if f.hp > f.hp_max * .25 else "fast am Ende"))
	return "%s, %s (%s)" % [f.anzeigename(), f.daten.get("u", ""), z]

func klick(p: Vector2) -> void:
	if kampf.aktiv:
		kampf.klick(zelle_bei(p), schwebt); return
	if schwebt is Figur:
		var f: Figur = schwebt
		if f.tot: laufe_zu(nahe(f.zelle), func(): pluendern.emit(f.anzeigename(), f.beute, 0, ""))
		elif f.feindlich: kampf.beginne("")
		else: sprich_an(f)
	elif schwebt is String: benutze(schwebt)
	else:
		var z := zelle_bei(p)
		if not begehbar(z): z = freie_zelle(z, lotse.zelle)
		_unten.markiere(z); laufe_zu(z)

func sprich_an(f: Figur) -> void:
	if f.id in ["wachboje", "krabbe"]: hinweis.emit("Die Boje surrt freundlich. Mehr ist nicht drin."); return
	laufe_zu(nahe(f.zelle, 2.3), func():
		if f.tot or f.feindlich: return
		f.weg.clear(); lotse.blicke(f.zelle); f.blicke(lotse.zelle)
		var id := f.id
		if f.marke == "wache": id = "wache"
		if id in ["pirat", "messerfrau", "schuetze"] and id != "wache":
			if f.marke != "wache": hinweis.emit("»Red mit Rahel, nicht mit mir.«"); return
		if id == "wache" and Spiel.f("riff_frei"): hinweis.emit("»Rahel sitzt am Feuer.«"); return
		rede.emit(id, f))

func benutze(m: String) -> void:
	laufe_zu(nahe(marken[m], 2.0), func(): _benutzt(m))

func _benutzt(m: String) -> void:
	lotse.blicke(marken[m])
	var k := ort + "/" + m
	if Daten.KISTEN.has(k): _kiste(k); return
	match m:
		"exit": ausgang.emit()
		"leck":
			if Spiel.quest("wasserdieb") == 1:
				Spiel.setze_quest("wasserdieb", 2); Spiel.gib_xp(30)
				hinweis.emit("Kleine Stiefelabdrücke, daneben eine breite Schleifspur. Sie führen zu den Marktständen.")
			else: hinweis.emit("Der Boden hinter dem Kessel ist feucht. Jemand hat hier Wasser verschüttet.")
		"rumpf": hinweis.emit("Frischer Teer glänzt in jeder Naht. Die Henrike ist dicht." if Spiel.f("rumpf_dicht") else "Rost, so groß wie Türen. Dahinter solider Stahl. Onno müsste wissen, ob da noch etwas zu retten ist.")
		"grab": hinweis.emit("»Jan Lührs. Er konnte nicht warten.« Jemand hat frische Korallen hingelegt.")
		"kaefig": 
			for f in figuren:
				if f.id == "ida": rede.emit("ida", f); return
			hinweis.emit("Der Käfig ist leer. Im Staub liegt ein verbogener Löffel.")
		"pult": rede.emit("pult", null)
		"tuer": hinweis.emit("Hinter der Tür brummt es tief. An der Wand neun Namen, acht davon durchgestrichen.")
		"schott": hinweis.emit("Hinter dem Rohr hörst du etwas, das du noch nie gehört hast. Es klingt wie Atmen.")

func _kiste(k: String) -> void:
	var d: Dictionary = Daten.KISTEN[k]
	if Spiel.kisten.get(k, false): hinweis.emit("Leer."); return
	if d.has("schloss") and Spiel.fert("mechanik") < int(d.schloss):
		Ton.fx("fehler"); hinweis.emit("Verschlossen. Mechanik %d nötig, du hast %d." % [d.schloss, Spiel.fert("mechanik")]); return
	if d.get("diebstahl", false) and ort == "riff" and not Spiel.f("rahel_freund") and not Spiel.f("riff_feind"):
		for f in figuren:
			if f.id in ["pirat", "messerfrau", "schuetze", "rahel"] and not f.tot and abstand(f.zelle, lotse.zelle) < sichtweite() * .8 and sicht(f.zelle, lotse.zelle):
				hinweis.emit("»Finger weg!« Du wurdest beim Stehlen erwischt."); kampf.beginne("raeuber"); return
	if d.has("schloss"): Spiel.gib_xp(35)
	Ton.fx("kiste")
	pluendern.emit(d.n, d.drin.duplicate(true), int(d.get("geld", 0)), k)

func schwebetext(p: Vector2, t: String, c: Color, gr := 30) -> void:
	var l := Stil.text(t, gr, c, Stil.eng_fett)
	l.add_theme_color_override("font_outline_color", Color(Stil.TINTE, .95)); l.add_theme_constant_override("outline_size", 9)
	_oben.add_child(l); l.position = p + Vector2(-l.get_minimum_size().x / 2, -182); l.z_index = 50
	var tw := l.create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y - 46, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, .5).set_delay(.7)
	tw.chain().tween_callback(l.queue_free)

func geschoss(a: Vector2, b: Vector2, art: String) -> void:
	var l := Line2D.new(); l.width = 4 if art != "leucht" else 8; l.z_index = 40
	l.default_color = {"leucht": Color(1, .6, .3), "boje": Stil.WASSER, "harpune": Color("e6ddcc")}.get(art, Color("d8dad6"))
	var v := (b - a).normalized() * (46 if art == "harpune" else 20)
	l.points = [Vector2.ZERO, v]; _oben.add_child(l); l.position = a
	var tw := l.create_tween(); tw.tween_property(l, "position", b - v, clampf(a.distance_to(b) / 2300.0, .05, .4))
	await tw.finished
	l.queue_free()
