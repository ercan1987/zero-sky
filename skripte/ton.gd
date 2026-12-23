extends Node
## Musik mit Ueberblendung und Soundeffekte.
var _a := AudioStreamPlayer.new()
var _b := AudioStreamPlayer.new()
var _fx: Array[AudioStreamPlayer] = []
var _cache := {}
var _jetzt := ""
var _k := AudioStreamPlayer.new()
var _klang := ""
var _kt: Tween
var _s := AudioStreamPlayer.new()
var _wunsch := ""
var _leiser: Tween
## Einstellungen, bleiben ueber Spielstaende hinweg erhalten
const PFAD := "user://zero_sky_ton.json"
var stimmen_an := true
var laut := {"Musik": .8, "Stimmen": .8, "Effekte": .8}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for b: String in laut: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	if FileAccess.file_exists(PFAD):
		var d = JSON.parse_string(FileAccess.get_file_as_string(PFAD))
		if d is Dictionary:
			stimmen_an = bool(d.get("stimmen_an", true))
			for b: String in laut: laut[b] = clampf(float(d.get(b, laut[b])), 0, 1)
	for b: String in laut: _stelle(b)
	for p: AudioStreamPlayer in [_a, _b, _k]: p.bus = "Musik"; add_child(p)
	_s.bus = "Stimmen"; _s.volume_db = -2.0; add_child(_s); _s.finished.connect(_ducke.bind(0.0))
	for i in 10:
		var p := AudioStreamPlayer.new(); p.bus = "Effekte"; add_child(p); _fx.append(p)

func musik(n: String) -> void:
	if not ResourceLoader.exists("res://audio/musik_%s.ogg" % n): n = "stadt"
	if n == _jetzt: return
	_jetzt = n
	var s: AudioStreamOggVorbis = load("res://audio/musik_%s.ogg" % n)
	s.loop = true
	var alt := _a; _a = _b; _b = alt
	_a.stream = s; _a.volume_db = -40; _a.play()
	var t := create_tween().set_parallel()
	t.tween_property(_a, "volume_db", -9.0, 1.4)
	t.tween_property(_b, "volume_db", -50.0, 1.4)
	t.chain().tween_callback(func(): if _b.volume_db < -45: _b.stop())

## Umgebungsklang der Stadt, laeuft leise unter der Musik ("" = still)
func klang(n: String) -> void:
	if n == _klang: return
	_klang = n; var pf := "res://audio/klang_%s.ogg" % n
	if _kt: _kt.kill()
	var t := create_tween(); _kt = t; t.tween_property(_k, "volume_db", -50.0, .6)
	if n == "" or not ResourceLoader.exists(pf): t.tween_callback(_k.stop); return
	t.tween_callback(func(): var s: AudioStreamOggVorbis = load(pf); s.loop = true; _k.stream = s; _k.volume_db = -40; _k.play())
	t.tween_property(_k, "volume_db", -11.0, 1.5)

## Regler 0 bis 1. Bei .8 klingt alles wie gemischt.
func stelle(b: String, w: float) -> void:
	laut[b] = w; _stelle(b, _tief if b == "Musik" else 0.0); _merke()

func _stelle(b: String, dazu := 0.0) -> void:
	var i := AudioServer.get_bus_index(b)
	AudioServer.set_bus_volume_db(i, -80.0 if laut[b] < .01 else linear_to_db(laut[b] / .8) * 1.6 + dazu)

func _merke() -> void:
	var d := laut.duplicate(); d["stimmen_an"] = stimmen_an
	var f := FileAccess.open(PFAD, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

# --- Sprachausgabe -------------------------------------------------------------
## Jede Aufnahme heisst nach Sprecher und Wortlaut. Aendert sich ein Text, schweigt er, statt etwas Altes zu sagen.
func stimm_name(wer: String, text: String) -> String:
	return ("%s|%s" % [wer, text]).md5_text().left(12)

func schalte_stimmen() -> void:
	stimmen_an = not stimmen_an; _merke()
	if stimmen_an: Pakete.hole_stimmen(self)
	else: schweig()

func sprich(wer: String, text: String) -> void:
	schweig()
	if not stimmen_an: return
	_wunsch = "res://stimmen/berlin/%s.ogg" % stimm_name(wer, text); _los()

## Spricht, was gerade zu lesen ist. Kommt das Paket erst spaeter an, wird es hier nachgeholt.
func _los() -> void:
	if _wunsch == "" or not FileAccess.file_exists(_wunsch): return
	_s.stream = AudioStreamOggVorbis.load_from_file(_wunsch); _wunsch = ""
	if _s.stream: _s.play(); _ducke(-7.0)

func schweig() -> void:
	_wunsch = ""
	if _s.playing: _s.stop(); _ducke(0.0)

## Musik tritt zurueck, solange jemand spricht
var _tief := 0.0
func _ducke(db: float) -> void:
	if _leiser: _leiser.kill()
	_leiser = create_tween(); _leiser.tween_method(func(v: float): _tief = v; _stelle("Musik", v), _tief, db, .35 if db < 0 else .9)

func fx(n: String, db := -4.0, hoehe := 1.0) -> void:
	if not _cache.has(n):
		var pf := "res://audio/fx_%s.ogg" % n
		if not ResourceLoader.exists(pf): return
		_cache[n] = load(pf)
	for p in _fx:
		if not p.playing:
			p.stream = _cache[n]; p.volume_db = db; p.pitch_scale = hoehe * randf_range(.95, 1.05); p.play()
			return
