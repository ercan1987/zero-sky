class_name Fund extends Node2D
## Etwas Brauchbares am Boden. Man hebt es im Vorbeigehen auf.
var nr: Variant
var zelle := Vector2i.ZERO
var ding := ""
var menge := 1
var haus := 0
var verborgen := false
var nah := false
var _t := randf() * 6
var _bild: Texture2D

static func neu(k: Karte, e: Array) -> Fund:
	var f := Fund.new(); f.nr = e[0]; f.zelle = e[1]; f.ding = e[2]; f.menge = e[3]; f.haus = k.haus_bei(f.zelle); f.position = k.mitte(f.zelle); f._bild = load(Daten.icon(f.ding)); return f

func anzeigename() -> String:
	return (Ausbau.TOVE[ding][0] if Ausbau.TOVE.has(ding) else str(Daten.GEGENSTAENDE[ding].n)) + (" ×%d" % menge if menge > 1 else "")

func getroffen(p: Vector2) -> bool: return visible and not verborgen and Rect2(position + Vector2(-26, -44), Vector2(52, 60)).has_point(p)

func _process(dt: float) -> void:
	_t += dt; modulate.a = move_toward(modulate.a, 0.0 if verborgen else 1.0, dt * 4); visible = modulate.a > .01
	if visible: queue_redraw()

func _draw() -> void:
	var tove := Ausbau.TOVE.has(ding); var c := Stil.SENF if tove or ding == "spiegelkern" else Stil.WASSER; var p := .5 + .5 * sin(_t * 2.6)
	draw_set_transform(Vector2(0, 2), 0, Vector2(1, .5))
	draw_circle(Vector2.ZERO, 21, Color(0, 0, 0, .34)); draw_arc(Vector2.ZERO, 22 + 3 * p, 0, TAU, 28, Color(c, (.75 if nah else .32) + .2 * p), 2.0, true)
	draw_set_transform(Vector2.ZERO)
	var g := 44.0 if tove or ding == "spiegelkern" else 38.0
	draw_texture_rect(_bild, Rect2(-g / 2, -g + 9 - (2.5 * p if tove else 0.0), g, g), false, Color(.86, .9, .95))
