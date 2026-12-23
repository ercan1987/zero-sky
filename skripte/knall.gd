class_name Knall extends Node2D
## Explosion: Blitz, Feuerball, Funken
var _t := 0.0
var _f: Array = []

func _ready() -> void:
	z_index = 48; var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; material = m
	for i in 26: _f.append([Vector2.from_angle(randf() * TAU) * randf_range(160, 420) * Vector2(1, .6) + Vector2(0, -140), randf_range(.5, 1.0)])

func _process(dt: float) -> void:
	_t += dt; queue_redraw()
	if _t > 1.1: queue_free()

func _draw() -> void:
	var a := clampf(1 - _t / .55, 0, 1); var r := 60 + 190 * (1 - pow(1 - minf(_t / .5, 1), 3))
	for i in 6: draw_circle(Vector2(0, -_t * 60), r * (1 - i * .15), Color(1, .3 + i * .12, .05 + i * .1, .16 * a))
	draw_arc(Vector2.ZERO, r * 1.5, 0, TAU, 48, Color(1, .8, .5, .5 * a * a), 6, true)
	for f in _f:
		var q: float = _t / f[1]
		if q < 1: var p: Vector2 = f[0] * _t + Vector2(0, 260 * _t * _t); draw_line(p, p - f[0] * .05, Color(1, .75 - q * .4, .3, 1 - q), 3)
