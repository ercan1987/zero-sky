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
	"alex": {"hatice": "hatice", "zange": "zange", "linh": "linh", "kira": "kira", "milo": "milo", "bolle": "bolle", "stulle": "stulle", "krause": "krause", "frau1": "frau", "frau2": "frau", "mann1": "mann", "mann2": "mann"},
	"quadriga": {"krabbe1": "krabbe", "krabbe2": "krabbe", "krabbe3": "krabbe", "krabbe4": "krabbe"},
	"kuppel": {"edda": "edda", "gaertner1": "gaertner", "gaertner2": "gaertner", "drohne1": "drohne", "drohne2": "drohne", "drohne3": "drohne"},
	"oberbaum": {"wache": "hai", "hai1": "hai", "haifrau": "haiklinge", "schuetze1": "schuetze", "vesna": "vesna", "juno": "juno"},
	"teufelsberg": {"drohne1": "drohne", "drohne2": "drohne", "drohne3": "drohne", "horcher": "horcher"},
}
const DINGE := {
	"alex": {"leck": "Klemmen am Generator", "kugel": "Fernsehturmkugel", "exit": "Dein Boot"},
	"quadriga": {"grab": "Grab unter dem Kabelrest", "quadriga": "Die Quadriga", "exit": "Dein Boot"},
	"kuppel": {"beet": "Beete unter der Kuppel", "regler": "Laderegler", "exit": "Dein Boot"},
	"oberbaum": {"kaefig": "Käfig", "exit": "Dein Boot"},
	"teufelsberg": {"pult": "Steuerpult", "tuer": "Tür von Station 9", "mast": "Antennenschüssel", "exit": "Dein Boot"},
}
const HAIE := ["hai", "haiklinge", "schuetze", "vesna"]

var ort := ""
var tiefe: Texture2D
var raster := PackedByteArray()
var licht := PackedByteArray()
var marken := {}
var figuren: Array[Figur] = []
var strippe: Figur
var kira: Figur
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
	m.set_shader_parameter("nebel", .30)
	bild.material = m
	astar.region = Rect2i(0, 0, N, N); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for j in N: for i in N:
		var v := raster[j * N + i]
		if v == 1 or v == 3 or v == 4: astar.set_point_solid(Vector2i(i, j))
		elif v == 2: astar.set_point_weight_scale(Vector2i(i, j), 1.6)
	for k in sz.get_node("Marken").get_children(): marken[str(k.name)] = zelle_bei(k.position)
	_unten = Bodenzeichner.new(); _unten.karte = self; add_child(_unten)
	var asche := Asche.new(); add_child(asche)
	_ebene.y_sort_enabled = true; add_child(_ebene)
	add_child(_oben)
	kampf = Kampf.new(); kampf.karte = self; add_child(kampf)
	add_child(kamera); kamera.make_current(); kamera.position_smoothing_enabled = true; kamera.position_smoothing_speed = 7
	_bevoelkere(start)
	kamera.position = _begrenzt(strippe.position); kamera.reset_smoothing()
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
	c = c * 1.1
	return Color(c.r + (licht[i + 1] * 1.6 + l) * .0011, c.g + (licht[i + 2] * 1.6 + l) * .0011, c.b + (licht[i + 3] * 1.6 + l) * .0011)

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
	strippe = Figur.new(); strippe.ist_strippe = true
	var sz := freie_zelle(start if start.x >= 0 else marken["start"])
	strippe.setup(self, "strippe", sz); _ebene.add_child(strippe); figuren.append(strippe)
	strippe.schritt.connect(_nach_schritt)
	kleide_an()
	var tote: Array = Spiel.tote.get(ort, [])
	for m in BESETZUNG[ort]:
		var id: String = BESETZUNG[ort][m]
		if m in tote: continue
		if id == "kira" and Spiel.f("begleiter"): continue
		if id == "juno" and Spiel.f("juno_heim"): continue
		var f := _neu(id, freie_zelle(marken[m]), m)
		f.richtung = randi() % 8 if id in ["krabbe", "frau", "mann"] else 1
	if ort == "alex" and Spiel.f("juno_heim"): _neu("juno", freie_zelle(marken["kira"] + Vector2i(2, 1)), "juno")
	if Spiel.f("begleiter"): hole_kira()
	aktualisiere_feinde()

func hole_kira() -> void:
	for f in figuren:
		if f.id == "kira": kira = f
	if kira == null: kira = _neu("kira", freie_zelle(strippe.zelle + Vector2i(1, 1)), "kira")
	kira.ist_begleiter = true; kira.hp = Spiel.kira_hp; kira._aktualisiere()

func entlasse_kira() -> void:
	if kira == null: return
	kira.ist_begleiter = false
	if ort != "alex":
		figuren.erase(kira); kira.queue_free()
	kira = null

func aktualisiere_feinde() -> void:
	for f in figuren:
		if f.tot: continue
		if f.id == "krabbe": f.feindlich = true
		elif f.id == "drohne":
			f.feindlich = not (Spiel.f("losung") or Spiel.f("drohnen_aus")) if ort == "teufelsberg" else Spiel.quest("kuppel") == 1
			if Spiel.f("drohnen_aus" if ort == "teufelsberg" else "kuppel_aus"): f.aus = true
		elif f.id in HAIE: f.feindlich = Spiel.f("bruecke_feind")

func kleide_an() -> void:
	strippe.setze_bild("strippe_%d" % int(Daten.GEGENSTAENDE[Spiel.waffe].spr))

func entferne(marke: String) -> void:
	for f in figuren:
		if f.marke == marke or f.id == marke:
			figuren.erase(f); f.queue_free(); return

func ausblenden() -> void:
	gesperrt = true; strippe.halt()

# --- Erkundung ---------------------------------------------------------------------
func _process(dt: float) -> void:
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if not gesperrt and v != Vector2.ZERO:
		_folge = false; kamera.position = _begrenzt(kamera.position + v * 900 * dt)
	if strippe and strippe.laeuft() and _folge: kamera.position = _begrenzt(strippe.position)
	if kampf.aktiv or strippe == null: return
	strippe.geschw = 2.6 if Spiel.schleicht else 4.6
	if kira and not kira.tot and not kira.laeuft() and abstand(kira.zelle, strippe.zelle) > 3.2:
		var z := freie_zelle(strippe.zelle, kira.zelle)
		var p := astar.get_id_path(kira.zelle, z)
		if p.size() > 1: p.pop_front(); kira.geschw = 4.9; kira.gehe(p)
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
		if f.feindlich and not f.tot and abstand(f.zelle, strippe.zelle) < sichtweite() * (.55 if ort == "kuppel" else 1.0) and sicht(f.zelle, strippe.zelle):
			strippe.halt(); hinweis.emit("%s hat dich bemerkt!" % f.anzeigename()); kampf.beginne(""); return
	if ort == "oberbaum" and not Spiel.f("bruecke_frei") and not Spiel.f("bruecke_feind") and not Spiel.f("vesna_freund"):
		for f in figuren:
			if f.tot or not f.id in HAIE: continue
			var d := abstand(f.zelle, strippe.zelle)
			if f.marke == "wache":
				if d < 5.5 * sichtweite() / 10.0 and not Spiel.f("wache_gesprochen"):
					strippe.halt(); f.blicke(strippe.zelle); rede.emit("wache", f); return
			elif d < sichtweite() * .75 and sicht(f.zelle, strippe.zelle):
				strippe.halt(); hinweis.emit("Ein Fremder auf der Brücke! Die Spreehaie greifen an."); kampf.beginne("haie"); return

func laufe_zu(z: Vector2i, danach := Callable()) -> void:
	_folge = true; _ziel = danach
	if z == strippe.zelle:
		if danach.is_valid(): danach.call()
		return
	var p := astar.get_id_path(strippe.zelle, z)
	if p.is_empty():
		hinweis.emit("Dort kommst du nicht hin."); return
	p.pop_front()
	if strippe.angekommen.is_connected(_da): strippe.angekommen.disconnect(_da)
	strippe.angekommen.connect(_da, CONNECT_ONE_SHOT)
	strippe.gehe(p)

func _da() -> void:
	var z := _ziel; _ziel = Callable()
	if z.is_valid() and not kampf.aktiv: z.call()

func nahe(z: Vector2i, reich := 1.6) -> Vector2i:
	if abstand(strippe.zelle, z) <= reich: return strippe.zelle
	return freie_zelle(z, strippe.zelle)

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
		if f == strippe or not f.visible: continue
		if f.tot and f.beute.is_empty(): continue
		if f.getroffen_von_maus(p) and (best == null or (best.tot and not f.tot) or (f.position.y > best.position.y and f.tot == best.tot)): best = f
	if best: return best
	if not kampf.aktiv:
		for m in alle_dinge():
			if marken.has(m) and mitte(marken[m]).distance_to(p + Vector2(0, 14)) < 58: return m
	return null

func _unhandled_input(e: InputEvent) -> void:
	if gesperrt or strippe == null: return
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
		if not begehbar(z): z = freie_zelle(z, strippe.zelle)
		_unten.markiere(z); laufe_zu(z)

func sprich_an(f: Figur) -> void:
	if f.id in ["drohne", "krabbe"]: hinweis.emit("Die Drohne ist dunkel." if f.aus else "Die Drohne mustert dich und verliert das Interesse."); return
	laufe_zu(nahe(f.zelle, 2.3), func():
		if f.tot or f.feindlich: return
		f.weg.clear(); strippe.blicke(f.zelle); f.blicke(strippe.zelle)
		var id := f.id
		if f.marke == "wache": id = "wache"
		if id in ["hai", "haiklinge", "schuetze"]: hinweis.emit("»Red mit Vesna, nicht mit mir.«"); return
		if id == "wache" and Spiel.f("bruecke_frei"): hinweis.emit("»Vesna sitzt unten am Feuer.«"); return
		rede.emit(id, f))

func benutze(m: String) -> void:
	laufe_zu(nahe(marken[m], 2.0), func(): _benutzt(m))

func _benutzt(m: String) -> void:
	strippe.blicke(marken[m])
	var k := ort + "/" + m
	if Daten.KISTEN.has(k): _kiste(k); return
	match m:
		"exit": ausgang.emit()
		"leck":
			if Spiel.quest("stromdieb") == 1:
				Spiel.setze_quest("stromdieb", 2); Spiel.gib_xp(30)
				hinweis.emit("Ein dünnes Kabel, sauber angeklemmt, in Kniehöhe. So tief arbeitet nur jemand, der noch klein ist.")
			else: hinweis.emit("Dicke Kabel, dünne Kabel, Klebeband. Stulle nennt das ein System.")
		"kugel": hinweis.emit("Zweihundert Meter hoch hing sie einmal. Über den Fenstern spannt sich jetzt Zanges Spiegeldach." if Spiel.f("dach_dicht") else "Die Kugel des Fernsehturms. Beim Einschlag ist sie heruntergefallen und einfach liegen geblieben.")
		"grab": hinweis.emit("»Jan Nowak. Er konnte nicht warten.« Jemand hat eine kleine Lampe hingestellt.")
		"quadriga": hinweis.emit("Vier Pferde bis zu den Knien in der Zeit. Darunter liegt das ganze Brandenburger Tor im Wasser.")
		"beet": hinweis.emit("Tomaten, Bohnen, Radieschen, Sonnenblumen. Es riecht nach etwas, wofür du kein Wort hast.")
		"kaefig":
			for f in figuren:
				if f.id == "juno": rede.emit("juno", f); return
			hinweis.emit("Der Käfig ist leer. Am Boden liegt eine verbogene Gabel.")
		"pult": rede.emit("pult", null)
		"regler":
			if Spiel.quest("kuppel") == 1: rede.emit("regler", null)
			else: hinweis.emit("Der Laderegler der Kuppel. Er summt zufrieden.")
		"tuer": hinweis.emit("Hinter der Tür brummt es tief. An der Wand neun Namen, acht davon durchgestrichen.")
		"mast": hinweis.emit("Die Schüssel zeigt senkrecht nach oben. Sie hört nicht zu. Sie sendet.")

func _kiste(k: String) -> void:
	var d: Dictionary = Daten.KISTEN[k]
	if Spiel.kisten.get(k, false): hinweis.emit("Leer."); return
	if d.has("schloss") and maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) < int(d.schloss):
		Ton.fx("fehler"); hinweis.emit("Verschlossen. Technik oder Hacken %d nötig, du hast %d." % [d.schloss, maxi(Spiel.fert("mechanik"), Spiel.fert("hacken"))]); return
	if d.get("diebstahl", false) and ort == "oberbaum" and not Spiel.f("vesna_freund") and not Spiel.f("bruecke_feind"):
		for f in figuren:
			if f.id in HAIE and not f.tot and abstand(f.zelle, strippe.zelle) < sichtweite() * .8 and sicht(f.zelle, strippe.zelle):
				hinweis.emit("»Finger weg!« Du wurdest beim Stehlen erwischt."); kampf.beginne("haie"); return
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

func datenstrahl(a: Vector2, b: Vector2) -> void:
	for i in 3:
		var l := Line2D.new(); l.width = 3 - i * .7; l.default_color = [Stil.WASSER, Stil.KORALLE, Stil.SALZ][i]; l.z_index = 40
		for k in 15:
			var t := k / 14.0
			l.add_point(a.lerp(b, t) + (Vector2(randf_range(-14, 14), randf_range(-14, 14)) if k > 0 and k < 14 else Vector2.ZERO))
		_oben.add_child(l); var tw := l.create_tween(); tw.tween_interval(.12 + i * .08); tw.tween_property(l, "modulate:a", 0.0, .3); tw.tween_callback(l.queue_free)

func geschoss(a: Vector2, b: Vector2, art: String) -> void:
	var l := Line2D.new(); l.width = 4 if art != "leucht" else 8; l.z_index = 40
	l.default_color = {"leucht": Color(1, .55, .2), "boje": Stil.WASSER, "harpune": Stil.WASSER}.get(art, Color("d8dad6"))
	var v := (b - a).normalized() * (46 if art == "harpune" else 20)
	l.points = [Vector2.ZERO, v]; _oben.add_child(l); l.position = a
	var tw := l.create_tween(); tw.tween_property(l, "position", b - v, clampf(a.distance_to(b) / 2300.0, .05, .4))
	await tw.finished
	l.queue_free()
