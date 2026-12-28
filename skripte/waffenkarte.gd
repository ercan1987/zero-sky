class_name Waffenkarte extends Button
## Die Waffe in der Hand. Ein Klick darauf macht scharf: danach laesst sich jede Person angreifen.
var hud: Hud
var _bild: TextureRect
var _w: Dictionary

func _ready() -> void:
	custom_minimum_size = Vector2(302, 116); focus_mode = FOCUS_NONE; mouse_default_cursor_shape = CURSOR_POINTING_HAND
	for s in ["normal", "hover", "pressed", "disabled", "focus"]: add_theme_stylebox_override(s, StyleBoxEmpty.new())
	_bild = Stil.bild("", 100); _bild.position = Vector2(8, 8); _bild.size = Vector2(100, 100); add_child(_bild)
	mouse_entered.connect(queue_redraw); mouse_exited.connect(queue_redraw)

func frisch() -> void:
	_w = Waffen.akt(); _w.s = Waffen.schaden()
	_bild.texture = load(Daten.icon(Spiel.waffe)) if Spiel.waffe != "faust" else null
	queue_redraw()

func _draw() -> void:
	if _w.is_empty() or not is_instance_valid(hud.karte): return
	var k := hud.karte.kampf; var scharf := hud.karte.zielen; var hack := k.art == "hacken"
	var aktiv := not k.aktiv or k.am_zug == hud.karte.strippe
	var c := Stil.KORALLE if scharf else Stil.WASSER; var g := Color("151f2b") if not scharf else Color("3a1229")
	if is_hovered(): g = g.lightened(.07)
	draw_style_box(Stil.kasten(g, 12), Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(4, 4, 108, size.y - 8), Color(0, 0, 0, .28))
	var r := PackedVector2Array([Vector2(1, 1), Vector2(size.x - 16, 1), Vector2(size.x - 1, 16), Vector2(size.x - 1, size.y - 1), Vector2(16, size.y - 1), Vector2(1, size.y - 16), Vector2(1, 1)])
	draw_polyline(r, Color(c, .95 if scharf or is_hovered() else .45), 2.5 if scharf else 1.6, true)
	if Spiel.waffe == "faust" and not hack: draw_set_transform(Vector2(26, 26), 0, Vector2(2.4, 2.4)); Aktionsknopf.zeichne(self, "normal", Stil.GRAU); draw_set_transform(Vector2.ZERO)
	_bild.modulate.a = .25 if hack else (1.0 if aktiv else .5)
	if hack: draw_set_transform(Vector2(26, 26), 0, Vector2(2.4, 2.4)); Aktionsknopf.zeichne(self, "hacken", Stil.WASSER); draw_set_transform(Vector2.ZERO)
	var x := 122.0
	draw_string(Stil.fett, Vector2(x, 30), "Cortexlink" if hack else str(_w.n), HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 8, 24, Stil.SALZ)
	var z := "Hacken %d" % Spiel.fert("hacken") if hack else "Schaden %d bis %d" % [_w.s[0], _w.s[1]]
	draw_string(Stil.eng, Vector2(x, 54), z, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("b9c7d3"))
	var y := "%d AP  ·  %s" % [k.angriff_ap(), ("Reichweite %d" % (Kampf.HACK_RW if hack else int(_w.rw))) if hack or _w.f == "schiessen" else ("Nahkampf" if int(_w.rw) < 2 else "Nahkampf, %d Felder" % _w.rw)]
	draw_string(Stil.eng, Vector2(x, 75), y, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("b9c7d3"))
	if _w.has("mun") and not hack:
		var n := int(Spiel.inv.get(_w.mun, 0)); var t := str(n); var b := maxf(30, Stil.eng_fett.get_string_size(t, 0, -1, 20).x + 12)
		draw_rect(Rect2(108 - b, size.y - 32, b, 24), Color(Stil.TINTE, .85)); draw_string(Stil.eng_fett, Vector2(108 - b, size.y - 13), t, HORIZONTAL_ALIGNMENT_CENTER, b, 20, Stil.KORALLE if n == 0 else Stil.SENF)
	var a := "%s werfen" % Daten.GEGENSTAENDE[k.wurf].n if k.wurf != "" else "Ziel wählen …" if scharf else "Angreifen"; var br := size.x - x - 10
	draw_style_box(Stil.kasten(Stil.KORALLE if scharf else (Stil.KORALLE.darkened(.35) if is_hovered() else Stil.KORALLE.darkened(.55)), 4), Rect2(x, 84, br, 25))
	draw_string(Stil.eng_fett, Vector2(x + 10, 103), a, HORIZONTAL_ALIGNMENT_LEFT, br - 14, 19, Color.WHITE)
	if k.wurf == "": draw_string(Stil.eng, Vector2(x + br - 18, 102), "A", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(1, 1, 1, .7))
