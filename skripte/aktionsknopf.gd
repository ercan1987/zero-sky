class_name Aktionsknopf extends Button
## Knopf der Aktionsleiste: Zeichen, Beschriftung, Taste. Leuchtet, wenn er an ist.
var zeichen := ""
var taste := ""
var titel := ""
var unter := ""
var an := false:
	set(v): an = v; queue_redraw()
var farbe := Stil.WASSER
var _t := 0.0

static func neu(z: String, t: String, k: String, f: Callable, gr := Vector2(104, 54)) -> Aktionsknopf:
	var b := Aktionsknopf.new(); b.zeichen = z; b.titel = t; b.taste = k; b.custom_minimum_size = gr; b.focus_mode = FOCUS_NONE
	for s in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b.pressed.connect(func(): Ton.fx("klick", -10)); b.pressed.connect(f)
	b.mouse_entered.connect(b.queue_redraw); b.mouse_exited.connect(b.queue_redraw)
	return b

func setze(t: String, u := "") -> void:
	if t != titel or u != unter: titel = t; unter = u; queue_redraw()

func _draw() -> void:
	var h := is_hovered() and not disabled; var c := farbe if not disabled else Color("46545f")
	var g := Stil.EMAILLE_HELL if not disabled else Color("121a24")
	if an: g = farbe.darkened(.55)
	if h: g = g.lightened(.10)
	if button_pressed or (h and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)): g = g.darkened(.2)
	draw_style_box(Stil.kasten(g, 6), Rect2(Vector2.ZERO, size))
	draw_rect(Rect2(0, size.y - 3, size.x - 8, 3), Color(c, 1.0 if an else (.75 if h else .28)))
	var tf := Stil.SALZ if not disabled else Color("5d6c78"); var x := 12.0
	if zeichen != "":
		draw_set_transform(Vector2(10, size.y / 2 - 13)); zeichne(self, zeichen, c if not an else Color.WHITE); draw_set_transform(Vector2.ZERO); x = 41
	var y := size.y / 2 + (7.0 if unter == "" else -1.0)
	draw_string(Stil.eng_fett, Vector2(x, y), titel, HORIZONTAL_ALIGNMENT_LEFT, -1, 21 if titel.length() < 10 else 20, tf)
	if unter != "": draw_string(Stil.eng, Vector2(x, y + 19), unter, HORIZONTAL_ALIGNMENT_LEFT, size.x - x - 4, 17, Color(c, .95))
	if taste != "":
		var b := Stil.eng.get_string_size(taste, 0, -1, 15).x; draw_string(Stil.eng, Vector2(size.x - b - 7, 15), taste, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Stil.GRAU if not disabled else Color("3c4853"))

## Strichzeichen, 26 x 26
static func zeichne(k: CanvasItem, z: String, c: Color) -> void:
	var w := 2.2
	match z:
		"tasche":
			k.draw_polyline([Vector2(3, 9), Vector2(23, 9), Vector2(21, 24), Vector2(5, 24), Vector2(3, 9)], c, w, true); k.draw_arc(Vector2(13, 9), 6, PI, TAU, 14, c, w, true); k.draw_line(Vector2(10, 15), Vector2(16, 15), c, w, true)
		"werte":
			for i in 3: k.draw_line(Vector2(3, 6 + i * 7), Vector2(23, 6 + i * 7), Color(c, .45), w, true); k.draw_circle(Vector2([16, 8, 19][i], 6 + i * 7), 3.4, c)
		"auftrag":
			k.draw_polyline([Vector2(5, 3), Vector2(17, 3), Vector2(22, 8), Vector2(22, 24), Vector2(5, 24), Vector2(5, 3)], c, w, true)
			for i in 3: k.draw_line(Vector2(9, 11 + i * 4.5), Vector2(18, 11 + i * 4.5), c, 1.6, true)
		"schleichen":
			k.draw_arc(Vector2(13, 20), 13, PI * 1.22, PI * 1.78, 18, c, w, true); k.draw_arc(Vector2(13, 6), 13, PI * .22, PI * .78, 18, c, w, true); k.draw_circle(Vector2(13, 13), 3.2, c); k.draw_line(Vector2(4, 24), Vector2(22, 3), c, w, true)
		"heilen":
			k.draw_rect(Rect2(3, 6, 20, 17), c, false, w); k.draw_line(Vector2(13, 10), Vector2(13, 19), c, 3.4); k.draw_line(Vector2(8.5, 14.5), Vector2(17.5, 14.5), c, 3.4); k.draw_line(Vector2(9, 3), Vector2(17, 3), c, w)
		"wechseln":
			k.draw_line(Vector2(4, 9), Vector2(20, 9), c, w, true); k.draw_polyline([Vector2(15, 4), Vector2(21, 9), Vector2(15, 14)], c, w, true); k.draw_line(Vector2(22, 18), Vector2(6, 18), c, w, true); k.draw_polyline([Vector2(11, 13), Vector2(5, 18), Vector2(11, 23)], c, w, true)
		"plan":
			k.draw_polyline([Vector2(3, 6), Vector2(9.5, 3), Vector2(16.5, 6), Vector2(23, 3), Vector2(23, 20), Vector2(16.5, 23), Vector2(9.5, 20), Vector2(3, 23), Vector2(3, 6)], c, w, true); k.draw_line(Vector2(9.5, 3), Vector2(9.5, 20), Color(c, .6), 1.6, true); k.draw_line(Vector2(16.5, 6), Vector2(16.5, 23), Color(c, .6), 1.6, true)
		"menue":
			for i in 3: k.draw_line(Vector2(4, 6 + i * 7), Vector2(22, 6 + i * 7), c, 2.6)
		"zeigen":
			k.draw_arc(Vector2(11, 11), 7.5, 0, TAU, 24, c, w, true); k.draw_line(Vector2(16.5, 16.5), Vector2(23, 23), c, 3.4, true)
		"weiter":
			k.draw_polyline([Vector2(4, 4), Vector2(13, 13), Vector2(4, 22)], c, 3, true); k.draw_polyline([Vector2(13, 4), Vector2(22, 13), Vector2(13, 22)], c, 3, true)
		"ziel":
			k.draw_arc(Vector2(13, 13), 8.5, 0, TAU, 28, c, w, true); k.draw_circle(Vector2(13, 13), 2, c)
			for i in 4: var v := Vector2.from_angle(i * PI / 2); k.draw_line(Vector2(13, 13) + v * 6, Vector2(13, 13) + v * 13, c, w, true)
		"umsehen": k.draw_arc(Vector2(11, 11), 7.5, 0, TAU, 28, c, w, true); k.draw_line(Vector2(16.5, 16.5), Vector2(23, 23), c, 3.2, true)
		"normal": k.draw_line(Vector2(5, 21), Vector2(21, 5), c, 3, true); k.draw_line(Vector2(5, 13), Vector2(13, 21), c, w, true)
		"gezielt": k.draw_arc(Vector2(13, 13), 9, 0, TAU, 28, c, w, true); k.draw_arc(Vector2(13, 13), 4, 0, TAU, 18, c, w, true); k.draw_circle(Vector2(13, 13), 1.6, c)
		"zug_stange", "spezial": k.draw_polyline([Vector2(15, 2), Vector2(6, 14), Vector2(13, 14), Vector2(10, 24), Vector2(20, 11), Vector2(13, 11), Vector2(15, 2)], c, w, true)
		"zug_faust": k.draw_line(Vector2(3, 23), Vector2(23, 23), c, w, true); k.draw_circle(Vector2(6, 18), 3, c); k.draw_line(Vector2(9, 18), Vector2(22, 18), c, 3, true); k.draw_line(Vector2(13, 3), Vector2(13, 12), c, w, true); k.draw_polyline([Vector2(9, 8), Vector2(13, 13), Vector2(17, 8)], c, w, true)
		"zug_klinge":
			for i in 3: k.draw_line(Vector2(5 + i * 6, 4), Vector2(11 + i * 6, 16), c, w, true)
			k.draw_circle(Vector2(8, 22), 2.4, c); k.draw_circle(Vector2(16, 21), 1.7, c)
		"zug_axt": k.draw_polyline([Vector2(5, 4), Vector2(21, 4), Vector2(21, 14), Vector2(13, 23), Vector2(5, 14), Vector2(5, 4)], c, w, true); k.draw_polyline([Vector2(14, 1), Vector2(10, 10), Vector2(16, 13), Vector2(12, 23)], c, w, true)
		"zug_nadler":
			for i in 3: k.draw_line(Vector2(3, 6 + i * 7), Vector2(16, 6 + i * 7), c, w, true); k.draw_polyline([Vector2(17, 3 + i * 7), Vector2(22, 6 + i * 7), Vector2(17, 9 + i * 7)], c, w, true)
		"zug_harpune": k.draw_line(Vector2(23, 5), Vector2(12, 5), c, w, true); k.draw_arc(Vector2(12, 12), 7, PI * .5, PI * 1.5, 14, c, w, true); k.draw_line(Vector2(12, 19), Vector2(17, 19), c, w, true); k.draw_polyline([Vector2(18, 13), Vector2(23, 19), Vector2(15, 24)], c, w, true)
		"zug_pistole": k.draw_polyline([Vector2(13, 2), Vector2(19, 11), Vector2(20, 17), Vector2(13, 24), Vector2(6, 17), Vector2(8, 11), Vector2(11, 13), Vector2(13, 2)], c, w, true); k.draw_line(Vector2(13, 16), Vector2(13, 21), c, w, true)
		"hacken":
			k.draw_polyline([Vector2(9, 6), Vector2(3, 13), Vector2(9, 20)], c, w, true); k.draw_polyline([Vector2(17, 6), Vector2(23, 13), Vector2(17, 20)], c, w, true); k.draw_line(Vector2(15, 4), Vector2(11, 22), c, w, true)
