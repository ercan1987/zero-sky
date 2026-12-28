extends Node
## Aussehen der Oberflaeche: dunkles Glas mit angeschnittenen Ecken, Neon in Cyan und Magenta.
const TINTE := Color("080b11")
const EMAILLE := Color("10161f")
const EMAILLE_HELL := Color("1d2a3a")
const SALZ := Color("e6edf3")
const KORALLE := Color("ff2e88")
const ROT := Color("ff3524") # fremdes Eigentum
const SENF := Color("ffb43a")
const WASSER := Color("2be4ff")
const GRAU := Color("8496a6")

var schrift: Font
var fett: Font
var schwer: Font
var kursiv: Font
var eng: Font
var eng_fett: Font
var thema := Theme.new()

func _ready() -> void:
	schrift = load("res://schrift/chakra-petch-latin-400-normal.woff2")
	fett = load("res://schrift/chakra-petch-latin-600-normal.woff2")
	schwer = load("res://schrift/chakra-petch-latin-700-normal.woff2")
	kursiv = load("res://schrift/chakra-petch-latin-400-italic.woff2")
	eng = load("res://schrift/barlow-condensed-latin-500-normal.woff2")
	eng_fett = load("res://schrift/barlow-condensed-latin-700-normal.woff2")
	thema.default_font = eng
	thema.default_font_size = 22
	thema.set_color("font_color", "Label", SALZ)
	for z in [["normal", EMAILLE_HELL], ["hover", Color("2a4058")], ["pressed", KORALLE.darkened(.15)], ["disabled", Color("121a24")], ["focus", Color(0, 0, 0, 0)]]:
		thema.set_stylebox(z[0], "Button", kasten(z[1], 6, 14, 7))
	thema.set_color("font_color", "Button", SALZ)
	thema.set_color("font_hover_color", "Button", Color.WHITE)
	thema.set_color("font_disabled_color", "Button", Color("50606f"))
	var ls := kasten(TINTE, 5, 12, 6); ls.border_color = GRAU; ls.set_border_width_all(1)
	thema.set_stylebox("normal", "LineEdit", ls); thema.set_stylebox("focus", "LineEdit", ls)
	thema.set_color("font_color", "LineEdit", SALZ)
	var sb := kasten(TINTE, 4, 0, 0); sb.content_margin_left = 5; sb.content_margin_right = 5
	thema.set_stylebox("scroll", "VScrollBar", sb)
	for z in ["grabber", "grabber_highlight", "grabber_pressed"]: thema.set_stylebox(z, "VScrollBar", kasten(EMAILLE_HELL, 4, 0, 0))
	var leiste := kasten(TINTE, 2, 0, 4); leiste.border_color = GRAU; leiste.set_border_width_all(1)
	thema.set_stylebox("slider", "HSlider", leiste); thema.set_stylebox("grabber_area", "HSlider", kasten(WASSER.darkened(.35), 2, 0, 4)); thema.set_stylebox("grabber_area_highlight", "HSlider", kasten(WASSER, 2, 0, 4))
	var gi := Image.create(16, 30, false, Image.FORMAT_RGBA8); gi.fill(SALZ); var gt := ImageTexture.create_from_image(gi)
	for z in ["grabber", "grabber_highlight"]: thema.set_icon(z, "HSlider", gt)

func kasten(c: Color, r := 6, mx := 12, my := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c; s.set_corner_radius_all(0); s.corner_radius_top_right = r + 4; s.corner_radius_bottom_left = r + 4; s.corner_detail = 1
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
