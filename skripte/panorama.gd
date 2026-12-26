class_name Panorama extends Control
## Zeigt eine Karte als langsam ziehendes Bild, auf Wunsch mit aufbrechendem Himmel.
var _b := TextureRect.new()
var _m := ShaderMaterial.new()
var ort := ""
var zeit := 0.0
var sonne := 0.0:
	set(v): sonne = v; _m.set_shader_parameter("sonne", v)

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); clip_contents = true; mouse_filter = MOUSE_FILTER_IGNORE
	_b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _b.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_b)
	_m.shader = load("res://shader/karte.gdshader"); _m.set_shader_parameter("nebel", .38); _m.set_shader_parameter("rauschen", Karte.rauschbild()); _b.material = _m

func zeige(o: String, p: float) -> void:
	ort = o; zeit = 0
	_b.texture = load(Daten.bild("res://karten/" + o)); _m.set_shader_parameter("tiefe", load(Daten.bild("res://karten/%s_tiefe" % o))); sonne = p
	_m.set_shader_parameter("nebel", 0.0 if o in ["tiefhall", "schwarm"] else .38) # unter Stein und im All ziehen keine Schwaden

func _process(dt: float) -> void:
	zeit += dt
	var z := maxf(size.x / 3200.0, size.y / 2000.0) * 1.28
	_b.size = Vector2(3200, 2000) * z
	var frei := _b.size - size
	_b.position = -frei * Vector2(.5 + .42 * sin(zeit * .035 - .5), (.97 if ort == "tiefhall" else .34 + .22 * sin(zeit * .027)))
