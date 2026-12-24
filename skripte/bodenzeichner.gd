class_name Bodenzeichner extends Node2D
## Zeichnet Laufweite, Weg, Zielkreise und Namensschilder auf den Boden.
var karte: Karte
var _m := Vector2i(-1, -1)
var _mt := 0.0

func markiere(z: Vector2i) -> void:
	_m = z; _mt = .6

func _process(dt: float) -> void:
	_mt = maxf(0, _mt - dt); queue_redraw()

func _raute(z: Vector2i, g := .5) -> PackedVector2Array:
	var c := karte.mitte(z)
	return PackedVector2Array([c + Vector2(0, -48) * g, c + Vector2(96, 0) * g, c + Vector2(0, 48) * g, c + Vector2(-96, 0) * g])

func _ring(c: Vector2, r: float, f: Color, w := 2.5) -> void:
	draw_set_transform(c, 0, Vector2(1, .5)); draw_arc(Vector2.ZERO, r, 0, TAU, 40, f, w, true); draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	if karte == null or karte.strippe == null: return
	var k := karte.kampf
	if k.aktiv:
		if k.am_zug == karte.strippe and not k.beschaeftigt:
			for z: Vector2i in k.reichweite:
				draw_colored_polygon(_raute(z, .46), Color(.33, .9, .85, .24 if k.reichweite[z] <= k.am_zug.ap - Kampf.waffe_ap() else .11))
			for z: Vector2i in k.schutzfelder: # halber Schild: Schuetzen treffen dich dort schlechter
				var c := karte.mitte(z); draw_polyline([c + Vector2(-9, -6), c + Vector2(-9, 2), c + Vector2(0, 9), c + Vector2(9, 2), c + Vector2(9, -6), c + Vector2(-9, -6)], Color(Stil.SALZ, .6), 2, true)
			for z in k.wegvorschau: draw_colored_polygon(_raute(z, .3), Color(Stil.SENF, .75))
		for f in karte.figuren:
			if f.tot or f.angst or not f.visible or f.verborgen: continue
			if f.feindlich: _ring(f.position, 40, Color(Stil.SENF if f.flieht else Stil.KORALLE, .9), 3)
			elif f == karte.strippe or f.ist_begleiter: _ring(f.position, 40, Color(Stil.WASSER, .9), 3)
			if f == k.am_zug: _ring(f.position, 48 + sin(Time.get_ticks_msec() * .006) * 3, Color(Stil.SENF, .95), 4)
	else:
		if _mt > 0: _ring(karte.mitte(_m), 14 + 40 * _mt, Color(Stil.SALZ, _mt * 1.4), 3)
		if Spiel.schleicht: _ring(karte.strippe.position, 38, Color(Stil.WASSER, .7), 2)
