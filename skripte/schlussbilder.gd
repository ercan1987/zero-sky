class_name Schlussbilder extends Control
## Erzaehlte Bilder: Vorspann und Ende.
signal fertig
const KAPITELENDE := "ENDE VON KAPITEL 1\nAuf dem Pult im Teufelsberg leuchten zehn weitere Lampen. Neben jeder steht der Name einer Stadt. Und jede blinkt."
var bilder: Array = []
var abspann := false
## Nach Berlin geht es weiter in die Welt
var kapitelende := false
var weiter_gehts := false
var _i := -1
var _p: Panorama
var _t: Label
var _s: Schild
var _k: Button
var _sperre := false

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = Stil.thema
	_p = Panorama.new(); add_child(_p)
	_s = Schild.neu(30); _s.anchor_left = .5; _s.anchor_right = .5; _s.anchor_top = 1; _s.anchor_bottom = 1; _s.offset_left = -560; _s.offset_right = 560; _s.offset_top = -50; _s.offset_bottom = -50; _s.grow_vertical = GROW_DIRECTION_BEGIN; add_child(_s)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); _s.add_child(v)
	_t = Stil.text("", 29, Stil.SALZ, Stil.schrift, true); _t.custom_minimum_size = Vector2(1040, 0); v.add_child(_t)
	_k = Stil.knopf("Weiter", weiter, 26); _k.size_flags_horizontal = SIZE_SHRINK_END; v.add_child(_k)
	weiter()

func weiter() -> void:
	if _sperre: return
	_i += 1; Ton.schweig()
	if _i > bilder.size() or (_i == bilder.size() and not abspann): _sperre = true; fertig.emit(); return
	if _i == bilder.size():
		if kapitelende:
			_t.text = KAPITELENDE; Ton.sprich("erz", KAPITELENDE)
			_k.text = "Weiter: Die zehn anderen"; weiter_gehts = true
			_k.get_parent().add_child(Stil.knopf("Zum Titel", func(): weiter_gehts = false; weiter(), 22)); return
		_t.text = "ZERO SKY\n%s, Strippe der Stufe %d. Danke fürs Spielen. Es gibt noch andere Wege, den Himmel zu fragen.\nDie Stimmen in Berlin sind von einer KI gesprochen (Supertonic 3)." % [Spiel.rufname, Spiel.stufe]
		_k.text = "Zum Titel"; return
	var b: Array = bilder[_i]
	if _p.ort != b[0] and ResourceLoader.exists(Daten.bild("res://karten/" + b[0])): _p.zeige(b[0], 0.0 if b[1] > 0 and abspann else b[1])
	create_tween().tween_property(_p, "sonne", b[1], 6.0).set_trans(Tween.TRANS_SINE)
	_t.text = b[2]; Ton.sprich("erz", b[2]); _s.modulate.a = 0; create_tween().tween_property(_s, "modulate:a", 1.0, .6)

func _exit_tree() -> void: Ton.schweig()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER]: weiter()
