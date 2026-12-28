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
	if k.wurf != "" and (not k.aktiv or k.am_zug == karte.strippe and not k.beschaeftigt): # wohin es fliegt und wen es erwischt
		var z: Vector2i = karte.schwebt.zelle if karte.schwebt is Figur else karte.zelle_bei(karte.get_global_mouse_position()); var ok := k.wurf_reicht(z)
		for q: Vector2i in (k.wurffeld(k.wurf, z) if ok else [z]): draw_colored_polygon(_raute(q, .46), Color(Stil.KORALLE if ok else Stil.GRAU, .38))
		draw_set_transform(karte.strippe.position, 0, Vector2(1, .5)); draw_arc(Vector2.ZERO, (Waffen.reich() + .5) * 68, 0, TAU, 90, Color(Stil.SALZ, .35), 2.5, true); draw_set_transform(Vector2.ZERO)
	if k.aktiv:
		var gefahr := {} # angekuendigte Schlaege: Wer hier stehen bleibt, bekommt sie ab
		for f in karte.figuren:
			if f.tot or not (f.has_meta("lad") or f.has_meta("ziel")): continue
			var m: Vector2i = f.zelle if f.has_meta("lad") else f.get_meta("ziel"); var weit := 3.2 if f.has_meta("lad") else 1.5
			for j in range(-3, 4): for i in range(-3, 4): var q := m + Vector2i(i, j); if Karte.abstand(q, m) <= weit and karte.begehbar(q): gefahr[q] = true
		for q: Vector2i in gefahr: draw_colored_polygon(_raute(q, .47), Color(Stil.KORALLE, .42 + .14 * sin(Time.get_ticks_msec() * .006)))
		if k.am_zug == karte.strippe and not k.beschaeftigt:
			for z: Vector2i in k.reichweite:
				if gefahr.has(z): continue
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
		if Spiel.schleicht: _ring(karte.strippe.position, 38, Color(Stil.WASSER, .7), 2); _blicke()

## Beim Schleichen: wohin die Leute sehen
func _blicke() -> void:
	for f in karte.figuren:
		if f.verborgen or not f.visible or not (Beute.mensch(f) or (f.feindlich and not f.tot and not f.aus)) or Karte.abstand(f.zelle, karte.strippe.zelle) > 15: continue
		var c := Beute.bemerkt(karte, f); var fa := Stil.KORALLE if c > 50 or f.feindlich else (Stil.SENF if c > 15 else Stil.SALZ); var p := PackedVector2Array([f.position]); var w := f.richtung * PI / 4
		for i in 13:
			var a := w + lerpf(-1.1, 1.1, i / 12.0); var weit := 0.0; var v := Vector2.from_angle(a) # bis zur naechsten Wand
			while weit < 7.0:
				var z := f.zelle + Vector2i((v * (weit + .7)).round()); var we := karte.wert(z)
				if we == 3 or we == 1 and weit > 1.0: break
				weit += .7
			p.append(f.position + Vector2((v.x - v.y) * 48, (v.x + v.y) * 24) * maxf(weit, .5))
		if Geometry2D.triangulate_polygon(p).is_empty(): continue
		draw_colored_polygon(p, Color(fa, .10 if c <= 15 else .17)); p.append(f.position); draw_polyline(p, Color(fa, .30), 1.5, true)
