extends Node
## Musik mit Ueberblendung und Soundeffekte.
var _a := AudioStreamPlayer.new()
var _b := AudioStreamPlayer.new()
var _fx: Array[AudioStreamPlayer] = []
var _cache := {}
var _jetzt := ""
var musik_an := true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_a); add_child(_b)
	for i in 10:
		var p := AudioStreamPlayer.new(); add_child(p); _fx.append(p)

func musik(n: String) -> void:
	if n == _jetzt: return
	_jetzt = n
	if not ResourceLoader.exists("res://audio/musik_%s.ogg" % n): n = "stadt"
	var s: AudioStreamOggVorbis = load("res://audio/musik_%s.ogg" % n)
	s.loop = true
	var alt := _a; _a = _b; _b = alt
	_a.stream = s; _a.volume_db = -40; _a.play()
	var t := create_tween().set_parallel()
	t.tween_property(_a, "volume_db", -9.0 if musik_an else -80.0, 1.4)
	t.tween_property(_b, "volume_db", -50.0, 1.4)
	t.chain().tween_callback(func(): if _b.volume_db < -45: _b.stop())

func schalte_musik() -> void:
	musik_an = not musik_an
	_a.volume_db = -9.0 if musik_an else -80.0

func fx(n: String, db := -4.0, hoehe := 1.0) -> void:
	if not _cache.has(n):
		var pf := "res://audio/fx_%s.ogg" % n
		if not ResourceLoader.exists(pf): return
		_cache[n] = load(pf)
	for p in _fx:
		if not p.playing:
			p.stream = _cache[n]; p.volume_db = db; p.pitch_scale = hoehe * randf_range(.95, 1.05); p.play()
			return
