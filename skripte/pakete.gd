class_name Pakete extends RefCounted
## Jede Stadt der Welt liegt in einem eigenen Datenpaket. Im Browser wird es erst bei der Anreise geladen, im Editor ist alles schon da.
const FASSUNG := "23"
const ERSATZ := "https://ercan1987.github.io/zero-sky/"

static func da(o: String) -> bool:
	if Stadtbild.da(o): return true
	return o != "alex" and (not (Daten.in_welt(o) or o in ["see", "hausstille"]) or ResourceLoader.exists("res://szenen/karten/%s.tscn" % o))

static func hole(o: String, knoten: Node, fortschritt: Callable) -> bool:
	if da(o): return true
	while _laeuft.has(o): # laedt schon im Hintergrund
		fortschritt.call(float(JavaScriptBridge.eval("window.zsLade || 0", true)) if OS.has_feature("web") else 0.0); await knoten.get_tree().process_frame
	if da(o): return true
	_laeuft[o] = true; var gut := await _lade(o, knoten, fortschritt); _laeuft.erase(o); return gut

static var _laeuft := {}
## Der grosse Alexanderplatz kommt, waehrend man noch im Titel ist oder seine Figur baut
static func hole_alex(knoten: Node) -> void: await hole("alex", knoten, func(_mb): pass)

## Stimmen fuer Berlin: laedt im Hintergrund, das Spiel wartet nicht darauf
static func hole_stimmen(knoten: Node) -> void:
	if Ton.stimmen_an and not stimmen_da() and not _laeuft.has("stimmen_berlin"):
		_laeuft["stimmen_berlin"] = true; await _lade("stimmen_berlin", knoten, func(_mb): pass); _laeuft.erase("stimmen_berlin"); Ton._los()

## Die Sterbebilder kommen nach, sobald gespielt wird. Bis dahin faellt man einfach um
static func hole_sterben(knoten: Node) -> void:
	if sterben_da() or _laeuft.has("sterben"): return
	_laeuft["sterben"] = true; await _lade("sterben", knoten, func(_mb): pass); _laeuft.erase("sterben"); Figur.sterben_da()
static func sterben_da() -> bool: return FileAccess.file_exists("res://figuren/hai_5_t.json")

## Kleidung und Ruestung an der Figur kommen ebenfalls nach
static func hole_kleider(knoten: Node) -> void:
	if kleider_da() or _laeuft.has("kleider"): return
	_laeuft["kleider"] = true; await _lade("kleider", knoten, func(_mb): pass); _laeuft.erase("kleider")
static func kleider_da() -> bool: return ResourceLoader.exists("res://strippe3d/t/m_helm.res")

static func stimmen_da() -> bool: return FileAccess.file_exists("res://stimmen/berlin/da.txt")

static func _lade(o: String, knoten: Node, fortschritt: Callable) -> bool:
	var basis := ERSATZ
	if OS.has_feature("web"): basis = str(JavaScriptBridge.eval("new URL('.', location.href).href", true))
	var ziel := ("/tmp/%s.pck" if OS.has_feature("web") else "user://%s.pck") % o
	var r := HTTPRequest.new(); r.download_file = ziel; r.use_threads = false; r.accept_gzip = false; r.download_chunk_size = 1 << 22; knoten.add_child(r)
	if r.request("%sstaedte/%s.stadt?v=%s" % [basis, o, FASSUNG]) != OK: r.queue_free(); return false
	var fertig := [false, false]
	r.request_completed.connect(func(erg, code, _h, _b): fertig[1] = erg == HTTPRequest.RESULT_SUCCESS and code == 200; fertig[0] = true)
	while not fertig[0]:
		fortschritt.call(float(JavaScriptBridge.eval("window.zsLade || 0", true)) if OS.has_feature("web") else r.get_downloaded_bytes() / 1048576.0)
		await knoten.get_tree().process_frame
	r.queue_free()
	return fertig[1] and ProjectSettings.load_resource_pack(ziel, false) and (stimmen_da() if o == "stimmen_berlin" else (sterben_da() if o == "sterben" else (kleider_da() if o == "kleider" else da(o))))
