class_name Pakete extends RefCounted
## Jede Stadt der Welt liegt in einem eigenen Datenpaket. Im Browser wird es erst bei der Anreise geladen, im Editor ist alles schon da.
const FASSUNG := "1"
const ERSATZ := "https://ercan1987.github.io/zero-sky/"

static func da(o: String) -> bool:
	return not Daten.STAEDTE.has(o) or ResourceLoader.exists("res://szenen/karten/%s.tscn" % o)

static func hole(o: String, knoten: Node, fortschritt: Callable) -> bool:
	if da(o): return true
	var basis := ERSATZ
	if OS.has_feature("web"): basis = str(JavaScriptBridge.eval("new URL('.', location.href).href", true))
	var ziel := ("/tmp/%s.pck" if OS.has_feature("web") else "user://%s.pck") % o
	var r := HTTPRequest.new(); r.download_file = ziel; r.use_threads = false; r.download_chunk_size = 1 << 18; knoten.add_child(r)
	if r.request("%sstaedte/%s.stadt?v=%s" % [basis, o, FASSUNG]) != OK: r.queue_free(); return false
	var fertig := [false, false]
	r.request_completed.connect(func(erg, code, _h, _b): fertig[1] = erg == HTTPRequest.RESULT_SUCCESS and code == 200; fertig[0] = true)
	while not fertig[0]:
		var g := r.get_body_size(); fortschritt.call(clampf(r.get_downloaded_bytes() / float(g), 0, 1) if g > 0 else 0.0)
		await knoten.get_tree().process_frame
	r.queue_free()
	return fertig[1] and ProjectSettings.load_resource_pack(ziel, false) and da(o)
