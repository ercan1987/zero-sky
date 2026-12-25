class_name Figur extends Node2D
## Eine Figur auf der Karte: Animation, Laufen, Kampfwerte.

signal angekommen
signal schritt

const BILDER := [4, 8, 5, 1, 6]
const TEMPO := [4.0, 12.0, 9.0, 3.0, 8.0]
static var _atlas := {}

var id := ""
var marke := ""
var daten := {}
var karte: Node2D
var zelle := Vector2i.ZERO
var richtung := 1
var anim := 0
var zeit := 0.0
var weg: Array[Vector2i] = []
var geschw := 4.6
var feindlich := false
var tot := false
var hp := 10
var hp_max := 10
var ap := 0
var gelaehmt := 0
var aus := false
var brennt := 0
## Getroffene Koerperzonen: arm (schwaecher), bein (langsam), auge (Runden blind)
var zonen := {}
var rolle := ""
var ist_strippe := false
var ist_begleiter := false
var flieht := false    # laeuft im Kampf davon
var phantom := false
var schwindet := false  # hat sich davongemacht
var verborgen := false # steht in einem geschlossenen Haus
var angst := false     # ist entkommen oder eingeschuechtert, redet nicht mehr
var beute: Array = []
var _bild := ""
var _tex: Texture2D
var _tex2: Texture2D
var _fr: Array
var _an: Dictionary
var _n: Array = BILDER        # Bilder je Bewegung, die neuen Figuren haben mehr
var _t: Array = TEMPO
var _mat := ShaderMaterial.new()
var _licht := Color.WHITE
var _letztes := -1
var _halt := false
var _drei: Strippenbild       # die Spielfigur ist echtes 3D aus dem Figuren-Builder

static func atlas(n: String) -> Dictionary:
	if not _atlas.has(n):
		if not FileAccess.file_exists("res://figuren/%s.json" % n): push_warning("Bild fehlt: " + n); return atlas("strippe_1")
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://figuren/%s.json" % n))
		d["tex"] = load(Daten.bild("res://figuren/" + n))
		if FileAccess.file_exists("res://figuren/%s_t.json" % n): _sterbebogen(d, n + "_t")
		_atlas[n] = d
	return _atlas[n]

## Ein zweiter Bogen mit dem Sterben: 4 ersetzt das alte Umfallen, 5 ist ein zweites, nach hinten
static func _sterbebogen(d: Dictionary, n: String) -> void:
	var e: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://figuren/%s.json" % n)); var ab: int = d.f.size()
	d["tex2"] = load("res://figuren/%s.webp" % n)
	for r in e.f: r.append(1); d.f.append(r)
	d.n = d.get("n", BILDER).duplicate(); d.t = d.get("t", TEMPO).duplicate()
	for a: String in e.an:
		while d.n.size() <= int(a): d.n.append(1); d.t.append(8.0)
		d.an[a] = ab + int(e.an[a]); d.n[int(a)] = int(e.n[0]); d.t[int(a)] = float(e.t[0])

## Das Paket mit den Sterbebildern ist eben angekommen
static func sterben_da() -> void:
	for n: String in _atlas:
		if not _atlas[n].has("tex2") and FileAccess.file_exists("res://figuren/%s_t.json" % n): _sterbebogen(_atlas[n], n + "_t")

## Beim Ortswechsel in der Welt alles vergessen, was nicht mitreist
static func vergiss() -> void:
	for n: String in _atlas.keys():
		if not n.begins_with("strippe") and not n.begins_with("kira"): _atlas.erase(n)

func setup(k: Node2D, i: String, z: Vector2i, m := "") -> void:
	karte = k; id = i; zelle = z; marke = m
	daten = Daten.FIGUREN.get(i, {})
	if Spiel.kapitel == 2 and (Daten.in_welt(k.ort) or k.ort == "see") and daten.has("grp") and i != "kira": # wer spaeter kommt, trifft auf Vorbereitete
		var st := Spiel.entschieden(); daten = daten.duplicate(); daten.hp = int(daten.hp * (1.12 + .07 * st)); daten.fert = mini(int(daten.get("fert", 50)) + 3 + st, 82)
		if daten.has("s"): daten.s = [int(daten.s[0]) + 1 + st / 3, int(daten.s[1]) + 1 + st / 2]
	hp_max = int(daten.get("hp", 20)); hp = hp_max
	beute = []
	setze_bild(daten.get("bild", "strippe_1"))
	if karte.stadt: _mat.shader = load("res://shader/figur_stadt.gdshader"); karte.stadt.versorge(_mat)
	else: _mat.shader = load("res://shader/figur.gdshader"); _mat.set_shader_parameter("tiefe", karte.tiefe)
	material = _mat
	position = karte.mitte(zelle)
	_licht = karte.lichtfarbe(zelle)
	zeit = randf() * 3
	_aktualisiere()

## Aufgabe in der Bande: aendert Name, Werte und Verhalten
func setze_rolle(r: String) -> void:
	if r == "" or not Daten.ROLLEN.has(r): return
	rolle = r; var d: Dictionary = Daten.ROLLEN[r]; daten = daten.duplicate()
	daten.n = "%s (%s)" % [daten.n, d.zusatz]; daten.u = d.u
	for k in ["wap", "ton"]: if d.has(k): daten[k] = d[k]
	if d.has("rw"): daten.rw = maxi(int(d.rw), int(daten.get("rw", 1)))
	if d.has("s") and int(daten.get("wap", 3)) > 0: var b := Spiel.entschieden() if Spiel.kapitel == 2 else 0; daten.s = [int(d.s[0]) + b / 3, int(d.s[1]) + b / 2]
	hp_max = int(hp_max * d.hp); hp = hp_max

## Neu einkleiden, wenn sich Aussehen oder Implantate geaendert haben
func kleide() -> void:
	if _drei: _drei.kleide(); queue_redraw()

func setze_bild(n: String) -> void:
	if ist_strippe:
		if _drei == null: _drei = Strippenbild.new(); add_child(_drei); _n = Strippe3D.BILDER; _t = Strippe3D.TEMPO; _an = {"0": 0, "1": 0, "2": 0, "3": 0, "4": 0}; _mat.set_shader_parameter("hell", 1.0); _mat.set_shader_parameter("fein", float(Strippenbild.FEIN)); _mat.set_shader_parameter("vormal", 1.0)
		_bild = n; _drei.waffe(int(n.get_slice("_", 1))); queue_redraw(); return
	if n == _bild: return
	_bild = n
	var a := atlas(n)
	_tex = a.tex; _tex2 = a.get("tex2"); _fr = a.f; _an = a.an; _n = a.get("n", BILDER); _t = a.get("t", TEMPO)
	_mat.set_shader_parameter("hell", 1.0 if a.has("t") else 0.0)
	queue_redraw()

func anzeigename() -> String:
	return Spiel.rufname if ist_strippe else str(daten.get("n", id))

func spiele(a: int) -> void:
	if not _an.has(str(a)): return
	if daten.has("bildk") and not ist_strippe: # im Kampf die Waffe in der Hand, sonst freie Haende
		var ernst: bool = feindlich or a == 2 or (karte and karte.kampf and karte.kampf.aktiv)
		if a < 3: setze_bild(daten.bildk if ernst else daten.bild)
	anim = a; zeit = 0; _halt = false; _letztes = -1; queue_redraw()

func dauer(a: int) -> float: return float(_n[a]) / float(_t[a])

func spiele_warte(a: int) -> void:
	spiele(a)
	await get_tree().create_timer(dauer(a)).timeout
	if anim == a and a < 4: spiele(0)

func blicke(z: Vector2i) -> void:
	var d := z - zelle
	if d == Vector2i.ZERO: return
	richtung = posmod(int(round(atan2(d.y, d.x) / (PI / 4))), 8)
	queue_redraw()

func gehe(p: Array[Vector2i]) -> void:
	weg = p.duplicate()
	if weg.is_empty(): return
	if anim != 1: spiele(1)

func halt() -> void:
	if weg.size() > 1: weg = [weg[0]]

func laeuft() -> bool:
	return not weg.is_empty()

func _process(dt: float) -> void:
	if karte.stadt and not phantom and not schwindet: modulate.a = move_toward(modulate.a, 0.0 if verborgen else 1.0, dt * 4)
	if not weg.is_empty():
		var ziel: Vector2 = karte.mitte(weg[0])
		var dz := weg[0] - zelle
		if dz != Vector2i.ZERO: richtung = posmod(int(round(atan2(dz.y, dz.x) / (PI / 4))), 8)
		# gleiches Tempo in Weltmetern, nicht in Pixeln
		var v := ziel - position
		var welt := Vector2((v.x / 48 + v.y / 24) / 2, (v.y / 24 - v.x / 48) / 2).length()
		var s := geschw * dt
		if welt <= s:
			position = ziel; zelle = weg.pop_front(); schritt.emit()
			if weg.is_empty():
				if anim == 1: spiele(0)
				angekommen.emit()
		else: position += v * (s / welt)
		_aktualisiere()
	if _verkohlt: _licht = _licht.lerp(karte.lichtfarbe(zelle) * Color(.30, .26, .24), minf(1, dt * 2)); _mat.set_shader_parameter("licht", _licht); zeit += dt; _bildwechsel(); return
	if aus: _mat.set_shader_parameter("licht", Color(.42, .45, .5)); return
	zeit += dt
	_bildwechsel()
	var l: Color = karte.lichtfarbe(zelle)
	if not l.is_equal_approx(_licht):
		_licht = _licht.lerp(l, minf(1, dt * 7)); _mat.set_shader_parameter("licht", _licht)

func _bildwechsel() -> void:
	var b := _index()
	if b == _letztes: return
	_letztes = b; queue_redraw()
	if anim == 1 and b % maxi(1, int(_n[1]) / 2) == 0 and not phantom: karte.schrittlaut(self)

func _aktualisiere() -> void:
	_mat.set_shader_parameter("schluessel", (position.y - karte.HOEHE / 2) / 24.0)
	_mat.set_shader_parameter("licht", _licht)
	_mat.set_shader_parameter("durchblick", .38 if ist_strippe or ist_begleiter or feindlich else .2)

func saum(c: Color) -> void:
	_mat.set_shader_parameter("saum", c)

func _index() -> int:
	var n: int = _n[anim]
	var tempo: float = _t[anim] * (geschw / 4.6 if anim == 1 else 1.0)
	var b := int(zeit * tempo)
	return mini(b, n - 1) if anim >= 2 else b % n

func _rahmen() -> Array:
	var a := anim if _an.has(str(anim)) else 0
	return _fr[int(_an[str(a)]) + richtung * int(_n[a]) + mini(_index(), int(_n[a]) - 1)]

func rahmen_rect() -> Rect2:
	if _drei: return Rect2(position + (Vector2(-80, -60) if tot else Vector2(-40, -142)), Vector2(160, 90) if tot else Vector2(80, 160))
	var f := _rahmen()
	return Rect2(position + Vector2(f[4], f[5]), Vector2(f[2], f[3]))

func getroffen_von_maus(p: Vector2) -> bool:
	if daten.has("fass"): return visible and not tot and Rect2(position + Vector2(-28, -66), Vector2(56, 80)).has_point(p)
	if tot: return position.distance_to(p) < 52
	var dreibein := _bild.begins_with("drohne"); var h := 95.0 if id == "krabbe" else (170.0 if dreibein else 118.0)
	var b := 60.0 if id == "krabbe" or dreibein else 26.0
	return Rect2(position + Vector2(-b, -h), Vector2(2 * b, h + 12)).has_point(p)

## Punkt knapp ueber dem Kopf, fuer Schild und Lebensbalken
func scheitel() -> Vector2:
	return Vector2(position.x, minf(rahmen_rect().position.y, position.y - 40) - 8)

func _draw() -> void:
	if _drei: _drei.stelle(anim, _index(), richtung); draw_texture_rect(_drei.get_texture(), Strippenbild.FELD, false); return
	if _tex == null: return
	var f := _rahmen()
	draw_texture_rect_region(_tex2 if f.size() > 6 else _tex, Rect2(f[4], f[5], f[2], f[3]), Rect2(f[0], f[1], f[2], f[3]))

var _verkohlt := false
## Wo der Rumpf aufliegt, wenn jemand am Boden liegt
func mitte_am_boden() -> Vector2:
	if _drei: return position + Vector2(0, -6)
	var a := anim if _an.has(str(anim)) else 0; var f: Array = _fr[int(_an[str(a)]) + richtung * int(_n[a]) + int(_n[a]) - 1]
	return position + Vector2(f[4] + f[2] * .47, f[5] + f[3] * .56)

## von: woher es kam. hart: mit Wucht. feuer: verbrannt
func sterbe(von: Figur = null, hart := false, feuer := false) -> void:
	var lebte := not tot
	tot = true; hp = 0; weg.clear(); saum(Color(0, 0, 0, 0)); _verkohlt = feuer
	if not ist_strippe and _tex2 == null: var b := _bild; _bild = ""; setze_bild(b)
	var a := 4
	if _an.has("5"):
		var vorn := true
		if von and von != self: var d := posmod(int(round(atan2(von.zelle.y - zelle.y, von.zelle.x - zelle.x) / (PI / 4))) - richtung, 8); vorn = d in [0, 1, 7] or (d in [2, 6] and randi() % 2 == 0)
		a = 5 if vorn and not feuer else 4
	spiele(a)
	if karte == null or not lebte: return
	if von and von != self and not karte.kampf.schnell: # der Treffer reisst ihn ein Stueck mit
		var w := (position - von.position).normalized() * (26.0 if hart else 11.0) * Vector2(1, .6)
		if karte.begehbar(karte.zelle_bei(position + w * 1.6)): create_tween().tween_property(self, "position", position + w, .42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	karte.lass_liegen(self, dauer(a), hart)

## Er steht wieder auf (Ring, Begleiter)
func steh_auf() -> void:
	tot = false; _verkohlt = false; karte.heb_auf(self); position = karte.mitte(zelle); spiele(0)
