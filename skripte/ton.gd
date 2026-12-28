extends Node
## Musik mit Ueberblendung und Soundeffekte.
var _a := AudioStreamPlayer.new()
var _b := AudioStreamPlayer.new()
var _fx: Array[AudioStreamPlayer] = []
var _orte: Array[AudioStreamPlayer2D] = []   # Geraeusche mit Platz auf der Karte
var _zuletzt := {}                           # Name -> [Fassung, Zeitpunkt]
var _w := AudioStreamPlayer.new()            # Wind, weht ueberall
var _i := AudioStreamPlayer.new()            # Raumklang in Haeusern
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
	for p: AudioStreamPlayer in [_a, _b]: p.bus = "Musik"; add_child(p)
	for p: AudioStreamPlayer in [_k, _w, _i]: p.bus = "Effekte"; add_child(p)
	_s.bus = "Stimmen"; _s.volume_db = -2.0; add_child(_s); _s.finished.connect(_ducke.bind(0.0))
	for i in 14:
		var p := AudioStreamPlayer.new(); p.bus = "Effekte"; add_child(p); _fx.append(p)
	for i in 18:
		var p := AudioStreamPlayer2D.new(); p.bus = "Effekte"; p.max_distance = 2300; p.attenuation = 1.25; p.panning_strength = .9; add_child(p); _orte.append(p)

func musik(n: String) -> void:
	if not ResourceLoader.exists("res://audio/musik_%s.ogg" % n): n = "stadt"
	if n == _jetzt: return
	_jetzt = n
	var s: AudioStreamOggVorbis = load("res://audio/musik_%s.ogg" % n)
	s.loop = true
	var alt := _a; _a = _b; _b = alt
	_a.stream = s; _a.volume_db = -40; _a.play()
	var t := create_tween().set_parallel()
	t.tween_property(_a, "volume_db", -13.0 if n == "kampf" else -11.0, 1.4)
	t.tween_property(_b, "volume_db", -50.0, 1.4)
	t.chain().tween_callback(func(): if _b.volume_db < -45: _b.stop())

## Umgebungsklang der Stadt, laeuft leise unter der Musik ("" = still)
func klang(n: String) -> void:
	if n == _klang: return
	_klang = n; var pf := "res://audio/klang_%s.ogg" % n; _drin = false; _pause = randf_range(4, 9)
	if _kt: _kt.kill()
	var t := create_tween(); _kt = t; t.tween_property(_k, "volume_db", -50.0, .6)
	_teppich(_w, "wind", n != "" and n != "alex"); _teppich(_i, "innen", false)
	if n == "" or not ResourceLoader.exists(pf): t.tween_callback(_k.stop); return
	t.tween_callback(func(): var s: AudioStreamOggVorbis = load(pf); s.loop = true; _k.stream = s; _k.volume_db = -40; _k.play())
	t.tween_property(_k, "volume_db", -9.0, 1.5)

func _teppich(p: AudioStreamPlayer, n: String, an: bool) -> void:
	if an and not p.playing:
		var s: AudioStreamOggVorbis = load("res://audio/klang_%s.ogg" % n); s.loop = true; p.stream = s; p.volume_db = -45; p.play()
	if p.playing: _blende(p, -9.0 if an else -50.0, 1.2, not an)

func _blende(p: AudioStreamPlayer, db: float, s: float, aus := false) -> void:
	var alt = p.get_meta("t") if p.has_meta("t") else null
	if alt is Tween and alt.is_valid(): alt.kill()
	var t := create_tween(); p.set_meta("t", t); t.tween_property(p, "volume_db", db, s)
	if aus: t.tween_callback(p.stop)

## In einem Haus hoert man den Raum, draussen bleibt draussen
var _drin := false
func drinnen(ja: bool) -> void:
	if ja == _drin: return
	_drin = ja; fx("tuer", -9); _teppich(_i, "innen", ja)
	if _w.playing: _blende(_w, -22.0 if ja else -9.0, .8)
	if _k.playing: _blende(_k, -20.0 if ja else -9.0, .8)

## Einzelne Laute aus der Ferne, damit es nie ganz still ist
const DRAUSSEN := {"wind_stoss": 4, "fern_metall": 3, "truemmer": 2, "fern_donner": 3, "fern_hund": 2, "fern_schuss": 1, "fern_ruf": 1, "fern_moewe": 2, "knarren": 1}
const DRINNEN := {"tropfen": 4, "knarren": 4, "truemmer": 1, "fern_metall": 1}
const NICHT := {"kairo": ["fern_moewe"], "dubai": ["fern_hund"], "alex": [], "kuppel": []}
var _pause := 6.0
func _process(dt: float) -> void:
	if _klang == "" or get_tree().paused: return
	_pause -= dt
	if _pause > 0: return
	_pause = randf_range(6, 15)
	if _s.playing: return
	var l: Dictionary = DRINNEN if _drin else DRAUSSEN; var topf: Array = []
	for n: String in l: if not n in NICHT.get(_klang, []): for i in int(l[n]): topf.append(n)
	if not _drin and randi() % 40 == 0: topf = ["fern_sirene"]
	var k := get_viewport().get_camera_2d(); var n: String = topf.pick_random()
	if k: fx(n, -9.0 if _drin else -7.0, 1.0, k.get_screen_center_position() + Vector2(randf_range(-1000, 1000), randf_range(-420, 420)))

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

# --- Effekte ---------------------------------------------------------------------
## Kurznamen aus den Daten
const ALT := {"blech": "treffer_blech", "blitz": "strom", "leucht": "feuer", "treffer": "treffer_fleisch", "krabbe": "schere", "nagler": "schuss_nagler", "harpune": "schuss_harpune", "tod": "tod_m", "hieb": "schwung"}

## ort: Stelle auf der Karte, dann hoert man Richtung und Entfernung
func fx(n: String, db := -4.0, hoehe := 1.0, ort: Variant = null) -> void:
	n = ALT.get(n, n)
	if not Tonliste.N.has(n): return
	var jetzt := Time.get_ticks_msec(); var alt: Array = _zuletzt.get(n, [-1, -1000])
	if jetzt - int(alt[1]) < 45: return
	var i := randi() % int(Tonliste.N[n]); if i == int(alt[0]): i = (i + 1) % int(Tonliste.N[n])
	_zuletzt[n] = [i, jetzt]; var name_ := "%s_%d" % [n, i]
	if not _cache.has(name_):
		var pf := "res://audio/fx_%s.ogg" % name_
		if not ResourceLoader.exists(pf): return
		_cache[name_] = load(pf)
	for p in (_orte if ort is Vector2 else _fx):
		if p.playing: continue
		if ort is Vector2: p.position = ort
		p.stream = _cache[name_]; p.volume_db = db; p.pitch_scale = hoehe * randf_range(.96, 1.04); p.play(); return

func kennt(n: String) -> bool: return Tonliste.N.has(ALT.get(n, n))

func spaeter(s: float, n: String, ort: Variant = null, db := -4.0) -> void:
	get_tree().create_timer(s).timeout.connect(func(): fx(n, db, 1.0, ort))

## Was jemand von sich gibt: "an" greift an, "weh" getroffen, "tod" stirbt. Jeder hat seine eigene Stimmlage
func stimme(f: Figur, k: String, db := -3.0) -> void:
	if f.daten.get("kind", false) or f.daten.has("fass") or f.phantom: return
	var a := Wesen.art(f.id); var lage := 1.0 + (float(hash(f.id + f.marke) % 100) / 100.0 - .5) * .13
	if a == "mensch": a = "ruf" if k == "an" else k; k = "w" if Wesen.frau(f.id) else "m"
	fx("%s_%s" % [a, k], db, lage, f.position)
