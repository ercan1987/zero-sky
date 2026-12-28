class_name Guertelknopf extends Button
## Ein Platz am Guertel: Bild, Anzahl, Taste. Rechtsklick leert ihn.
var hud: Hud
var nr := 0
var _b: TextureRect

static func neu(h: Hud, i: int) -> Guertelknopf:
	var b := Guertelknopf.new(); b.hud = h; b.nr = i; b.custom_minimum_size = Vector2(84, 34); b.focus_mode = FOCUS_NONE
	for s in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
	b._b = Stil.bild("", 30); b._b.position = Vector2(4, 2); b._b.size = Vector2(30, 30); b.add_child(b._b)
	b.pressed.connect(func(): Ton.fx("klick", -10); h.greife_guertel(i)); b.mouse_entered.connect(b.queue_redraw); b.mouse_exited.connect(b.queue_redraw); return b

func frisch(dran: bool) -> void:
	var d: String = Spiel.guertel[nr]; disabled = not dran
	_b.texture = load(Daten.icon(d)) if d != "" else null; _b.modulate.a = 1.0 if d != "" and Spiel.hat(d) else .25
	tooltip_text = "Gürtel leer. In der Tasche ein Heilmittel oder etwas zum Werfen auswählen und an den Gürtel hängen." if d == "" else "%s: %s" % [Daten.GEGENSTAENDE[d].n, Daten.GEGENSTAENDE[d].get("txt", "")]; queue_redraw()

func _draw() -> void:
	var g := Stil.EMAILLE_HELL if not disabled else Color("121a24")
	if is_hovered() and not disabled: g = g.lightened(.10)
	if Spiel.guertel[nr] != "" and is_instance_valid(hud.karte) and hud.karte.kampf.wurf == Spiel.guertel[nr]: g = Stil.KORALLE.darkened(.45)
	draw_style_box(Stil.kasten(g, 4), Rect2(Vector2.ZERO, size)); var d: String = Spiel.guertel[nr]
	if d == "": draw_string(Stil.eng, Vector2(12, 23), "Gürtel", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(Stil.GRAU, .6))
	else: draw_string(Stil.eng_fett, Vector2(38, 25), str(int(Spiel.inv.get(d, 0))), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Stil.SALZ if Spiel.hat(d) else Color("5d6c78"))
	draw_string(Stil.eng, Vector2(size.x - 13, 14), str(nr + 5), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Stil.GRAU)
