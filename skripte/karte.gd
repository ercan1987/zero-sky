class_name Karte extends Node2D
## Ein Schauplatz: Hintergrund, Raster, Figuren, Eingabe und Erkundung.
## Marken (Figuren, Kisten, Ausgang) liegen als Marker2D in szenen/karten/<ort>.tscn und lassen sich im Editor verschieben.

signal rede(id: String, figur: Figur)
signal pluendern(titel: String, beute: Array, geld: int, schluessel: String)
signal ausgang
signal durchgang(ziel: String)
signal hinweis(text: String)
## Ein Moebel steht offen: Titel, Inhalt (wird leer, wenn man nimmt), das Moebel, wem es gehoert, ob es ein Versteck ist
signal pluendern_m(titel: String, beute: Array, m: Dictionary, wem: Figur, versteck: bool)
signal ende(art: String)
signal verloren
signal zielwechsel
signal betreten(haus: String)
## Rechtsklick auf etwas: Figur, Ding (Name), Fund oder null fuer das Feld
signal blick(was: Variant, zelle: Vector2i)
signal blick_zu

## Masse der Karte. Die kleinen Karten sind 88 x 88 Felder gross, die Staedte 236 x 236
var N := 88
var OFF := 44
var BREITE := 3200.0
var HOEHE := 2000.0
## Grosse Stadt aus Kacheln mit begehbaren Haeusern, sonst null
var stadt: Stadtbild

static var BESETZUNG := {
	"alex": {"hatice": "hatice", "zange": "zange", "linh": "linh", "kira": "kira", "milo": "milo", "bolle": "bolle", "stulle": "stulle", "krause": "krause", "frau1": "frau", "frau2": "frau", "mann1": "mann", "mann2": "mann"},
	"quadriga": {"krabbe1": "krabbe", "krabbe2": "krabbe", "krabbe3": "krabbe", "krabbe4": "krabbe"},
	"kuppel": {"edda": "edda", "gaertner1": "gaertner", "gaertner2": "gaertner", "drohne1": "drohne", "drohne2": "drohne", "drohne3": "drohne"},
	"oberbaum": {"wache": "hai", "hai1": "hai", "haifrau": "haiklinge", "schuetze1": "schuetze", "vesna": "vesna", "juno": "juno"},
	"teufelsberg": {"drohne1": "drohne", "drohne2": "drohne", "drohne3": "drohne", "horcher": "horcher"},
}
static var DINGE := {
	"alex": {"leck": "Klemmen am Generator", "kugel": "Eingang zur Kugel", "exit": "Dein Boot"},
	"quadriga": {"grab": "Grab mit Lampe", "quadriga": "Die Quadriga", "exit": "Dein Boot"},
	"kuppel": {"beet": "Hochbeete", "regler": "Laderegler", "exit": "Dein Boot"},
	"oberbaum": {"kaefig": "Käfig", "exit": "Dein Boot"},
	"teufelsberg": {"pult": "Steuerpult", "tuer": "Tür von Station 9", "mast": "Antennenschüssel", "exit": "Dein Boot"},
}
## Die Staedte der Welt dazunehmen (einmal beim Start)
static func nimm_staedte() -> void:
	DINGE["alex"].merge(Alexander.DINGE); BESETZUNG["alex"].merge(Alexander.LEUTE)
	DINGE["see"] = {"exit": "Der Kormoran"}; BESETZUNG["see"] = {}; DINGE["hausstille"] = Haus.DINGE; BESETZUNG["hausstille"] = Haus.LEUTE
	for o in Daten.STAEDTE:
		var c: Dictionary = Daten.STAEDTE[o]; BESETZUNG[o] = c.BESETZUNG
		DINGE[o] = c.DINGE.merged({"station": "Pult von Station %d" % c.STADT.nr, "exit": "Der Kormoran"})
		for v in c.get("VIERTEL", {}): BESETZUNG[v] = c.VIERTEL[v].BESETZUNG; DINGE[v] = c.VIERTEL[v].DINGE

const HAIE := ["hai", "haiklinge", "schuetze", "vesna"]

var ort := ""
## Stadt, zu der diese Karte gehoert (gleich ort, wenn sie kein Viertel ist)
var heim := ""
var tiefe: Texture2D
var raster := PackedByteArray()
var licht := PackedByteArray()
var marken := {}
var figuren: Array[Figur] = []
var strippe: Figur
var gefolge: Array[Figur] = []
## Kira, falls sie mitgeht
var kira: Figur:
	get:
		for b in gefolge: if b.id == "kira": return b
		return null
var faesser: Array[Figur] = []
var pfuetzen := {}             # nasse Felder in den grossen Staedten: Strom laeuft hindurch, Feuer geht aus, aber sie bremsen nicht
var astar := AStarGrid2D.new()
var kamera := Camera2D.new()
var kampf: Kampf
var gesperrt := false
var _ebene := Node2D.new()
var _liegend := Node2D.new()   # Tote: ueber dem Boden, unter allen, die stehen
var blut := Blut.new()
var _unten: Bodenzeichner
var _oben := Node2D.new()
var _ziel: Callable
var _sonne := Color.WHITE
var _schatten := Color.GRAY
var _folge := true
var _wander := 3.0
var schwebt: Variant = null
var zeige_alles := false
var dinge := {}
var funde: Array[Fund] = []
var moebel := Moebel.new()
## Zielmodus: der naechste Klick auf eine Person ist ein Angriff
var zielen := false:
	set(v):
		if v == zielen: return
		zielen = v; Input.set_default_cursor_shape(Input.CURSOR_CROSS if v else Input.CURSOR_ARROW)
		if schwebt is Figur and is_instance_valid(schwebt): _saum(schwebt)
		zielwechsel.emit()
var _jagd: Figur
var _bild: ShaderMaterial
var _truemmer: Truemmer
var _asche: Asche
var _geister: Array[Figur] = []
var _dt := 0.0
## Beim Ansehen darf man auch auf jemanden schauen, der im Haus steht
var _reinschauen: Figur

func lade(o: String, start := Vector2i(-1, -1), tor := "") -> void:
	ort = o; heim = Daten.heimat(o)
	var info: Dictionary = Daten.ORTE[o]
	_sonne = info.sonne; _schatten = info.schatten
	var stand := (1.0 if Spiel.f(heim + "_offen") else (-1.0 if Spiel.f(heim + "_zu") else 0.0)) if Spiel.kapitel == 2 else 0.0
	_sonne *= 1.0 + stand * .10; _schatten *= 1.0 + stand * .12
	var dt: Texture2D; var db: Image; var dd: Dictionary
	if Stadtbild.da(o):
		stadt = Stadtbild.new(); add_child(stadt); stadt.lade(o); _bild = stadt.mat
		N = stadt.kopf.n; OFF = stadt.kopf.off; BREITE = stadt.masse.x; HOEHE = stadt.masse.y
		raster = stadt.raster(); licht = stadt.licht(); dd = stadt.kopf.dinge; db = stadt.atlas(); dt = ImageTexture.create_from_image(db)
		_lies_pfuetzen()
		for k: String in stadt.kopf.marken: marken[k] = Vector2i(int(stadt.kopf.marken[k][0]), int(stadt.kopf.marken[k][1]))
		var mehr: Dictionary = Daten.gross(o).MARKEN
		for k: String in mehr: marken[k] = Vector2i(mehr[k][0] + OFF, mehr[k][1] + OFF)
	else:
		tiefe = load(Daten.bild("res://karten/%s_tiefe" % o))
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://karten/%s.json" % o)); dd = d.dinge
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
		bild.material = m; _bild = m
		for k in sz.get_node("Marken").get_children(): marken[str(k.name)] = zelle_bei(k.position)
		dt = load(Daten.bild("res://karten/%s_dinge" % o)); db = dt.get_image()
		if db.is_compressed(): db.decompress()
	if Crew.PLATZ.has(o) and marken.has(Crew.PLATZ[o][1]): marken["crew_" + Crew.PLATZ[o][0]] = _gut_zu_sehen(marken[Crew.PLATZ[o][1]] + Crew.PLATZ[o][2], marken[Crew.PLATZ[o][1]])
	if o == "alex": marken["anselm"] = marken["krause"] + Vector2i(5, 4)
	astar.region = Rect2i(0, 0, N, N); astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE; astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for j in N: for i in N:
		var v := raster[j * N + i]
		if v == 1 or v == 3 or v == 4: astar.set_point_solid(Vector2i(i, j))
		elif v == 2: astar.set_point_weight_scale(Vector2i(i, j), 1.6)
	for k: String in dd:
		var g := Ding.new(); g.setup(k, dd[k], dt, db); g.kiste = Daten.KISTEN.has(o + "/" + k); dinge[k] = g; add_child(g)
	moebel.lade(self); add_child(moebel)
	_raeume_dinge()
	add_child(blut); blut.bereite(self); _liegend.y_sort_enabled = true; add_child(_liegend)
	_unten = Bodenzeichner.new(); _unten.karte = self; add_child(_unten)
	_asche = Asche.new(); add_child(_asche)
	_truemmer = Truemmer.new(); _truemmer.menge = .5 if stand > 0 else 0.0; add_child(_truemmer); _setze_himmel(stand)
	_ebene.y_sort_enabled = true; add_child(_ebene)
	add_child(_oben)
	var fl := Flammen.new(); fl.karte = self; add_child(fl); var ra := Rauch.new(); ra.karte = self; add_child(ra)
	kampf = Kampf.new(); kampf.karte = self; add_child(kampf)
	add_child(kamera); kamera.make_current(); kamera.position_smoothing_enabled = true; kamera.position_smoothing_speed = 7
	_bevoelkere(marken[tor] if marken.has(tor) else start)
	moebel.richte_ein()
	for e in Ausbau.streue(self): var fu := Fund.neu(self, e); funde.append(fu); _liegend.add_child(fu)
	kamera.position = _begrenzt(strippe.position); kamera.reset_smoothing()
	if stadt: _haus_wechsel(); stadt.sofort(kamera.position); _verberge(true)
	Ton.musik(info.musik); Ton.klang(heim); Ton.drinnen(_drin > 0)

## -1 = Schirm haelt (dunkler, dichter), 0 = unentschieden, 1 = losgelassen (heller, Truemmer fallen, aber keine Sonne)
func _setze_himmel(s: float) -> void:
	_bild.set_shader_parameter("nebel", .30 - s * (.16 if s > 0 else .22)); _bild.set_shader_parameter("stand", s)

## Der Hebel faellt: Man sieht es sofort
func himmel(art: String) -> void:
	var z := 1.0 if art == "offen" else -1.0
	var t := create_tween(); t.tween_method(_setze_himmel, 0.0, z, 5.0).set_trans(Tween.TRANS_SINE)
	if z > 0:
		_truemmer.menge = 7.0; create_tween().tween_property(_truemmer, "menge", .5, 14.0).set_delay(4)
		for i in 10: get_tree().create_timer(.4 + i * .35).timeout.connect(func(): if is_instance_valid(kamera): kamera.offset = Vector2(randf_range(-5, 5), randf_range(-4, 4)) if i < 9 else Vector2.ZERO)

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

## Steht hier Wasser, durch das Strom laeuft?
func nass(z: Vector2i) -> bool: return wert(z) == 2 or pfuetzen.has(z)

## Die Pfuetzen, die der Stadtrenderer gemalt hat (werkzeuge/stadt/nass.py), je Feld ein Bit
func _lies_pfuetzen() -> void:
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://karten/pfuetzen.json")); if not alle.has(ort) or int(alle.n) != N: return
	var b := Marshalls.base64_to_raw(alle[ort]).decompress((N * N + 7) / 8, FileAccess.COMPRESSION_DEFLATE)
	for i in N * N: if b[i >> 3] & (1 << (i & 7)) and raster[i] == 0 and stadt.hz[i] == 0: pfuetzen[Vector2i(i % N, i / N)] = true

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
			if von.x >= 0 and von != z and not erreichbar(von, z): continue
			if d < bd: bd = d; best = z
		if bd < 1e8: return best
	return best

## In den grossen Staedten waere eine Wegsuche je Feld zu langsam: dort sind die zusammenhaengenden Flaechen vorberechnet
func erreichbar(a: Vector2i, b: Vector2i) -> bool:
	if stadt: return stadt.insel[a.y * N + a.x] == stadt.insel[b.y * N + b.x] and stadt.insel[a.y * N + a.x] > 0
	return not astar.get_id_path(a, b).is_empty()

## Nummer des Hauses, in dem ein Feld liegt, 0 = draussen
func haus_bei(z: Vector2i) -> int:
	return stadt.hz[z.y * N + z.x] if stadt and z.x >= 0 and z.y >= 0 and z.x < N and z.y < N else 0

func haus_offen(h: int) -> bool: return stadt == null or stadt.offen(h)

## Spielfigur und Begleiter an eine Marke stellen
func setze_ab(m: String) -> void:
	strippe.weg.clear(); _ziel = Callable(); _jagd = null; strippe.zelle = freie_zelle(marken[m]); strippe.position = mitte(strippe.zelle); strippe.spiele(0); strippe._aktualisiere()
	for b in gefolge: b.weg.clear(); b.zelle = freie_zelle(strippe.zelle + Vector2i(1, 1), strippe.zelle); b.position = mitte(b.zelle); b.spiele(0); b._aktualisiere()
	_folge = true; kamera.position = _begrenzt(strippe.position); kamera.reset_smoothing()
	if stadt: _haus_wechsel(); stadt.sofort(kamera.position, kamera.zoom.x); _verberge(true)

## Offene Plaetze gelten als bekannt, sobald man dort war
func setze_kamera() -> void: _folge = true; kamera.position = _begrenzt(strippe.position); kamera.reset_smoothing()

func _merke_platz() -> void:
	var pl: Dictionary = Ortsplan.PLAETZE.get(ort, {})
	for n in pl: if abstand(marken[pl[n]], strippe.zelle) < 9: Spiel.flaggen["war_%s_%s" % [ort, n]] = true

## Naechstes Feld, das nicht hinter einem Haus liegt und zum selben Raum gehoert
func _gut_zu_sehen(z: Vector2i, bei: Vector2i) -> Vector2i:
	if stadt == null: return z
	var best := z; var bd := 99.0
	for j in range(-6, 7): for i in range(-6, 7):
		var q := z + Vector2i(i, j); var n := q.y * N + q.x; var d := Vector2(i, j).length()
		if d < bd and begehbar(q) and stadt.deck[n] == 0 and haus_bei(q) == haus_bei(bei) and erreichbar(q, bei) and Vector2(q - bei).length() > 1.5: bd = d; best = q
	return best

var _drin := 0
func _haus_wechsel() -> void:
	var h := haus_bei(strippe.zelle)
	if h == _drin: return
	_drin = h; stadt.betrete(h); betreten.emit(stadt.hausname(h)); Ton.drinnen(h > 0)

## Leute und Dinge in geschlossenen Haeusern sieht man nicht
func _verberge(gleich := false) -> void:
	for f in figuren:
		f.verborgen = not haus_offen(haus_bei(f.zelle)) and f != strippe and not kampf.kaempft(f) and f != _reinschauen
		if gleich and f.verborgen: f.modulate.a = 0.0
	for f in funde: f.verborgen = not haus_offen(f.haus)
	for m: String in dinge: dinge[m].verborgen = not haus_offen(dinge[m].haus) or (dinge[m].versteckt and abstand(strippe.zelle, marken[m]) > 7)

## Im Kampf bleibt das Haus offen, in dem gerade gekaempft wird: erst das dessen, der am Zug ist, sonst das des naechsten Gegners
func _kampfhaus() -> int:
	if not kampf.aktiv: return 0
	if is_instance_valid(kampf.am_zug) and kampf.am_zug != strippe and not kampf.am_zug.tot: return haus_bei(kampf.am_zug.zelle)
	if schwebt is Figur and is_instance_valid(schwebt) and kampf.kaempft(schwebt): return haus_bei(schwebt.zelle)
	var h := 0; var bd := 1e9
	for f in kampf.reihe:
		if not kampf.kaempft(f) or not f.feindlich: continue
		var d := abstand(f.zelle, strippe.zelle); var i := haus_bei(f.zelle)
		if i > 0 and i != _drin and d < bd: bd = d; h = i
	return h

## Liegt ein Punkt der Karte gerade im Bild?
func im_bild(p: Vector2, rand := 0.0) -> bool:
	return Rect2(Vector2.ZERO, get_viewport_rect().size).grow(rand).has_point(get_viewport().get_canvas_transform() * p)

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
	var sz := freie_zelle(start if start.x >= 0 else marken["absturz" if ort == "alex" and Spiel.kapitel == 1 and not Spiel.f("alex_willkommen") else "start"])
	strippe.setup(self, "strippe", sz); _ebene.add_child(strippe); figuren.append(strippe)
	strippe.schritt.connect(_nach_schritt)
	kleide_an(); _beruhigt()
	var tote: Array = Spiel.tote.get(ort, [])
	if ort == "see": BESETZUNG["see"] = Reise.BESATZUNG.get(Spiel.see, Spree.BESATZUNG.get(Spiel.see, {}))
	var leute: Dictionary = BESETZUNG[ort].duplicate(); var gaeste: Dictionary = Daten.GAST.get(ort, {})
	for m in gaeste: if Spiel.pruefe(gaeste[m][1]): leute[m] = gaeste[m][0]
	for m in leute:
		var id: String = leute[m]
		if m in tote and not (gaeste.has(m) and gaeste[m][0] == id): continue
		if Daten.FORT.has(ort + "/" + id) and Spiel.pruefe(Daten.FORT[ort + "/" + id]): continue
		if Daten.FORT.has(ort + "/" + m) and Spiel.pruefe(Daten.FORT[ort + "/" + m]) and not gaeste.get(m, [""])[0] == id: continue
		if id in Spiel.team: continue
		if id == "juno" and Spiel.f("juno_heim"): continue
		if Spiel.f(id + "_tot"): continue
		var zu: Array = Daten.stadt(ort).get("UMZUG", {}).get(id, [])
		var wo: String = zu[1] if not zu.is_empty() and Spiel.pruefe(zu[0]) else m
		if not marken.has(wo): push_warning("Marke %s fehlt in %s fuer %s" % [wo, ort, id]); continue
		var platz: Vector2i = marken[wo]
		var f := _neu(id, freie_zelle(platz) if id == "juno" else freie_zelle(platz, strippe.zelle), m)
		f.richtung = randi() % 8 if id in ["krabbe", "frau", "mann"] or f.daten.get("bummelt", false) else 1
	if ort == "alex" and Spiel.f("juno_heim"): _neu("juno", freie_zelle(marken["kira"] + Vector2i(2, 1)), "juno")
	for b in Spiel.team: hole_begleiter(b)
	if not "kira" in Spiel.team and Spiel.kapitel == 2 and not Spiel.f("kira_tot") and not Spiel.f("kira_feind") and marken.has("exit"): _neu("kira", freie_zelle(marken["exit"]), "kira")
	_verteile_rollen(); _stelle_faesser(); _lege_tote_hin()
	if Spiel.neben("traumauge"): _phantome()
	aktualisiere_feinde()

## Wer hier gestorben ist, liegt noch da, wenn man wiederkommt
const LIEGEN := 24
func _lege_tote_hin() -> void:
	for t: Dictionary in Spiel.leichen.get(ort, []):
		if not Daten.FIGUREN.has(t.i): continue
		var f := Figur.new(); f.setup(self, t.i, Vector2i(int(t.z[0]), int(t.z[1])), t.m); f.tot = true; f.hp = 0
		f.daten = f.daten.duplicate(); f.daten.n = t.n; f.beute = t.b; f.position += Vector2(t.v[0], t.v[1]); f.richtung = int(t.r); f._verkohlt = t.get("f", false)
		for b in f.beute: b[1] = int(b[1])
		f.anim = int(t.a) if f._an.has(str(int(t.a))) else 4; f.zeit = 99; f._aktualisiere(); _liegend.add_child(f); figuren.append(f)
		var alt: float = (Spiel.stunden - float(t.t)) / 30.0; f._mat.set_shader_parameter("tot", clampf(.25 + alt, 0, 1)); blut.lache(f, float(t.g), clampf(.2 + alt, .2, 1))

## Jemand ist gefallen: hinlegen, Lache, merken
func lass_liegen(f: Figur, dauer: float, hart: bool) -> void:
	var gross := randf_range(1.05, 1.25) if hart else randf_range(.8, 1.0)
	if f.daten.has("fass") or f.daten.get("kind", false): return
	var a := Wesen.art(f.id); Ton.stimme(f, "tod"); Ton.spaeter(dauer * .52, "sturz_blech" if a in ["maschine", "falke"] else "sturz", f.position)
	if a == "mensch" and int(f.daten.get("wap", 0)) > 0 and f.daten.get("waffe", "faust") != "faust": Ton.spaeter(dauer * .62, "waffe_faellt", f.position)
	if a in ["maschine", "falke"]: blut.funken(f.position, 22)
	elif hart: Ton.spaeter(.06, "platsch", f.position)
	if f.ist_strippe or f.ist_begleiter or kampf.gruppe.begins_with("ring"): _leg_um(f, dauer, gross, null); return
	var e := {"i": f.id, "m": f.marke, "n": f.anzeigename(), "z": [f.zelle.x, f.zelle.y], "v": [0, 0], "r": f.richtung, "a": f.anim, "b": f.beute, "t": Spiel.stunden, "g": gross, "f": f._verkohlt}
	if not Spiel.leichen.has(ort): Spiel.leichen[ort] = []
	Spiel.leichen[ort].append(e); if Spiel.leichen[ort].size() > LIEGEN: Spiel.leichen[ort].pop_front()
	_leg_um(f, dauer, gross, e)

func _leg_um(f: Figur, dauer: float, gross: float, e: Variant) -> void:
	if not kampf.schnell: await get_tree().create_timer(dauer + .05).timeout
	if not is_instance_valid(f) or not f.tot or not f.is_inside_tree(): return
	if not f.ist_strippe: f.get_parent().remove_child(f); _liegend.add_child(f)
	if e is Dictionary: var v := f.position - mitte(f.zelle); e.v = [v.x, v.y]
	if not kampf.gruppe.begins_with("ring"): blut.lache(f, gross)
	var m := f._mat; create_tween().tween_method(func(w: float): m.set_shader_parameter("tot", w), 0.0, .22, 9.0)

func heb_auf(f: Figur) -> void:
	f._mat.set_shader_parameter("tot", 0.0)
	if f.get_parent() == _liegend: _liegend.remove_child(f); _ebene.add_child(f)

## Wer entwischt ist, loest sich nicht in Luft auf: Er rennt, bis er wirklich aus dem Bild ist. Wer nicht wegkommt, bleibt kauernd sitzen
var _fort: Array[Figur] = []
func lass_verschwinden(f: Figur) -> void:
	if kampf.schnell: f.visible = false; return
	if not f in _fort: _fort.append(f)
	_renn_weg(f)

func _renn_weg(f: Figur) -> void:
	var best := f.zelle; var bw := -1.0
	for i in 90:
		var z := f.zelle + Vector2i(randi_range(-30, 30), randi_range(-30, 30))
		if not begehbar(z) or figur_auf(z) != null: continue
		var w := abstand(z, strippe.zelle) + (30.0 if not im_bild(mitte(z), 80) else 0.0) - abstand(z, f.zelle) * .35
		if w > bw and (stadt == null or erreichbar(f.zelle, z)): bw = w; best = z
	var p := astar.get_id_path(f.zelle, best)
	if p.size() > 1: p.pop_front(); f.geschw = 9.0; f.gehe(p)

func _raeume_fluechtige() -> void:
	for f in _fort.duplicate():
		if not is_instance_valid(f) or f.tot or f.feindlich: _fort.erase(f); continue
		if not im_bild(f.position, 90) or (f.verborgen and f.modulate.a < .05): f.weg.clear(); f.visible = false; _fort.erase(f)
		elif not f.laeuft():
			if int(f.get_meta("versuche", 0)) > 6: # kein Ausweg: dann eben doch
				_fort.erase(f); f.remove_meta("versuche")
				if abstand(f.zelle, strippe.zelle) < 8 and sicht(f.zelle, strippe.zelle) and not kampf.aktiv and not gesperrt: f.angst = false; f.feindlich = true; sage(f, "Na gut! Dann eben so!"); kampf.beginne("", null)
				else: f.visible = false
				continue
			f.set_meta("versuche", int(f.get_meta("versuche", 0)) + 1); _renn_weg(f)

## Schritte: eigene deutlich, fremde nur in der Naehe
func schrittlaut(f: Figur) -> void:
	if f.verborgen or f.anim != 1: return
	var a := Wesen.art(f.id); var w := wert(f.zelle); var n := "schritt_" + ("wasser" if w == 2 else ("innen" if stadt and haus_bei(f.zelle) > 0 else "schutt"))
	if a in ["krabbe", "kaefer"]: n = "krabbeln"
	elif a == "maschine": n = "schritt_blech"
	elif a != "mensch": n = "pfoten" if w != 2 else n
	if f.ist_strippe: Ton.fx(n, -15.0 if not Spiel.schleicht else -27.0)
	elif abstand(f.zelle, strippe.zelle) < 13: Ton.fx(n, -20.0 if a != "maschine" else -14.0, 1.0, f.position)
	if f.hp < f.hp_max * .4 and not f.daten.get("kind", false) and randf() < .55: blut.tropfen(f.position, f.id)

## Traumauge: zwei Leute, die es nicht gibt. Kommt man naeher, sind sie weg
func _phantome() -> void:
	var l := figuren.filter(func(f): return f != strippe and not f.tot and f.daten.has("bild") and f.id != "krabbe" and f.id != "drohne")
	for i in 2:
		if l.is_empty(): return
		var z := strippe.zelle + Vector2i(randi_range(-16, 16), randi_range(-16, 16)); z = freie_zelle(z, strippe.zelle)
		if abstand(z, strippe.zelle) < 6: continue
		var f := Figur.new(); f.setup(self, l.pick_random().id, z, "_phantom"); f.phantom = true; f.modulate.a = .8; _ebene.add_child(f); _geister.append(f)

func _pruefe_phantome() -> void:
	for f: Figur in _geister:
		if abstand(f.zelle, strippe.zelle) < 4: _geister.erase(f); schwebetext(f.position, ["…", "War da nicht …", "Niemand."].pick_random(), Stil.GRAU, 24); var t := f.create_tween(); t.tween_property(f, "modulate:a", 0.0, .35); t.tween_callback(f.queue_free); return

## Jede Bande hat ihre Leute fuers Heilen, Stoeren und Schiessen
func _verteile_rollen() -> void:
	var n := {}
	for f in figuren:
		var g: String = f.daten.get("grp", "")
		if not Daten.TRUPP.has(g) or f.daten.get("wer", false) or f.ist_begleiter or f.id == "vesna" or f.id == "schuetze": continue
		var i: int = n.get(g, 0); n[g] = i + 1
		if i < Daten.TRUPP[g].size(): f.setze_rolle(Daten.TRUPP[g][i])

func hole_begleiter(id: String) -> void:
	var b: Figur = null
	for f in figuren: if f.id == id and not f.tot: b = f
	if b == null: b = _neu(id, freie_zelle(strippe.zelle + Vector2i(1, 1 + gefolge.size())), id)
	if b in gefolge: return
	b.ist_begleiter = true; b.feindlich = false; b.angst = false; b.daten = b.daten.duplicate(); b.daten.erase("feind"); b.daten.fert = mini(62 + Spiel.stufe, 84)
	if Daten.FIGUREN[id].has("s"): b.daten.s = [int(Daten.FIGUREN[id].s[0]) + Spiel.stufe / 3, int(Daten.FIGUREN[id].s[1]) + Spiel.stufe / 2]
	b.hp_max = Spiel.team_max(id); b.hp = Spiel.team_leben(id); gefolge.append(b); b._aktualisiere()

func entlasse(id: String) -> void:
	for b in gefolge.duplicate():
		if b.id != id: continue
		b.ist_begleiter = false; gefolge.erase(b)
		var hier: bool = id == "kira" and (ort == "alex" or (Spiel.kapitel == 2 and marken.has("exit")))
		if not hier and not Daten.stadt(ort).get("FIGUREN", {}).has(id): figuren.erase(b); b.queue_free()

## Greifst du Unschuldige an, macht nicht jeder mit
func gefolge_bricht(z: Figur, g: String) -> void:
	for b in gefolge.duplicate():
		if b.id == "kira" or not (z == b or g in ["alex", "kuppel", "juno", heim, "gast"]): continue
		schwebetext(b.position, {"zehn": "DAS WAR NICHT NÖTIG.", "pip": "Ohne mich!"}.get(b.id, "Nein."), Stil.KORALLE, 26)
		Spiel.naehe[b.id] = int(Spiel.naehe.get(b.id, 0)) - 4; Spiel.team.erase(b.id); Spiel.flaggen.erase(Spiel.TEAM[b.id][0])
		b.ist_begleiter = false; gefolge.erase(b); b.angst = true; hinweis.emit("%s verlässt dich." % b.anzeigename())

# --- Faesser, Knall, Blitze ----------------------------------------------------------
## Oelfaesser in der Naehe der Banden. Immer dieselben Plaetze, nie im Weg
func _stelle_faesser() -> void:
	if ort == "hausstille": return # hier steht nichts herum
	var r := RandomNumberGenerator.new(); r.seed = hash(ort) + 7; var gang: Array = figuren.filter(func(f): return (f.daten.has("feind") and not gruppe(f).begins_with("ring")) or f.id in HAIE or f.id in ["krabbe", "drohne"])
	var weg: Array = []
	for k in Spiel.tote.get(ort, []): if str(k).begins_with("fass"): weg.append(k)
	for f: Figur in gang:
		if faesser.size() >= 4: break
		for v in 24:
			var z: Vector2i = marken.get(f.marke, f.zelle) + Vector2i(r.randi_range(-4, 4), r.randi_range(-4, 4)); var gut := wert(z) == 0
			for j in range(-1, 2): for i in range(-1, 2): gut = gut and begehbar(z + Vector2i(i, j)) and figur_auf(z + Vector2i(i, j)) == null
			if not gut or faesser.any(func(a): return abstand(a.zelle, z) < 4) or marken.values().any(func(m): return abstand(m, z) < 1.8): continue
			var n := "fass%d" % faesser.size(); var fa := _neu("fass", z, n); faesser.append(fa); fa.richtung = 0
			if n in weg: fa.tot = true; fa.visible = false; break
			raster[z.y * N + z.x] = 1; astar.set_point_solid(z); break

func raeume_fass(fa: Figur) -> void:
	raster[fa.zelle.y * N + fa.zelle.x] = 0; astar.set_point_solid(fa.zelle, false)
	if not Spiel.tote.has(ort): Spiel.tote[ort] = []
	Spiel.tote[ort].append(fa.marke)

func knall(p: Vector2) -> void:
	var k := Knall.new(); k.position = p + Vector2(0, -26); _oben.add_child(k)
	for i in 8: get_tree().create_timer(i * .04).timeout.connect(func(): if is_instance_valid(kamera): kamera.offset = Vector2(randf_range(-9, 9), randf_range(-7, 7)) * (1 - i / 8.0) if i < 7 else Vector2.ZERO)

func strahl(a: Vector2, b: Vector2, c: Color) -> void:
	var l := Line2D.new(); l.width = 5; l.default_color = c; l.z_index = 40; l.points = [a, a.lerp(b, .5) + Vector2(0, -40), b]; l.joint_mode = Line2D.LINE_JOINT_ROUND
	_oben.add_child(l); var tw := l.create_tween(); tw.tween_property(l, "modulate:a", 0.0, .6); tw.tween_callback(l.queue_free)

## Wirft das Bild eines Dings im Bogen von a nach b
func wurfbahn(a: Vector2, b: Vector2, bild: String) -> void:
	var s := Sprite2D.new(); s.texture = load(bild); s.scale = Vector2.ONE * 34.0 / maxf(1, s.texture.get_width()); s.z_index = 45; s.position = a; _oben.add_child(s)
	var d := clampf(a.distance_to(b) / 900.0, .28, .7); var h := 60.0 + a.distance_to(b) * .22; var tw := s.create_tween()
	tw.tween_method(func(t: float): s.position = a.lerp(b, t) + Vector2(0, -h * 4 * t * (1 - t)); s.rotation = t * 11, 0.0, 1.0, d); await tw.finished; s.queue_free()

func blitzfeld(zellen: Array) -> void:
	for z: Vector2i in zellen:
		var l := Line2D.new(); l.width = 2.5; l.default_color = Color(.6, 1, 1); l.z_index = 40; var p := mitte(z)
		for i in 7: l.add_point(p + Vector2(lerpf(-40, 40, i / 6.0), randf_range(-14, 14)))
		_oben.add_child(l); var tw := l.create_tween(); tw.tween_interval(randf() * .12); tw.tween_property(l, "modulate:a", 0.0, .45); tw.tween_callback(l.queue_free)

func aktualisiere_feinde() -> void:
	for f in figuren:
		if f.tot or f.angst or f.ist_begleiter or f.daten.has("fass"): continue
		if Spiel.kapitel == 2 and f.daten.get("bummelt", false) and Spiel.ansehen(heim) <= -60: f.angst = true; continue
		if f.daten.has("still") and Spiel.pruefe(f.daten.still): f.aus = true; f.feindlich = false; continue
		if f.daten.has("feind"):
			f.feindlich = Spiel.pruefe(f.daten.feind) and not Spiel.f(gruppe(f) + "_weg"); continue
		if f.id == "krabbe": f.feindlich = true
		elif f.id == "drohne":
			f.feindlich = not (Spiel.f("losung") or Spiel.f("drohnen_aus")) if ort == "teufelsberg" else (Spiel.quest("kuppel") in [1, 8] or Spiel.f("kuppel_sauer"))
			if Spiel.f("drohnen_aus" if ort == "teufelsberg" else "kuppel_aus"): f.aus = true
			elif Spiel.f("drohnen_sauer") and ort == "teufelsberg": f.feindlich = true
		elif f.id in HAIE: f.feindlich = Spiel.f("bruecke_feind")
		elif Spiel.wut.has(heim) and gruppe(f) == heim and not f.ist_begleiter:
			if not f.angst and entschluss(f): empoere(f, false)
			else: f.angst = true; f.feindlich = false
		if f.id == "kira" and Spiel.f("kira_feind") and not f.angst: empoere(f, false)

# --- Wer sich wehrt und wer davonlaeuft ------------------------------------------------
func gruppe(f: Figur) -> String:
	return "juno" if f.id == "juno" and ort == "oberbaum" else str(f.daten.get("grp", f.id))

## Wie gefaehrlich wirkst du gerade?
func drohung() -> float:
	var s: Array = Waffen.schaden()
	return 10.0 + minf(Spiel.stufe, 12) * 2.2 + (s[0] + s[1]) * .45 + 5 * gefolge.size() + 6 * mini(int(Spiel.wut.get(heim, {}).get("tote", 0)), 4)

## Kampf (true) oder Flucht (false): Mut, eigene Staerke und Freunde in der Naehe gegen deine Bedrohung
func entschluss(f: Figur) -> bool:
	var mut := int(f.daten.get("mut", 50))
	if f.daten.get("kind", false): return false
	if mut >= 999: return true
	var s: Array = f.daten.get("s", Daten.GEGENSTAENDE[f.daten.get("waffe", "faust")].s)
	var w: float = mut + 45.0 * f.hp / f.hp_max - 20 + (s[0] + s[1]) * .75 + int(f.daten.get("fert", 40)) * .2
	var n := 0
	for g in figuren:
		if g != f and not g.tot and not g.angst and gruppe(g) == gruppe(f) and int(g.daten.get("mut", 0)) >= 60 and abstand(g.zelle, f.zelle) < 10: n += 1
	return w + mini(n, 3) * 6 - drohung() >= 50

## Wie viele aus derselben Gruppe mitkaempfen wuerden
func helfer(f: Figur) -> int:
	return figuren.filter(func(g): return g != f and g != strippe and not g.tot and not g.aus and not g.angst and not g.feindlich and gruppe(g) == gruppe(f) and abstand(g.zelle, f.zelle) < 22 and entschluss(g)).size()

func empoere(f: Figur, laut := true) -> void:
	if f.daten.get("kind", false): versteckt_sich(f); return
	f.weg.clear(); f.feindlich = true; f.angst = false; f.flieht = not entschluss(f)
	if not f.flieht and f.daten.has("bildk"): f.setze_bild(f.daten.bildk); f.spiele(0)
	if laut:
		var r: Array = Daten.RUFE_FLUCHT if f.flieht else Daten.RUFE_KAMPF.get(gruppe(f), [])
		if not r.is_empty(): schwebetext(f.position, r.pick_random(), Stil.SENF if f.flieht else Stil.KORALLE, 26)

## Wer mit dem Streit nichts zu tun hat, bringt sich in Sicherheit und kommt danach zurueck
func weicht_aus() -> void:
	for f in figuren:
		if f == strippe or f.tot or f.aus or f.feindlich or f.ist_begleiter or f.phantom or not f.visible or f in kampf.reihe or f.daten.has("fass") or Wesen.art(f.id) != "mensch" or abstand(f.zelle, strippe.zelle) > 13 or (stadt and haus_bei(f.zelle) != haus_bei(strippe.zelle)): continue
		var best := f.zelle; var bw := abstand(f.zelle, strippe.zelle) + (5.0 if not sicht(f.zelle, strippe.zelle) else 0.0)
		for i in 40:
			var z := f.zelle + Vector2i(randi_range(-11, 11), randi_range(-11, 11))
			if not begehbar(z) or figur_auf(z) != null or (stadt and not erreichbar(f.zelle, z)): continue
			var w := abstand(z, strippe.zelle) + (5.0 if not sicht(z, strippe.zelle) else 0.0)
			if w > bw: bw = w; best = z
		if best == f.zelle: continue
		if not f.has_meta("zurueck"): f.set_meta("zurueck", f.zelle)
		if kampf.schnell: f.zelle = best; f.position = mitte(best); continue
		var p := astar.get_id_path(f.zelle, best); if p.size() > 1: p.pop_front(); f.geschw = 6.5; f.gehe(p)

func kommt_zurueck() -> void:
	for f in figuren:
		if not f.has_meta("zurueck"): continue
		var z: Vector2i = f.get_meta("zurueck"); f.remove_meta("zurueck")
		if f.tot or f.angst or f.feindlich or f.zelle == z: continue
		if kampf.schnell or not f.visible: f.zelle = z; f.position = mitte(z); f._aktualisiere(); continue
		var p := astar.get_id_path(f.zelle, z); if p.size() > 1: p.pop_front(); f.geschw = 2.4; f.gehe(p)

## Kinder nehmen an keinem Kampf teil: Sie rennen weg und sind nie ein Ziel
func versteckt_sich(f: Figur) -> void:
	f.feindlich = false; f.flieht = false; f.angst = true
	var best := f.zelle; var bw := abstand(f.zelle, strippe.zelle)
	for i in 40:
		var z := f.zelle + Vector2i(randi_range(-9, 9), randi_range(-9, 9))
		if begehbar(z) and figur_auf(z) == null and abstand(z, strippe.zelle) > bw: bw = abstand(z, strippe.zelle); best = z
	var p := astar.get_id_path(f.zelle, best)
	if p.size() > 1: p.pop_front(); f.geschw = 7.0; f.gehe(p)

## Nach einem Tag ohne Tote ist der Aerger verraucht
func _beruhigt() -> void:
	if not Spiel.wut.has(heim) or int(Spiel.wut[heim].tote) > 0 or int(Spiel.wut[heim].seit) - Spiel.stunden < 16: return
	Spiel.wut.erase(heim); hinweis.emit.call_deferred("%s hat sich wieder beruhigt. Vergessen ist es nicht." % Daten.GRUPPEN.get(heim, "Der Ort"))

func ziele_an(an: bool) -> void:
	zielen = an and not gesperrt

## Klick auf eine Person im Zielmodus: herangehen, bis die Waffe reicht, dann zuschlagen
func greife_person_an(f: Figur) -> void:
	if f.tot: return
	if f.daten.get("kind", false): hinweis.emit("Nein. Nicht auf ein Kind."); Ton.fx("fehler", -10); return
	if f.aus: hinweis.emit("Abgeschaltet. Das tut keinem mehr etwas."); return
	if kampf.aktiv:
		if f.feindlich: kampf.greife_an(f)
		elif kampf.warum_nicht(f) == "": kampf.provoziere(f)
		else: hinweis.emit(kampf.warum_nicht(f))
		return
	strippe.ap = Spiel.max_ap(); var g := kampf.warum_nicht(f)
	if g == "": _jagd = null; kampf.provoziere(f)
	elif g.begins_with("Keine Mun") or g.begins_with("Zu wenig"): hinweis.emit(g); Ton.fx("leer" if g.begins_with("Keine Mun") else "fehler", -10)
	else:
		laufe_zu(nahe(f.zelle), _jagd_ende.bind(f))
		_jagd = f

func _jagd_ende(f: Figur) -> void:
	_jagd = null
	var g := kampf.warum_nicht(f)
	if g == "": kampf.provoziere(f)
	else: hinweis.emit(g)

func kleide_an() -> void:
	strippe.setze_bild("strippe_%d" % int(Daten.GEGENSTAENDE[Spiel.waffe].spr))

func entferne(marke: String) -> void:
	for f in figuren:
		if not f.tot and (f.marke == marke or f.id == marke):
			figuren.erase(f); f.queue_free(); return

# --- Erkundung ---------------------------------------------------------------------
## Wer unter der Maus war, kann inzwischen fort sein
func pruefe_schwebt() -> void: if typeof(schwebt) == TYPE_OBJECT and not is_instance_valid(schwebt): schwebt = null

func _process(dt: float) -> void:
	pruefe_schwebt()
	var v := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if not gesperrt and v != Vector2.ZERO:
		_folge = false; kamera.position = _begrenzt(kamera.position + v * 900 * dt)
	_schau_ueber_rand(dt)
	if strippe and strippe.laeuft() and _folge: kamera.position = _begrenzt(strippe.position + _rand)
	if stadt and strippe:
		stadt.folge(strippe.position, (strippe.position.y - HOEHE / 2) / 24.0, strippe.zelle, dt); _haus_wechsel()
		stadt.zweit = _kampfhaus()
	_dt -= dt
	if _dt < 0 and strippe:
		_dt = .12; _faerbe_dinge(); if not _fort.is_empty(): _raeume_fluechtige()
		if stadt: _verberge(); _merke_platz(); _raeume_dinge()
	if kampf.aktiv or strippe == null: return
	strippe.geschw = 2.6 if Spiel.schleicht or Tracht.ueberladen() else (5.8 if stadt else 4.6) # in der grossen Stadt geht es zuegiger
	for b in gefolge:
		if b.tot or b.laeuft() or abstand(b.zelle, strippe.zelle) <= 3.2: continue
		var z := freie_zelle(strippe.zelle, b.zelle)
		var p := astar.get_id_path(b.zelle, z)
		if p.size() > 1: p.pop_front(); b.geschw = 6.2 if stadt else 4.9; b.gehe(p)
	_umher -= dt
	if _umher < 0 and not gesperrt: _umher = randf_range(.35, 1.1); _schau_umher()
	_wander -= dt
	if _wander < 0:
		_wander = randf_range(1.5, 4) if stadt == null else randf_range(.25, .8)
		var w: Array = figuren.filter(func(f): return (f.id in ["frau", "mann", "krabbe"] or f.daten.get("bummelt", false)) and not f.laeuft() and not f.tot and not f.feindlich)
		if not w.is_empty() and not gesperrt:
			var f: Figur = w.pick_random()
			var weit := 4 if stadt == null or haus_bei(f.zelle) > 0 else 9 # draussen in der Stadt gehen die Leute wirklich irgendwohin
			var z := f.zelle + Vector2i(randi_range(-weit, weit), randi_range(-weit, weit))
			if begehbar(z) and figur_auf(z) == null and abstand(z, marken.get(f.marke, z)) < weit + 5 and haus_bei(z) == haus_bei(f.zelle) and (stadt == null or erreichbar(f.zelle, z)):
				var p := astar.get_id_path(f.zelle, z)
				if p.size() > 1 and p.size() < 12 + (weit - 4) * 2: p.pop_front(); f.geschw = 2.2; f.gehe(p)
		if not gesperrt: _wahrnehmung()

## Wer irgendwo steht, sieht nicht den ganzen Tag in dieselbe Richtung
var _umher := 1.0
func _schau_umher() -> void:
	var l := figuren.filter(func(f): return f != strippe and not f.ist_begleiter and not f.laeuft() and not f.tot and not f.aus and not f.feindlich and not f.daten.has("fass") and f.anim == 0 and f.visible and abstand(f.zelle, strippe.zelle) < 18)
	if l.is_empty(): return
	var f: Figur = l.pick_random()
	if f.angst:
		if Wesen.art(f.id) == "mensch" and abstand(f.zelle, strippe.zelle) < 6 and not f in _fort: _renn_weg(f)
		return
	if randf() < .5: f.richtung = posmod(f.richtung + [-2, -1, -1, 1, 1, 2].pick_random(), 8); f.queue_redraw()

## Maus am Bildrand: Der Blick wandert in diese Richtung, hoechstens einen halben Bildschirm von der Figur weg
var _rand := Vector2.ZERO
var _rand_an := false
const SAUM := 26.0
func _schau_ueber_rand(dt: float) -> void:
	if strippe == null: return
	var g := get_viewport_rect().size; var p := get_viewport().get_mouse_position(); var v := Vector2.ZERO
	if not gesperrt and _maus_da and get_window().has_focus():
		if p.x <= SAUM: v.x = -1
		elif p.x >= g.x - SAUM: v.x = 1
		if p.y <= SAUM: v.y = -1
		elif p.y >= g.y - SAUM: v.y = 1
	if v == Vector2.ZERO:
		if _rand_an and strippe.laeuft(): _rand = _rand.move_toward(Vector2.ZERO, dt * 900); _rand_an = _rand != Vector2.ZERO
		return
	if not _rand_an: _rand = kamera.position - strippe.position; _rand_an = true
	var halb := g / kamera.zoom / 2.0; _rand += v.normalized() * dt * 1150.0 / kamera.zoom.x; _rand = _rand.clamp(-halb, halb)
	_folge = strippe.laeuft(); kamera.position = _begrenzt(strippe.position + _rand); _rand = kamera.position - strippe.position if _rand.distance_to(kamera.position - strippe.position) > 1.0 else _rand

var _maus_da := true
func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_MOUSE_EXIT: _maus_da = false
	elif was == NOTIFICATION_WM_MOUSE_ENTER: _maus_da = true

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
	_pruefe_phantome()
	if kampf.aktiv: return
	if _jagd != null and is_instance_valid(_jagd) and not _jagd.tot:
		strippe.ap = Spiel.max_ap()
		if kampf.warum_nicht(_jagd) == "":
			var z := _jagd
			_jagd = null; _ziel = Callable(); strippe.weg.clear(); kampf.provoziere(z); return
	_wahrnehmung()

func _wahrnehmung() -> void:
	if gesperrt or kampf.aktiv or strippe.tot: return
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
	_folge = true; _ziel = danach; _jagd = null
	if z == strippe.zelle:
		if danach.is_valid(): danach.call()
		return
	var p: Array[Vector2i] = astar.get_id_path(strippe.zelle, z) if stadt == null or erreichbar(strippe.zelle, z) else ([] as Array[Vector2i])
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
	if ort == "see" and m == "exit" and Spiel.kapitel == 1: return "Dein Boot"
	return DINGE[ort].get(m, m)

## Was es nach einer Entscheidung nicht mehr gibt
func _raeume_dinge() -> void:
	var weg: Dictionary = Daten.gross(ort).FEHLT
	for m: String in weg:
		if dinge.has(m) and weg[m].any(func(b): return Spiel.pruefe(b)): dinge[m].queue_free(); dinge.erase(m)

func alle_dinge() -> Array:
	var weg: Dictionary = Daten.gross(ort).FEHLT
	var r: Array = DINGE[ort].keys().filter(func(m): return not weg.has(m) or dinge.has(m))
	for k: String in Daten.KISTEN:
		if k.begins_with(ort + "/"): r.append(k.get_slice("/", 1))
	return r

func _unter_maus(p: Vector2) -> Variant:
	var best: Figur = null
	for f in figuren:
		if f == strippe or not f.visible or f.verborgen: continue
		if f.tot and f.beute.is_empty(): continue
		if f.getroffen_von_maus(p) and (best == null or (best.tot and not f.tot) or (f.position.y > best.position.y and f.tot == best.tot)): best = f
	if best and not (zielen and best.tot): return best
	if zielen: # im Zielmodus zaehlt auch knapp daneben
		var bd := 62.0; best = null
		for f in figuren:
			if f == strippe or f.tot or not f.visible or f.verborgen: continue
			var d := (f.position + Vector2(0, -52)).distance_to(p)
			if d < bd: bd = d; best = f
		if best: return best
	if not kampf.aktiv:
		if zielen: return null
		for m in dinge:
			if not dinge[m].verborgen and dinge[m].getroffen(p): return m
		for f in funde: if f.getroffen(p): return f
		var mo := moebel.bei(p)
		if mo >= 0: return mo
	elif dinge.has("exit") and dinge.exit.getroffen(p): return "exit"
	return null

static func _gleich(a: Variant, b: Variant) -> bool: return typeof(a) == typeof(b) and a == b

func _saum(f: Figur) -> void:
	f.saum(Stil.KORALLE if (f.feindlich or zielen) and not f.tot else Stil.SENF)

## Leuchtraender der Dinge und Leichen auf den neuesten Stand bringen
func _faerbe_dinge() -> void:
	for m: String in dinge:
		var g: Ding = dinge[m]; var an: bool = schwebt is String and schwebt == m
		var leer: bool = g.kiste and Spiel.kisten.get(ort + "/" + m, false); var nah := abstand(g.kern, strippe.zelle) < 7
		g.farbe(Stil.GRAU if leer else (Stil.SENF if g.kiste else Stil.WASSER))
		var s := 0.0
		if g.kiste and not leer: s = 1.0 if nah else .7
		elif wichtig(m): s = .8
		if zeige_alles and not leer: s = maxf(s, .9)
		if kampf.aktiv: s = .8 if m == "exit" and kampf.kann_ablegen() else 0.0
		if an: s = 1.0 if not leer else .6
		if (an or nah) and g.kiste and not leer and Beute.kiste_besitz(self, m): g.farbe(Stil.ROT)
		if g.verborgen: s = 0.0
		g.soll = s; g.soll_fu = .16 if an else 0.0
	for f in funde: f.hell = zeige_alles or _gleich(schwebt, f); f.fremd = f.hell and Beute.besitzer(self, f.zelle, f.haus) != null
	_zeige_moebel()
	for f in figuren:
		if f.tot and not (schwebt is Figur and f == schwebt): f.saum(Color(Stil.SENF, .9) if not f.beute.is_empty() and not kampf.aktiv else Color(0, 0, 0, 0))

## Umriss des Moebels unter der Maus: gelb = da ist vielleicht etwas drin, rot = das gehoert jemandem, blass = nur zum Ansehen
func _zeige_moebel() -> void:
	var w := {}
	if not kampf.aktiv and not zielen:
		if zeige_alles:
			for m: Dictionary in moebel.d:
				if w.size() > 70: break
				if not Beute.behaelter(m) or m.z0 > 2.5 or Beute.leer(self, m) or not im_bild(m.r.get_center(), 40) or abstand(m.zelle, strippe.zelle) > 26 or not moebel.sichtbar(m) or not moebel.erreichbar(m): continue
				w[m.nr] = [Stil.ROT if Beute.besitzer(self, m.zelle, m.haus, m.art) else Stil.SENF, .75, .04]
		if schwebt is int:
			var m: Dictionary = moebel.d[schwebt]; var voll := Beute.behaelter(m) and not Beute.leer(self, m) and moebel.erreichbar(m)
			w[m.nr] = [Stil.ROT if voll and Beute.besitzer(self, m.zelle, m.haus, m.art) else (Stil.SENF if voll else Stil.SALZ), 1.0 if voll else .38, .16 if voll else .05]
	moebel.zeige(w)

## Dinge, die ein laufender Auftrag braucht, leuchten von selbst
func wichtig(m: String) -> bool:
	if Daten.in_welt(ort):
		var fertig := Spiel.f(heim + "_offen") or Spiel.f(heim + "_zu")
		if m.begins_with("zum_"): return true
		if m == "station": return not fertig and Spiel.station_frei(heim)
		if m == "exit": return fertig
		return not Daten.stadt(ort).DIALOGDINGE.has(ort + "/" + m) and Daten.stadt(ort).WICHTIG.has(m) and Spiel.pruefe(Daten.stadt(ort).WICHTIG[m])
	match m:
		"leck": return Spiel.quest("stromdieb") == 1
		"regler": return Spiel.quest("kuppel") == 1
		"kaefig": return Spiel.quest("juno") == 1
		"exit": return ort == "see"
		"pult": return Spiel.f("horcher_tot") or not (Spiel.f("losung") or Spiel.f("drohnen_aus"))
	return false

func _unhandled_input(e: InputEvent) -> void:
	if gesperrt or strippe == null: return
	if e is InputEventMouseMotion:
		var p := get_global_mouse_position()
		var n = _unter_maus(p)
		if not _gleich(n, schwebt):
			if schwebt is Figur and is_instance_valid(schwebt): schwebt.saum(Color(0, 0, 0, 0))
			schwebt = n
			if n is Figur: _saum(n)
			_dt = 0
		kampf.maus(zelle_bei(p)); _unten.queue_redraw()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: zoome(1.1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoome(.91)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			var p := get_global_mouse_position()
			blick_zu.emit(); schwebt = _unter_maus(p); klick(p)
		elif e.button_index == MOUSE_BUTTON_RIGHT and (zielen or kampf.wurf != ""): kampf.wurf = ""; ziele_an(false)
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			var p := get_global_mouse_position(); var w = _unter_maus(p)
			if w == null: # beim Ansehen zaehlen auch leere Taschen und man selbst
				for f in figuren: if f.visible and not f.verborgen and f.getroffen_von_maus(p) and (f.tot or f == strippe): w = f
			blick.emit(w, zelle_bei(p))

## Hingehen und aufheben. Liegt es bei jemandem zu Hause, ist es Diebstahl
func nimm_fund(f: Fund) -> void:
	laufe_zu(nahe(f.zelle, 1.6), func():
		if not is_instance_valid(f) or not f in funde: return
		strippe.blicke(f.zelle)
		if not Beute.greife(self, Beute.besitzer(self, f.zelle, f.haus)): return
		_nimm(f))

func _nimm(f: Fund) -> void:
	funde.erase(f); if _gleich(schwebt, f): schwebt = null
	if Ausbau.TOVE.has(f.ding): Ausbau.finde_tove(f.ding); schwebetext(f.position, "Für Tove: %s" % f.anzeigename(), Stil.SENF, 28)
	else:
		Spiel.funde.get_or_add(ort, []).append(f.nr)
		if f.ding == "watt": Spiel.geld += f.menge; Ton.fx("geld", -9); Spiel.geaendert.emit()
		else: Spiel.gib(f.ding, f.menge, true); Ton.fx("nehmen", -6)
		schwebetext(f.position, "+%d %s" % [f.menge, Daten.GEGENSTAENDE[f.ding].n], Stil.WASSER, 24); erklaere_material(f.ding)
	f.queue_free()

func erklaere_material(d: String) -> void:
	if d in Ausbau.MATERIAL and not Spiel.f("material_erklaert"): Spiel.flaggen["material_erklaert"] = true; hinweis.emit("Material! Damit baust du deinen Anzug, deine Waffen und dein Boot aus: Tasche (Taste I), Werkbank.")

## Mit Gewalt: geht schnell, macht Laerm, und manchmal geht etwas kaputt
func brich_auf(m: String) -> void:
	var k := ort + "/" + m; var d: Dictionary = Daten.KISTEN[k]
	Ton.fx("treffer_blech"); hinweis.emit("Es kracht. Das hat man bis zur Spree gehört.")
	if d.get("diebstahl") is String and not (d.has("ruhig") and Spiel.pruefe(d.ruhig)) and not Spiel.f(d.diebstahl + "_weg"): kampf.beginne(d.diebstahl); if kampf.aktiv: return
	if d.get("diebstahl", false) is bool and d.get("diebstahl", false) and ort == "oberbaum" and not Spiel.f("vesna_freund"): kampf.beginne("haie"); if kampf.aktiv: return
	for f in figuren:
		if f.feindlich and not f.tot and abstand(f.zelle, strippe.zelle) < 20: hinweis.emit("%s hat es auch gehört." % f.anzeigename()); kampf.beginne("", null); if kampf.aktiv: return
	var drin: Array = d.drin.duplicate(true)
	if drin.size() > 1 and randf() < .4 and Daten.GEGENSTAENDE[drin[-1][0]].art != "quest": hinweis.emit("%s hat das nicht überlebt." % Daten.GEGENSTAENDE[drin[-1][0]].n); drin.pop_back()
	if int(d.get("geld", 0)) > 0: drin.append(["watt", int(d.geld)])
	Spiel.reste[k] = drin; pluendern.emit(d.n, drin, 0, k)

func beschreibe(f: Figur) -> String:
	if f.daten.has("fass"): return "Ein Ölfass, randvoll. Ein Schuss genügt."
	if f.tot: return "%s. Rührt sich nicht mehr." % f.anzeigename()
	var z := "unverletzt" if f.hp >= f.hp_max else ("angeschlagen" if f.hp > f.hp_max * .6 else ("schwer verletzt" if f.hp > f.hp_max * .25 else "fast am Ende"))
	if f.angst: z += ", hat Angst vor dir"
	return "%s, %s (%s)" % [f.anzeigename(), f.daten.get("u", ""), z]

func klick(p: Vector2) -> void:
	if kampf.wurf != "" and not kampf.aktiv:
		if schwebt is Figur and not schwebt.tot:
			var z: Figur = schwebt; var d := kampf.wurf
			if z.daten.get("kind", false): hinweis.emit("Nein. Nicht auf ein Kind."); Ton.fx("fehler", -10); return
			if not kampf.wurf_reicht(z.zelle): hinweis.emit("So weit wirfst du nicht."); return
			kampf.wurf = ""; ziele_an(false); kampf._erstwurf = d; kampf.provoziere(z); if not kampf.aktiv: kampf._erstwurf = ""
		return
	if kampf.wurf != "": ziele_an(false); kampf.klick(zelle_bei(p), schwebt); return
	if zielen:
		if schwebt is Figur and not schwebt.tot:
			var z: Figur = schwebt; ziele_an(false); greife_person_an(z)
		return
	if kampf.aktiv:
		if schwebt is String and schwebt == "exit": kampf.lege_ab()
		else: kampf.klick(zelle_bei(p), schwebt)
		return
	if schwebt is Figur:
		var f: Figur = schwebt
		if f.tot: laufe_zu(nahe(f.zelle), func(): pluendern.emit(f.anzeigename(), f.beute, 0, ""))
		elif f.feindlich: kampf.beginne("")
		else: sprich_an(f)
	elif schwebt is String: benutze(schwebt)
	elif schwebt is Fund: nimm_fund(schwebt)
	elif schwebt is int and Beute.MOEBELSTUECK.has(moebel.d[schwebt].art) and moebel.erreichbar(moebel.d[schwebt]) and not Beute.leer(self, moebel.d[schwebt]): Blick.durchsuche(self, moebel.d[schwebt])
	else:
		var z := zelle_bei(p)
		if not begehbar(z): z = freie_zelle(z, strippe.zelle)
		_unten.markiere(z); laufe_zu(z)

func sprich_an(f: Figur) -> void:
	if f.daten.has("fass"): hinweis.emit("Ein Ölfass, randvoll. Ein Schuss genügt. Besser nicht danebenstehen."); return
	if f.aus: hinweis.emit("%s: abgeschaltet." % f.anzeigename()); return
	if f.id in ["drohne", "krabbe"]: hinweis.emit("Die Drohne ist dunkel." if f.aus else "Die Drohne mustert dich und verliert das Interesse."); return
	if f.angst: sage(f, ["Komm mir nicht zu nahe!", "Ich habe nichts gesehen. Wirklich nichts.", "Bitte. Geh einfach."].pick_random()); f.blicke(strippe.zelle); return
	laufe_zu(nahe(f.zelle, 2.3), func():
		if f.tot or f.feindlich: return
		f.weg.clear(); strippe.blicke(f.zelle); f.blicke(strippe.zelle)
		var id := f.id
		if f.marke == "wache": id = "wache"
		if Daten.SPRUECHE.has(id): sage(f, spruch(id)); return
		if id in ["hai", "haiklinge", "schuetze"]: sage(f, "Red mit Vesna, nicht mit mir."); return
		if id == "wache" and Spiel.f("bruecke_frei"): sage(f, "Vesna sitzt unten am Feuer."); return
		rede.emit(id, f))

## Eine Sprechblase ueber dem Kopf
func sage(f: Figur, t: String) -> void:
	for b in _oben.get_children(): if b is Sprechblase and b.f == f: b.queue_free()
	_oben.add_child(Sprechblase.neu(f, t)); Ton.fx("klick", -16)

## Was Leute auf der Strasse sagen: Geruechte ueber dich, Eigenes, und je nach Ruf ein anderer Ton
func spruch(id: String) -> String:
	var a := Spiel.ansehen(heim) if Spiel.kapitel == 2 else 0
	if a <= -30 and randf() < .6: return ["»Du. Geh auf die andere Seite vom Steg.«", "»Ich rede nicht mit dir. Ich will heute Abend noch zu Hause ankommen.«", "»Man hat uns von dir erzählt. Leider.«"].pick_random()
	var neu := Spiel.neuigkeiten(heim) if Spiel.kapitel == 2 else []
	if not neu.is_empty() and randf() < .45: return Daten.TATEN[neu.pick_random()].s
	if a >= 35 and randf() < .25: return ["»Du bist das! Setz dich, setz dich. Nein, auf den guten Stuhl.«", "»Meine Tochter will jetzt auch vom Himmel fallen. Daran bist du schuld. Danke.«"].pick_random()
	var l: Array = []
	for s in Daten.SPRUECHE[id]:
		if s is String: l.append(s)
		elif Spiel.pruefe(s[0]): l.append(s[1]); l.append(s[1])
	return l.pick_random()

func benutze(m: String) -> void:
	laufe_zu(nahe(marken[m], 1.5), func(): _benutzt(m))

func _benutzt(m: String) -> void:
	strippe.blicke(dinge[m].kern if dinge.has(m) else marken[m])
	var k := ort + "/" + m
	if Daten.KISTEN.has(k): _kiste(k); return
	if m.begins_with("zum_"): durchgang.emit(heim if m == "zum_haupt" else heim + "_" + m.trim_prefix("zum_")); return
	if Daten.in_welt(ort) and m != "exit": _stadtding(m); return
	if ort == "hausstille" and Haus.DIALOGDINGE.has(m): rede.emit(Haus.DIALOGDINGE[m], null); return
	if ort == "alex" and m == "kapsel" and Akt3.ada_wartet(): rede.emit("ada_brief", null); return
	if ort == "alex" and Alexander.DIALOGDINGE.has(m): rede.emit(Alexander.DIALOGDINGE[m], null); return
	if ort == "alex" and Alexander.HINWEISE.has(m):
		for h in Alexander.HINWEISE[m]: if Spiel.pruefe(h[0]): hinweis.emit(h[1]); return
	match m:
		"exit": ausgang.emit()
		"leck":
			if Spiel.quest("stromdieb") == 1:
				Spiel.setze_quest("stromdieb", 2); Spiel.gib_xp(30)
				hinweis.emit("Ein dünnes Kabel, sauber angeklemmt, in Kniehöhe. So tief arbeitet nur jemand, der noch klein ist.")
			else: hinweis.emit("Dicke Kabel, dünne Kabel, Klebeband. Stulle nennt das ein System.")
		"kugel" when Spiel.f("paket_alex") and not Spiel.f("paket_da"):
			Spiel.wirke(["set:paket_da", "xp:90", "gib:gewebe:3"]); hinweis.emit("Dritte Koje von links. Eine junge Frau nimmt das Paket und fragt nicht, wo er ist. Sie packt es auch nicht aus. Sie sagt: »Er hat immer gesagt, er schickt vorher jemanden.« Dann gibt sie dir seine zweite Jacke.")
		"kugel": hinweis.emit("Zweihundert Meter hoch hing sie einmal. Über den Fenstern spannt sich jetzt Zanges Spiegeldach." if Spiel.f("dach_dicht") else "Die Kugel des Fernsehturms. Beim Einschlag ist sie heruntergefallen und einfach liegen geblieben.")
		"grab": hinweis.emit("»Jan Nowak. Er konnte nicht warten.« Jemand hat eine kleine Lampe hingestellt.")
		"quadriga" when not Spiel.f("gm_vorbei"): rede.emit("tor", null)
		"quadriga" when Spiel.f("quadriga_liegt"): hinweis.emit("Vier Pferde, eine Göttin, alle auf der Seite. Darunter ein leerer Panzer. Das Tor steht jetzt ohne sie da und sieht verlegen aus.")
		"quadriga" when Spiel.f("gm_freund"): hinweis.emit("Zwischen den Hufen atmet es, ruhig und warm. Ein Fühler kommt heraus, tippt dir auf den Stiefel und zieht sich wieder zurück.")
		"quadriga": hinweis.emit("Vier Pferde bis zu den Knien in der Zeit. Darunter liegt das ganze Brandenburger Tor im Wasser.")
		"beet" when Spiel.quest("erde") == 1 and (Spiel.f("edda_tot") or Spiel.wut.has("kuppel")):
			Spiel.gib("erde"); Spiel.setze_quest("erde", 9); hinweis.emit("Du gräbst mit beiden Händen. Niemand hält dich auf. Zwei Würmer sind auch dabei, und keiner sagt dir, wie sie heißen.")
		"beet" when Spiel.quest("kuppel") == 9 and not Spiel.f("ida_vorbei"): rede.emit("unter", null)
		"beet": hinweis.emit("Tomaten, Bohnen, Radieschen, Sonnenblumen. Es riecht nach etwas, wofür du kein Wort hast.")
		"kaefig":
			for f in figuren:
				if f.id == "juno" and not f.tot: rede.emit("juno", f); return
			hinweis.emit("Der Käfig ist leer. Am Boden liegt eine verbogene Gabel.")
		"pult": rede.emit("pult", null)
		"regler":
			if Spiel.quest("kuppel") == 1: rede.emit("regler", null)
			else: hinweis.emit("Der Laderegler der Kuppel. Er summt zufrieden.")
		"tuer": hinweis.emit("Hinter der Tür brummt es tief. An der Wand neun Namen, acht davon durchgestrichen.")
		"mast": hinweis.emit("Die Schüssel zeigt senkrecht nach oben. Sie hört nicht zu. Sie sendet.")

func _stadtding(m: String) -> void:
	var c: Dictionary = Daten.stadt(ort)
	if m == "station":
		if Spiel.f(heim + "_offen"): hinweis.emit("Der Hebel steht auf FREI. Über dir fehlt ein Stück Schwarm, und die Nachbarstationen haben die Lücke schon gestopft.")
		elif Spiel.f(heim + "_zu"): hinweis.emit("Der Hebel steht auf HALTEN. Das Pult summt zufrieden.")
		elif Spiel.station_frei(heim): rede.emit("station", null)
		elif Spiel.aufbrechbar(heim): Spiel.setze_quest(heim, 1); rede.emit("station", null)
		else:
			Ton.fx("fehler", -12); hinweis.emit(c.STATION.zu); Spiel.setze_quest(heim, 1)
	elif c.DIALOGDINGE.has(ort + "/" + m): rede.emit(c.DIALOGDINGE[ort + "/" + m], null)
	elif c.DIALOGDINGE.has(m): rede.emit(c.DIALOGDINGE[m], null)
	else: hinweis.emit(c.HINWEISE.get(m, ding_name(m)))

func _kiste(k: String) -> void:
	var d: Dictionary = Daten.KISTEN[k]
	if Spiel.kisten.get(k, false): hinweis.emit("Leer."); return
	var mit_schluessel: bool = d.has("schluessel") and Spiel.f(d.schluessel)
	if d.has("schloss") and not mit_schluessel and maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) < Spiel.schloss(int(d.schloss)):
		Ton.fx("schloss_zu"); hinweis.emit("Verschlossen. Technik oder Hacken %d nötig, du hast %d." % [Spiel.schloss(int(d.schloss)), maxi(Spiel.fert("mechanik"), Spiel.fert("hacken"))]); return
	var wem := Beute.kiste_besitz(self, k.get_slice("/", 1))
	if wem:
		var g := gruppe(wem)
		for f in figuren:
			if gruppe(f) != g and not (g == "haie" and f.id in HAIE) or f.tot or f.angst or f.aus or f.feindlich or f.ist_begleiter: continue
			if randi() % 100 < Beute.bemerkt(self, f): sage(f, Beute.RUFE.pick_random()); hinweis.emit("%s hat dich beim Stehlen erwischt." % f.anzeigename()); kampf.beginne(g); return
	if d.has("schloss"): Spiel.gib_xp(35); Ton.fx("schloss_auf"); Ton.spaeter(.55, "kiste")
	else: Ton.fx("kiste")
	if not Spiel.reste.has(k): Spiel.reste[k] = d.drin.duplicate(true) + ([["watt", int(d.geld)]] if int(d.get("geld", 0)) > 0 else [])
	pluendern.emit(d.n, Spiel.reste[k], 0, k)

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
