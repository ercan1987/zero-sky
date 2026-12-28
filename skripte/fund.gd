class_name Fund extends Node2D
## Etwas Brauchbares, das herumliegt: flach auf dem Boden, im Licht des Ortes, ohne Schein und ohne Schweben.
var nr: Variant
var zelle := Vector2i.ZERO
var ding := ""
var menge := 1
var haus := 0
var verborgen := false
var hell := false
var fremd := false
var _dreh := 0.0
var _bild: Texture2D
var _farbe := Color.WHITE
var _blitz := randf() * 9.0

static func neu(k: Karte, e: Array) -> Fund:
	var f := Fund.new(); f.nr = e[0]; f.zelle = e[1]; f.ding = e[2]; f.menge = e[3]; f.haus = k.haus_bei(f.zelle); f.position = k.mitte(f.zelle) + Vector2((hash(str(e)) % 20) - 10, (hash(str(e) + "y") % 10) - 5); f._bild = load(Daten.icon(f.ding)); f._dreh = float(hash(str(e) + "d") % 100) / 100.0 * 1.6 - .8
	var l := k.lichtfarbe(f.zelle); f._farbe = Color(clampf(l.r * .8 + .1, .2, .95), clampf(l.g * .8 + .1, .2, .95), clampf(l.b * .8 + .1, .2, .95)); return f

func anzeigename() -> String:
	return (Ausbau.TOVE[ding][0] if Ausbau.TOVE.has(ding) else str(Daten.GEGENSTAENDE[ding].n)) + (" ×%d" % menge if menge > 1 else "")

func getroffen(p: Vector2) -> bool: return visible and not verborgen and Rect2(position + Vector2(-22, -16), Vector2(44, 32)).has_point(p)

func _process(dt: float) -> void:
	_blitz = fposmod(_blitz + dt, 9.0); modulate.a = move_toward(modulate.a, 0.0 if verborgen else 1.0, dt * 4); visible = modulate.a > .01
	if visible: queue_redraw()

func _draw() -> void:
	var g := 34.0 if Ausbau.TOVE.has(ding) else 30.0
	draw_set_transform(Vector2(2, 3), 0, Vector2(1, .5)); draw_circle(Vector2.ZERO, g * .42, Color(0, 0, 0, .30))
	var t := Transform2D(_dreh, Vector2.ZERO).scaled(Vector2(1, .56)); draw_set_transform_matrix(t)
	if hell: for v: Vector2 in [Vector2(2, 0), Vector2(-2, 0), Vector2(0, 3), Vector2(0, -3)]: draw_texture_rect(_bild, Rect2(Vector2(-g / 2, -g / 2) + v, Vector2(g, g)), false, Color(Stil.ROT if fremd else Stil.SENF, .9) * 3.0)
	draw_texture_rect(_bild, Rect2(-g / 2, -g / 2, g, g), false, _farbe); draw_set_transform(Vector2.ZERO)
	if _blitz < .5: # ab und zu faengt es ein wenig Licht
		var s := sin(_blitz / .5 * PI); var p := Vector2(g * .16, -g * .12)
		draw_line(p - Vector2(5 * s, 0), p + Vector2(5 * s, 0), Color(1, 1, 1, .7 * s), 1.2, true); draw_line(p - Vector2(0, 5 * s), p + Vector2(0, 5 * s), Color(1, 1, 1, .7 * s), 1.2, true)
