extends Node
## Aussehen der Oberflaeche: emaillierte Hafenschilder, Petrol und Salzweiss, Koralle als Signalfarbe.
const TINTE := Color("0e232a")
const EMAILLE := Color("14414b")
const EMAILLE_HELL := Color("1f5a66")
const SALZ := Color("f4ecdd")
const KORALLE := Color("ee6a45")
const SENF := Color("f0b93a")
const WASSER := Color("86e6dd")
const GRAU := Color("9db4b4")

var schrift: Font
var fett: Font
var schwer: Font
var kursiv: Font
var eng: Font
var eng_fett: Font
var thema := Theme.new()

func _ready() -> void:
	schrift = load("res://schrift/vollkorn-latin-400-normal.woff2")
	fett = load("res://schrift/vollkorn-latin-700-normal.woff2")
	schwer = load("res://schrift/vollkorn-latin-900-normal.woff2")
	kursiv = load("res://schrift/vollkorn-latin-400-italic.woff2")
	eng = load("res://schrift/barlow-condensed-latin-500-normal.woff2")
	eng_fett = load("res://schrift/barlow-condensed-latin-700-normal.woff2")
	thema.default_font = eng
	thema.default_font_size = 22
	thema.set_color("font_color", "Label", SALZ)
	for z in [["normal", EMAILLE_HELL], ["hover", Color("2b7381")], ["pressed", KORALLE.darkened(.15)], ["disabled", Color("1a3e47")], ["focus", Color(0, 0, 0, 0)]]:
		thema.set_stylebox(z[0], "Button", kasten(z[1], 6, 14, 7))
	thema.set_color("font_color", "Button", SALZ)
	thema.set_color("font_hover_color", "Button", Color.WHITE)
	thema.set_color("font_disabled_color", "Button", Color("6f8b8d"))
	var ls := kasten(TINTE, 5, 12, 6); ls.border_color = GRAU; ls.set_border_width_all(1)
	thema.set_stylebox("normal", "LineEdit", ls); thema.set_stylebox("focus", "LineEdit", ls)
	thema.set_color("font_color", "LineEdit", SALZ)
	var sb := kasten(TINTE, 4, 0, 0); sb.content_margin_left = 5; sb.content_margin_right = 5
	thema.set_stylebox("scroll", "VScrollBar", sb)
	for z in ["grabber", "grabber_highlight", "grabber_pressed"]: thema.set_stylebox(z, "VScrollBar", kasten(EMAILLE_HELL, 4, 0, 0))

func kasten(c: Color, r := 6, mx := 12, my := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c; s.set_corner_radius_all(r)
	s.content_margin_left = mx; s.content_margin_right = mx; s.content_margin_top = my; s.content_margin_bottom = my
	return s

func text(t: String, gr := 22, c := SALZ, fo: Font = null, umbruch := false) -> Label:
	var l := Label.new()
	l.text = t; l.add_theme_font_size_override("font_size", gr); l.add_theme_color_override("font_color", c)
	if fo: l.add_theme_font_override("font", fo)
	if umbruch: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func knopf(t: String, f: Callable, gr := 22) -> Button:
	var b := Button.new()
	b.text = t; b.add_theme_font_size_override("font_size", gr); b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(func(): Ton.fx("klick", -10)); b.pressed.connect(f)
	return b

func bild(pfad: String, gr: float) -> TextureRect:
	var t := TextureRect.new()
	if ResourceLoader.exists(pfad): t.texture = load(pfad)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(gr, gr); t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t
