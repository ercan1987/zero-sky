class_name Stadtbild extends Node2D
## Eine grosse Stadt aus Kacheln: laedt nur, was die Kamera braucht, oeffnet Daecher und haelt Raster, Haeuser und Marken bereit.
## Die Datei karten/<ort>.stadt entsteht mit werkzeuge/stadt/packen_stadt.py.

const PLAETZE := 40      # gleichzeitig geladene Kacheln
const PLAETZE_C := 20    # davon mit dritter Ebene (Haus hinter Haus)

var kopf := {}
var masse := Vector2.ZERO
var hz := PackedByteArray()      # Hausnummer je Feld, 0 = draussen
var insel := PackedByteArray()   # zusammenhaengende begehbare Flaeche
var deck := PackedByteArray()    # Haus, das eine Figur auf diesem Feld verdeckt
var vorschau: Texture2D
var _f: FileAccess
var _ab := 0
var _nx := 0
var _ny := 0
var _k: Array                    # je Kachel zehn Zahlen: Lage und Laenge von A, B, T, C, D
var _a: Texture2DArray
var _b: Texture2DArray
var _t: Texture2DArray
var _c: Texture2DArray
var _pl_bild: Image
var _pl: ImageTexture
var _la_bild := Image.create(2, 1, false, Image.FORMAT_RGBAF)
var _la: ImageTexture
var _wo := {}                    # Kachel -> Platz
var _wo_c := {}
var _frei: Array = []
var _frei_c: Array = []
var _auftrag: Array = []         # [Kachel, Platz, Platz C, Schritt]
var mat := ShaderMaterial.new()
var haus := 0
var _alt := 0
var _s := 0.0
var _s2 := 0.0
var zweit := 0                   # im Kampf: das Haus des Gegners
var _ei := 0.0
var _letzte := PackedFloat32Array()

static func da(o: String) -> bool: return FileAccess.file_exists("res://karten/%s.stadt" % o)

func _stueck(v: Array) -> PackedByteArray:
	_f.seek(_ab + int(v[0])); return _f.get_buffer(int(v[1]))

func _webp(o: int, l: int, alpha := true) -> Image:
	_f.seek(_ab + o); var im := Image.new(); im.load_webp_from_buffer(_f.get_buffer(l))
	im.convert(Image.FORMAT_RGBA8 if alpha else Image.FORMAT_RGB8); return im

func lade(o: String) -> void:
	_f = FileAccess.open("res://karten/%s.stadt" % o, FileAccess.READ)
	if _f.get_buffer(4).get_string_from_ascii() != "ZSK1": push_error("Keine Stadt: " + o); return
	var l := _f.get_32(); kopf = JSON.parse_string(_f.get_buffer(l).get_string_from_utf8()); _ab = 8 + l
	masse = Vector2(kopf.w, kopf.h); _nx = kopf.nx; _ny = kopf.ny; _k = kopf.kacheln
	stelle_um()
	hz = _stueck(kopf.hz); insel = _stueck(kopf.insel); deck = _stueck(kopf.deck)
	vorschau = ImageTexture.create_from_image(_webp(kopf.vor[0], kopf.vor[1], false))
	var leer := Image.create(512, 512, false, Image.FORMAT_RGBA8)
	_a = _feld(leer, PLAETZE); _b = _feld(leer, PLAETZE); _t = _feld(leer, PLAETZE); _c = _feld(leer, PLAETZE_C * 2)
	_pl_bild = Image.create(_nx, _ny, false, Image.FORMAT_RGBA8); _pl = ImageTexture.create_from_image(_pl_bild)
	_la = ImageTexture.create_from_image(_la_bild)
	for i in PLAETZE: _frei.append(i)
	for i in PLAETZE_C: _frei_c.append(i)
	mat.shader = load("res://shader/stadt.gdshader"); versorge(mat); mat.set_shader_parameter("rauschen", Karte.rauschbild()); mat.set_shader_parameter("nebel", .30); material = mat

## Austauschbare Kartenteile: Was du entschieden hast, sieht man. Wechselt die Kacheln, deren Bedingung jetzt gilt
func stelle_um() -> void:
	var neu: Array = kopf.kacheln.duplicate()
	for v: Dictionary in kopf.get("varianten", []):
		if not v.wenn.any(func(b): return Spiel.pruefe(b)): continue
		for k: String in v.kacheln: for i in 10: neu[int(k) * 10 + i] = v.kacheln[k][i]
	if neu == _k: return
	var alt := _k; _k = neu
	for k: int in _wo.keys(): if alt.slice(k * 10, k * 10 + 10) != neu.slice(k * 10, k * 10 + 10): _vergiss(k)
	for a in _auftrag: if alt.slice(a[0] * 10, a[0] * 10 + 10) != neu.slice(a[0] * 10, a[0] * 10 + 10): a[3] = 0

func _enter_tree() -> void: if not Spiel.geaendert.is_connected(_geaendert): Spiel.geaendert.connect(_geaendert)
func _exit_tree() -> void: if Spiel.geaendert.is_connected(_geaendert): Spiel.geaendert.disconnect(_geaendert)
func _geaendert() -> void: if kopf.get("varianten", []).size() > 0: stelle_um()

func _feld(leer: Image, n: int) -> Texture2DArray:
	var l: Array[Image] = []; l.resize(n); l.fill(leer)
	var t := Texture2DArray.new(); t.create_from_images(l); return t

## Alles, was ein Shader braucht, um in dieser Stadt Farbe und Tiefe nachzuschlagen
func versorge(m: ShaderMaterial) -> void:
	for p in [["s_a", _a], ["s_b", _b], ["s_t", _t], ["s_c", _c], ["s_platz", _pl], ["s_lage", _la], ["s_vor", vorschau], ["s_mass", masse]]: m.set_shader_parameter(p[0], p[1])

func _draw() -> void: draw_texture_rect(vorschau, Rect2(Vector2.ZERO, masse), false)

func atlas() -> Image: return _webp(kopf.atlas[0], kopf.atlas[1], false)
func raster() -> PackedByteArray: return _stueck(kopf.grid)
func licht() -> PackedByteArray: return _stueck(kopf.licht)
func hausname(i: int) -> String: return str(kopf.haus[str(i)][0]) if i > 0 and kopf.haus.has(str(i)) else ""

# --- Kacheln ---------------------------------------------------------------------------
func _bereich(m: Vector2, g: Vector2, rand: float) -> Array:
	var r := Rect2(m - g / 2, g).grow(rand); var l: Array = []
	for y in range(maxi(0, floori(r.position.y / 508)), mini(_ny - 1, floori(r.end.y / 508)) + 1):
		for x in range(maxi(0, floori(r.position.x / 508)), mini(_nx - 1, floori(r.end.x / 508)) + 1): l.append(y * _nx + x)
	l.sort_custom(func(a, b): return _weit(a, m) < _weit(b, m)); return l

func _weit(k: int, m: Vector2) -> float: return Vector2((k % _nx + .5) * 508 - m.x, (k / _nx + .5) * 508 - m.y).length_squared()

func _setze_platz(k: int) -> void:
	_pl_bild.set_pixel(k % _nx, k / _nx, Color8(_wo.get(k, -1) + 1, _wo_c.get(k, -1) + 1, 0)); _pl.update(_pl_bild)

func _vergiss(k: int) -> void:
	_frei.append(_wo[k]); _wo.erase(k)
	if _wo_c.has(k): _frei_c.append(_wo_c[k]); _wo_c.erase(k)
	_setze_platz(k)

## Welche Kacheln fehlen, welche duerfen weg
func _plane(m: Vector2, g: Vector2) -> void:
	var soll := _bereich(m, g, 330).slice(0, PLAETZE)
	var bleibt: Array = []
	for a in _auftrag:
		if a[0] in soll: bleibt.append(a)
		else:
			_frei.append(a[1]); if a[2] >= 0: _frei_c.append(a[2])
	_auftrag = bleibt
	var in_arbeit := _auftrag.map(func(a): return a[0])
	for k: int in soll:
		if _wo.has(k) or k in in_arbeit: continue
		if _frei.is_empty(): _wirf_weg(soll, m, false)
		if _frei.is_empty(): break
		var c := -1
		if int(_k[k * 10 + 7]) > 0:
			if _frei_c.is_empty(): _wirf_weg(soll, m, true)
			if not _frei_c.is_empty(): c = _frei_c.pop_back()
		_auftrag.append([k, _frei.pop_back(), c, 0])

func _wirf_weg(soll: Array, m: Vector2, mit_c: bool) -> void:
	var best := -1; var bd := -1.0
	for k: int in _wo:
		if k in soll or (mit_c and not _wo_c.has(k)): continue
		var d := _weit(k, m); if d > bd: bd = d; best = k
	if best >= 0: _vergiss(best)

## Ein Teilbild laden. Erst wenn alle da sind, wird die Kachel gezeigt
func _arbeite() -> void:
	var a: Array = _auftrag[0]; var i: int = a[0] * 10 + a[3] * 2
	var o := int(_k[i]); var l := int(_k[i + 1])
	match a[3]:
		0: _a.update_layer(_webp(o, l), a[1])
		1: _b.update_layer(_webp(o, l) if l > 0 else _nichts(), a[1])
		2: _t.update_layer(_webp(o, l), a[1])
		3: if a[2] >= 0: _c.update_layer(_webp(o, l), a[2] * 2)
		4: if a[2] >= 0: _c.update_layer(_webp(o, l), a[2] * 2 + 1)
	a[3] += 1
	if a[3] > 4 or (a[3] == 3 and a[2] < 0):
		_auftrag.pop_front(); _wo[a[0]] = a[1]
		if a[2] >= 0: _wo_c[a[0]] = a[2]
		_setze_platz(a[0])

static var _n: Image
func _nichts() -> Image:
	if _n == null: _n = Image.create(512, 512, false, Image.FORMAT_RGBA8); _n.fill(Color(0, 0, 0, 1))
	return _n

func _sichtfeld() -> Array:
	var v := get_viewport(); var tr := v.get_canvas_transform().affine_inverse(); var g := v.get_visible_rect().size
	return [tr * (g / 2), g * tr.get_scale()]

## Beim Ankommen: alles Sichtbare auf einmal
func sofort(m: Vector2, zoom := 1.0) -> void:
	_plane(m, get_viewport().get_visible_rect().size / zoom)
	var sicht := _bereich(m, get_viewport().get_visible_rect().size / zoom, 0)
	while not _auftrag.is_empty() and _auftrag[0][0] in sicht: _arbeite()

func _process(dt: float) -> void:
	var s := _sichtfeld(); _plane(s[0], s[1])
	var t0 := Time.get_ticks_usec(); var eilig: bool = not _auftrag.is_empty() and _auftrag[0][0] in _bereich(s[0], s[1], 0)
	while not _auftrag.is_empty():
		_arbeite(); if Time.get_ticks_usec() - t0 > maxf(dt * 400000, 14000 if eilig else 5000): break
	_s = move_toward(_s, 1.0 if haus > 0 else 0.0, dt * 4)
	var z := zweit if zweit != haus else 0
	if z > 0: _alt = z
	_s2 = move_toward(_s2, 1.0 if z > 0 else 0.0, dt * 4)
	_melde_lage()

func betrete(h: int) -> void:
	if h == haus: return
	if haus > 0: _alt = haus; _s2 = _s
	if h > 0: _s = _s2 if h == _alt else 0.0
	haus = h

## Wo die Spielfigur steht und ob ein Haus sie verdeckt
func folge(p: Vector2, tief: float, zelle: Vector2i, dt: float) -> void:
	var d := deck[zelle.y * int(kopf.n) + zelle.x]
	_ei = move_toward(_ei, 1.0 if d > 0 and d != haus else 0.0, dt * 4); _ort = p; _tief = tief
var _ort := Vector2.ZERO
var _tief := 0.0

func _melde_lage() -> void:
	var neu := PackedFloat32Array([haus if haus > 0 else 0, _s, _alt, _s2, _ort.x, _ort.y - 60, _ei, _tief])
	if haus == 0: neu[1] = 0.0
	if neu == _letzte: return
	_letzte = neu; _la_bild.set_pixel(0, 0, Color(neu[0], neu[1], neu[2], neu[3])); _la_bild.set_pixel(1, 0, Color(neu[4], neu[5], neu[6], neu[7])); _la.update(_la_bild)

func offen(h: int) -> bool: return h == 0 or h == haus or (h == _alt and _s2 > .5)
