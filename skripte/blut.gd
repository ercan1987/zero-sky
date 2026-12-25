class_name Blut extends Node2D
## Alles, was am Boden zurueckbleibt: Lachen, die langsam groesser werden, Spritzer, Tropfspuren. Bei Maschinen Oel, bei Kaefern Saft.
const HOECHSTENS := 220
var karte: Karte
var _bild: Texture2D = preload("res://bilder/blut.png")
var _flecken: Array = []       # [Lage, Ausschnitt, Groesse, Drehung, Farbe, Stand, Ziel, Tempo, Wartezeit]
var _luft: Spritzer

func bereite(k: Karte) -> void:
	karte = k; var m := ShaderMaterial.new(); material = m
	if k.stadt: m.shader = load("res://shader/blut_stadt.gdshader"); k.stadt.versorge(m)
	else: m.shader = load("res://shader/blut.gdshader"); m.set_shader_parameter("tiefe", k.tiefe)
	m.set_shader_parameter("hoehe", float(k.HOEHE))
	_luft = Spritzer.new(); _luft.blut = self; _luft.z_index = 5; add_child(_luft)

func _process(dt: float) -> void:
	var neu := false
	for f in _flecken:
		if f[8] > 0: f[8] -= dt; continue
		if f[5] < f[6]: f[5] = minf(f[6], f[5] + maxf((f[6] - f[5]) * f[7], .012) * dt); neu = true
	if neu: queue_redraw()

func _draw() -> void:
	for f in _flecken:
		if f[8] > 0 or f[5] <= .01: continue
		draw_set_transform_matrix(Transform2D(0, f[0]) * Transform2D(Vector2(1, 0), Vector2(0, .5), Vector2.ZERO) * Transform2D(f[3], Vector2.ZERO))
		draw_texture_rect_region(_bild, Rect2(-f[2] / 2, f[2]), f[1], Color(f[4], f[5]))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func fleck(p: Vector2, feld: Rect2, gr: float, dreh: float, farbe: Color, ziel := 1.0, tempo := 0.0, warte := 0.0) -> void:
	var l: Color = karte.lichtfarbe(karte.zelle_bei(p)); var c := Color(farbe.r * l.r, farbe.g * l.g, farbe.b * l.b)
	_flecken.append([p, feld, Vector2(gr, gr), dreh, c, 0.0 if tempo > 0 else ziel, ziel, tempo, warte])
	if _flecken.size() > HOECHSTENS:
		for i in _flecken.size(): if _flecken[i][7] == 0.0: _flecken.remove_at(i); break
	queue_redraw()

static func _wurf(i: int) -> Rect2: return Rect2(256 * (i % 4), 512 + 256 * (i / 4), 256, 256)

## Fester Boden? Auf Wasser und jenseits der Kante bleibt nichts haften
func _trocken(p: Vector2) -> bool: var z := karte.zelle_bei(p); return karte.begehbar(z) and karte.wert(z) != 2

func spritzer(p: Vector2, id: String, gr := 60.0) -> void:
	if not _trocken(p): return
	fleck(p, _wurf(randi() % 8), gr, randf() * TAU, Wesen.blut(id)[1], randf_range(.6, 1.0))

func tropfen(p: Vector2, id: String) -> void: spritzer(p + Vector2(randf_range(-9, 9), randf_range(-4, 4)), id, randf_range(16, 30))

## Wer getroffen wird, blutet vom Schlag weg
func treffer(z: Figur, von: Vector2, stark: float) -> void:
	var weg := z.position - von; weg = (weg * Vector2(1, 2)).normalized() if weg.length() > 1 else Vector2.from_angle(randf() * TAU)
	var a := Wesen.art(z.id); var masch := a == "maschine" or a == "falke"
	_luft.wirf(z.position, 62.0 if a in ["mensch", "maschine", "falke"] else 34.0, weg, int(7 + 13 * stark), z.id, masch)
	if stark > .55 and _trocken(z.position + weg * Vector2(1, .5) * 100) and _trocken(z.position + weg * Vector2(1, .5) * 45):
		var f := Rect2(1536 + 256 * (randi() % 2), 512 + 256 * (randi() % 2), 256, 256); var gr := 90 + 90 * stark
		fleck(z.position + weg * Vector2(1, .5) * gr * .42, f, gr, weg.angle(), Wesen.blut(z.id)[1])

## Die Lache unter einem Toten. trocken: er liegt schon eine Weile
func lache(z: Figur, gross := 1.0, trocken := 0.0) -> void:
	var c: Array = Wesen.blut(z.id); var f := (c[1] as Color).lerp(c[0], .30); var nass := karte.wert(z.zelle) == 2; var p := z.mitte_am_boden()
	if trocken > 0: f = f.lerp(Color(.09, .035, .022) if Wesen.art(z.id) in ["mensch", "hund", "katze", "affe", "molch", "kaiman"] else c[0], minf(trocken, .85))
	var gr: float = {"mensch": 196.0, "hund": 168.0, "katze": 200.0, "affe": 130.0, "kaiman": 220.0, "krabbe": 190.0, "maschine": 200.0}.get(Wesen.art(z.id), 170.0) * gross
	var r := RandomNumberGenerator.new(); r.seed = hash(z.marke + z.id)
	var feld := Rect2(1024, 512, 512, 512) if nass else Rect2(512 * (r.randi() % 4), 0, 512, 512)
	fleck(p, feld, gr * (1.5 if nass else 1.0), r.randf() * TAU, f, r.randf_range(.86, 1.0), .0 if trocken > 0 else .34, 0.0 if trocken > 0 else .55)

func brandfleck(p: Vector2) -> void: fleck(p, Rect2(1024, 512, 512, 512), 330, randf() * TAU, Color(.035, .032, .03), 1.0, .9)

func funken(p: Vector2, n := 14) -> void: _luft.wirf(p, 60, Vector2.ZERO, n, "", true)

## Tropfen und Funken in der Luft. Tropfen hinterlassen beim Aufkommen einen Fleck
class Spritzer extends Node2D:
	var blut: Blut
	var _t: Array = []         # [Ort am Boden, Hoehe, Tempo am Boden, Tempo hoch, Farbe, Dicke, Wer, Funke]
	func wirf(p: Vector2, h: float, weg: Vector2, n: int, id: String, maschine: bool) -> void:
		for i in n:
			var fu := maschine and (id == "" or i % 3 != 0)
			var v := weg.rotated(randfn(0, .5)) * randf_range(20, 210) * Vector2(1, .5) + Vector2.from_angle(randf() * TAU) * randf_range(0, 70 if weg != Vector2.ZERO else 190) * Vector2(1, .5)
			_t.append([p, h * randf_range(.7, 1.25), v * (1.5 if fu else 1.0), randf_range(20, 190), Color(1, randf_range(.55, .85), .3) if fu else (Wesen.blut(id)[1] as Color) * blut.karte.lichtfarbe(blut.karte.zelle_bei(p)), randf_range(1.2, 2.2) if fu else randf_range(1.6, 4.6), id, fu])
	func _process(dt: float) -> void:
		if _t.is_empty(): return
		var rest: Array = []
		for d in _t:
			d[0] += d[2] * dt; d[1] += d[3] * dt; d[3] -= 620 * dt
			if d[1] > 0: rest.append(d)
			elif d[7]: if randf() < .45: d[1] = .5; d[3] = randf_range(30, 90); d[2] *= .5; d[5] *= .7; rest.append(d)
			elif randf() < .75: blut.spritzer(d[0], d[6], d[5] * randf_range(5, 11))
		_t = rest; queue_redraw()
	func _draw() -> void:
		for d in _t:
			var p: Vector2 = d[0] - Vector2(0, d[1]); var v := Vector2(d[2].x, d[2].y - d[3]) * (.030 if d[7] else .018)
			if d[7]: draw_line(p, p - v, d[4], d[5])
			else: draw_line(p, p - v, Color(d[4], .92), d[5]); draw_circle(p, d[5] * .62, Color(d[4], .95))
