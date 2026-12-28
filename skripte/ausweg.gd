class_name Ausweg extends RefCounted
## Was laesst sich noch schaffen, wenn jemand tot ist, nicht mehr redet oder fort ist?
## Rechnet alle Gespraeche, Dinge, Kisten und Kaempfe eines Kapitels durch, bis nichts Neues mehr dazukommt.
## Im Spiel: Ein Auftrag scheitert genau dann, wenn er mit der Person noch ginge und ohne sie nicht mehr.
## Im Test (test/ausweg.gd): Kein Tod darf den Hauptweg versperren.

const BERLIN := ["alex", "quadriga", "kuppel", "oberbaum", "teufelsberg"]
## Womit ein Gespraech beginnen kann, wo es nicht in START steht (siehe Dialoge.start_knoten)
const EINSTIEG := {"tor/knie": ["#kampf"], "unter/dunkel": ["#kampf"], "meuterei/knie": ["#kampf"], "oben2/knie": ["#kampf"], "oben2/zwei": ["lore_tot"], "chor/knie": ["#kampf"], "chor/knie_allein": ["#kampf"], "chor/flur": [], "heimkehr/allein": ["krause_tot"], "stulle/danach": ["dieb_geloest"], "milo/danach": ["blume"], "milo/spur": ["quest:stromdieb:2"], "edda/danach": ["edda_belohnt"], "edda/fertig": ["quest:kuppel:9"], "vesna/freund": ["vesna_freund"], "vesna/danach": ["juno_frei"], "kira/dank": ["juno_frei"], "kira/unterwegs": ["begleiter"], "juno/heim": ["juno_code", "juno_heim"], "juno/heim_erst": ["juno_heim"], "abholer/knie": ["#kampf"], "nacht/tuer": []}
## Was nicht in Gespraechen steht, sondern im Programm: [Karte, Person oder "", Bedingungen, Wirkungen]
const SONST := [
	["alex", "", ["quest:stromdieb:1"], ["quest:stromdieb:2"]],
	["oberbaum", "", ["#kampf"], ["set:haie_tot", "set:juno_frei", "quest:juno:9"]],
	["oberbaum", "vesna", ["#kampf"], ["set:bruecke_frei", "set:juno_frei", "quest:juno:9"]],
	["kuppel", "", ["#kampf", "quest:kuppel:1"], ["quest:kuppel:9"]],
	["teufelsberg", "horcher", ["#kampf"], ["set:horcher_tot", "set:wissen_himmel", "quest:zaehler:3"]],
	["alex", "", [], ["set:losung"]], # drei Notizen, siehe Merkwuerdig
	["quadriga", "", ["#kampf"], ["set:gm_vorbei"]], ["alex", "", ["angesteckt"], ["set:rs_da"]],
	["alex", "", ["quest:nacht:1"], ["set:nacht_vorbei", "quest:nacht:2"]],
	["alex", "", ["quest:nacht:2", "hatice_tot"], ["set:boot_frei", "quest:nacht:9"]], ["alex", "", ["quest:nacht:2", "zorn:alex"], ["set:boot_frei", "quest:nacht:9"]],
	["kuppel", "", ["quest:erde:1", "edda_tot"], ["gib:erde:1", "quest:erde:9"]], ["kuppel", "", ["quest:erde:1", "zorn:kuppel"], ["gib:erde:1", "quest:erde:9"]],
	["alex", "", ["hat:spiegelkern:1"], ["set:#schirm"]]]

var F := {}      # Merker, die sich erreichen lassen
var I := {}      # Dinge: Anzahl
var Q := {}      # Auftrag: {Stufe: true}
var tot := {}    # reden nicht mehr
var beginn := {} # was jetzt schon gilt
var streng := false  # niemand schafft eine Probe, niemand gewinnt einen Kampf
var _gesehen := {}
var _neu := false
var _quellen := {}

## Die Aufgabe fuer ein Kapitel. karten: welche Orte dazugehoeren
static func rechne(karten: Array, ohne: Array, stand := {}, hart := false, erbe := true) -> Ausweg:
	var a := Ausweg.new(); a.streng = hart; a.beginn = stand
	for i in ohne: a.tot[i] = true
	for f in stand.get("flaggen", {}): if stand.flaggen[f]: a.F[f] = true
	for d in stand.get("inv", {}): a.I[d] = int(stand.inv[d])
	for q in stand.get("quests", {}): a.Q[q] = {int(stand.quests[q]): true}
	for o in stand.get("zorn", []): a.F["#zorn_" + o] = true
	for i in ohne:
		if erbe and (stand.is_empty() or a.F.has(str(i) + "_tot")): a.F[str(i) + "_tot"] = true; a._beute(i); a.wirke(Nachlass.FOLGE.get(i, []), "tod")
	a._laufe(karten); return a

func _laufe(karten: Array) -> void:
	var leute := {}; var berlin: bool = "alex" in karten
	for k: String in karten: leute[k] = _wer(k)
	for r in 40:
		_neu = false
		for k: String in karten:
			if k == "teufelsberg" and not _guertel(): continue
			for e in leute[k]: if not tot.has(e[0]) and e[1].any(func(b): return gilt(b)): _rede(e[0])
			for d: String in Daten.KISTEN:
				if d.get_slice("/", 0) != k or beginn.get("kisten", {}).get(d, false): continue
				var ki: Dictionary = Daten.KISTEN[d]
				if streng and int(ki.get("schloss", 0)) > 30: continue
				for b in ki.drin: _gib(b[0], int(b[1]), "kiste " + d)
			for s in SONST: if s[0] == k and (s[1] == "" or not tot.has(s[1])) and gilt(s[2]): wirke(s[3], "sonst %s %s" % [k, s[3]])
			for g in Daten.SIEG: if Daten.FEINDGRUPPEN.get(g, "") == Daten.heimat(k) and gilt(["#kampf"]): F[g + "_weg"] = true; wirke(Daten.SIEG[g], "sieg " + g); _beute_gruppe(g)
		if berlin:
			for d in Spree.D: _rede(d)
			if gilt(["quest:kanal9:1"]): _rede("f_glocke")
			for i in Spree.LADEN.mettke: _gib(i[0], 999, "mettke")
		if not _neu: return

## Alle, die auf einer Karte reden koennen: [id, [Bedingungen, ...]]
func _wer(k: String) -> Array:
	var r: Array = []; var schon := {}
	var dazu := func(i: String, bed: Array): if Dialoge.D.has(i): r.append([i, bed]); schon[i] = true
	for m in Karte.BESETZUNG.get(k, {}):
		var i: String = Karte.BESETZUNG[k][m]
		if not schon.has(i) and not _fort(k, m, i): dazu.call(i, [[]])
	for m in Daten.GAST.get(k, {}): dazu.call(Daten.GAST[k][m][0], [Daten.GAST[k][m][1]])
	match k:
		"alex":
			for i in Alexander.DIALOGDINGE.values() + ["nacht", "abholer", "glocke", "n_boot", "kira", "rauschen"]: dazu.call(i, [[]])
			for i in ["ada_brief", "oben2", "angebot", "heimkehr"]: dazu.call(i, [["angesteckt"]])
			dazu.call("juno", [["juno_heim"]])
		"oberbaum": dazu.call("wache", [[]]); dazu.call("meuterei", [["juno_frei"]])
		"quadriga": dazu.call("tor", [[]]); dazu.call("nest", [[]])
		"kuppel": dazu.call("regler", [["quest:kuppel:1"]]); dazu.call("unter", [["quest:kuppel:9"]]); dazu.call("wurzeln", [["quest:kuppel:9"]])
		"teufelsberg": dazu.call("pult", [[]]); dazu.call("chor", [[]]); dazu.call("stuhl", [[]])
		"hausstille": for i in Haus.DIALOGDINGE.values() + ["h_tor", "h_gefasst"]: dazu.call(i, [[]])
	if Daten.in_welt(k):
		var c: Dictionary = Daten.stadt(k)
		for m: String in c.DIALOGDINGE:
			if m.contains("/") and m.get_slice("/", 0) != k: continue
			if Karte.DINGE.get(k, {}).has(m.get_slice("/", m.count("/"))): dazu.call(c.DIALOGDINGE[m], [[]])
	return r

func _fort(k: String, m: String, i: String) -> bool:
	for s in [k + "/" + i, k + "/" + m]:
		if Daten.FORT.has(s) and Daten.FORT[s].all(func(b): return not (b as String).begins_with("!") and beginn.get("flaggen", {}).get(b, false)): return true
	return false

func _guertel() -> bool: return F.has("war_teufelsberg") or F.has("weg_tunnel") or F.has("weg_vesna") or F.has("weg_ida") or ((F.has("losung") or I.get("chip", 0) > 0 or F.has("drohnen_aus")) and F.has("#schirm"))

func _einstiege(id: String) -> Array:
	if _quellen.has(id): return _quellen[id]
	var r: Array = []; var d: Dictionary = Dialoge.D[id]; var ziel := {}; var start := {}
	for k in d: for a in d[k].a: ziel[a.zu] = true; ziel[a.get("nein", "")] = true
	for s in Daten.START.get(id, []): start[s[1]] = true; r.append([s[1], s[0]])
	for k: String in d:
		if start.has(k): continue
		if EINSTIEG.has(id + "/" + k): r.append([k, EINSTIEG[id + "/" + k]])
		elif k in ["erst", "wieder"] or not ziel.has(k): r.append([k, []])
	_quellen[id] = r; return r

func _rede(id: String) -> void:
	for e in _einstiege(id): if gilt(e[1]): _knoten(id, e[0])

func _knoten(id: String, k: String, tiefe := 0) -> void:
	if tiefe > 60: return
	var s := id + "/" + k; var d: Dictionary = Dialoge.D[id][k]
	if _gesehen.get(s, 0) == _stand(): return
	_gesehen[s] = _stand(); wirke(d.get("do", []), s)
	var n := 0
	for a: Dictionary in d.a:
		n += 1
		if not gilt(a.get("wenn", [])): continue
		var ok: bool = not a.has("probe") or not streng
		if ok or not a.has("probe"):
			wirke(a.get("do", []), "%s#%d" % [s, n]); if a.zu != "" and a.zu != "@": _knoten(id, a.zu, tiefe + 1)
		if a.has("probe"): wirke(a.get("do", []), "%s#%d" % [s, n]); if a.nein != "" and a.nein != "@": _knoten(id, a.nein, tiefe + 1)

func _stand() -> int: return F.size() * 100003 + I.size() * 1009 + Q.values().reduce(func(x, y): return x + y.size(), 0) + _summe
var _summe := 0

func gilt(bed: Array) -> bool:
	for b: String in bed:
		var nein := b.begins_with("!"); var s := b.trim_prefix("!"); var t := s.split(":")
		if nein:
			if t.size() == 1 and beginn.get("flaggen", {}).get(s, false): return false
			if t[0] == "zorn" and F.has("#zorn_" + t[1]): return false
			if t[0] == "quest" and int(beginn.get("quests", {}).get(t[1], 0)) == int(t[2]) and int(t[2]) == 9: return false
			continue
		match t[0]:
			"#kampf": if streng: return false
			"hat": if int(I.get(t[1], 0)) < (int(t[2]) if t.size() > 2 else 1): return false
			"quest":
				var n := int(t[2]); var jetzt := int(beginn.get("quests", {}).get(t[1], 0))
				if n == 0:
					if jetzt > 0: return false
				elif not Q.get(t[1], {}).has(n): return false
			"ab": if not Q.get(t[1], {}).keys().any(func(x): return x >= int(t[2])): return false
			"viele": if F.keys().filter(func(x): return (x as String).begins_with(t[1])).size() < int(t[2]): return false
			"geld", "ruf", "tat", "min", "max": pass
			"zorn": if not F.has("#zorn_" + t[1]): return false
			"talent": if streng: return false
			_: if not F.has(s): return false
	return true

func wirke(l: Array, quelle: String) -> void:
	for w: String in l:
		var t := w.split(":")
		match t[0]:
			"set": if not F.has(t[1]): F[t[1]] = true; _neu = true
			"einmal":
				if not beginn.get("flaggen", {}).get(t[1], false):
					if not F.has(t[1]): F[t[1]] = true; _neu = true
					wirke([":".join(t.slice(2))], "einmal " + t[1])
			"gib": _gib(t[1], int(t[2]), quelle)
			"quest":
				var q: Dictionary = Q.get_or_add(t[1], {}); var n := int(t[2])
				if int(beginn.get("quests", {}).get(t[1], 0)) <= n and not q.has(n): q[n] = true; _neu = true
			"laden": for b in Daten.LADEN.get(t[1], []): _gib(b[0], 999, "laden " + t[1])
			"beitritt", "mit": pass
			"kampf": if t[1] == "haus" and not streng: wirke(["set:haus_frei", "set:anzuege_aus"], quelle)
			"ende": if not F.has("#ende_" + t[1]): F["#ende_" + t[1]] = true; _neu = true

func _gib(d: String, n: int, quelle: String) -> void:
	var k := quelle + ">" + d
	if _gesehen.has(k): return
	_gesehen[k] = true; I[d] = int(I.get(d, 0)) + n; _summe += 7; _neu = true; wirke(Nachlass.WISSEN.get(d, []), "wissen " + d)

func _beute(i: String) -> void:
	for b in Daten.FIGUREN.get(i, {}).get("beute", []): if float(b[2]) >= 1.0: _gib(b[0], int(b[1]), "beute " + i)
	for b in Nachlass.von(i): _gib(b[0], int(b[1]), "nachlass " + i)

func _beute_gruppe(g: String) -> void:
	for i in Daten.FIGUREN: if Daten.FIGUREN[i].get("grp", "") == g: _beute(i)

func schafft(q: String) -> bool: return Q.get(q, {}).has(9)
