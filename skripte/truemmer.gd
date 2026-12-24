class_name Truemmer extends Node2D
## Ausgebrannte Drohnen, die nach dem Loslassen vom Himmel fallen. "menge" ist die Zahl pro Sekunde.
var menge := 0.0
var _l: Array = []
var _t := 0.0

func _ready() -> void: z_index = 45

func _process(dt: float) -> void:
	if menge <= 0 and _l.is_empty(): return
	_t -= dt * menge
	if _t < 0 and menge > 0:
		_t = randf_range(.5, 1.5); var k := get_viewport().get_canvas_transform().affine_inverse() * (get_viewport_rect().size / 2); var z := k + Vector2(randf_range(-1300, 1300), randf_range(-800, 900)); var h := randf_range(700, 1100)
		_l.append({"z": z, "h": h, "h0": h, "v": randf_range(420, 640), "x": randf_range(-.35, .35), "r": randf(), "aus": 0.0})
	for e in _l:
		if e.h > 0:
			e.h -= e.v * dt
			if e.h <= 0: e.h = 0.0; e.aus = 1.0; if randf() < .35: Ton.fx("boje", -26)
		else: e.aus -= dt * 1.6
	_l = _l.filter(func(e): return e.h > 0 or e.aus > 0); queue_redraw()

func _draw() -> void:
	for e in _l:
		if e.h > 0:
			var p: Vector2 = e.z + Vector2(e.x * e.h, -e.h)
			for i in 7: draw_line(p + Vector2(e.x, -1) * i * 16, p + Vector2(e.x, -1) * (i + 1) * 16, Color(1, .62 - i * .05, .28, .75 * (1 - i / 7.0)), 3.5 - i * .4, true)
			draw_circle(p, 3.6, Color(1, .92, .75))
		else: draw_arc(e.z, 10 + 46 * (1 - e.aus), 0, TAU, 28, Color(Stil.WASSER, e.aus * .6), 2.5, true)
