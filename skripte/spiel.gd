extends Node
## Spielstand und Regeln. Kennt keine Oberflaeche, meldet Aenderungen ueber Signale.

signal geaendert
signal meldung(text: String, farbe: Color)
signal aktion(art: String, wert: String)

const START_STUNDEN := 168
const PFAD := "user://zero_sky_spielstand.json"

var rufname := "Strippe"
var attr := {"kraft": 4, "flink": 4, "auge": 4, "kopf": 4, "stimme": 4}
var bonus := {}
var talente: Array = []
var stufe := 1
var xp := 0
var punkte := 0
var talent_offen := 0
var hp := 42
var geld := 40
var inv := {}
var waffe := "messer"
var ruestung := ""
var flaggen := {}
var quests := {}
var kisten := {}
var tote := {}
var ort := "alex"
var stunden := START_STUNDEN
var kira_hp := 46
## Orte, an denen du jemanden angegriffen hast: {ort: {"seit": Stunden, "tote": Zahl}}
var wut := {}
var schleicht := false
## 1 = Berlin, 2 = die Welt
var kapitel := 1
var flugzeit := 0
## Dein Ruf je Stadt, -100 bis 100
var ruf := {}
## Was du getan hast und wann: [[tat, stadt, flugzeit]]. Nachrichten reisen langsamer als du.
var taten: Array = []

func neu() -> void:
	bonus = {}; talente = []; stufe = 1; xp = 0; punkte = 0; talent_offen = 0
	geld = 40; inv = {"messer": 1, "tang": 2, "fisch": 1}; waffe = "messer"; ruestung = ""
	flaggen = {}; quests = {}; kisten = {}; tote = {}; ort = "alex"; stunden = START_STUNDEN; wut = {}
	kira_hp = 46; schleicht = false; kapitel = 1; flugzeit = 0; ruf = {}; taten = []
	hp = max_hp()

func f(n: String) -> bool:
	return flaggen.get(n, false)

func quest(id: String) -> int:
	return int(quests.get(id, 0))

func hat(ding: String, n := 1) -> bool:
	return int(inv.get(ding, 0)) >= n

func max_hp() -> int:
	return 26 + int(attr.kraft) * 4 + (stufe - 1) * 6 + (14 if "zaeh" in talente else 0)

func max_ap() -> int:
	var a := 6 + int(attr.flink) / 2
	if "wache" in talente: a += 1
	if ruestung != "": a -= int(Daten.GEGENSTAENDE[ruestung].get("minus", 0))
	return a

func schutz() -> int:
	var r := 0
	if ruestung != "": r = int(Daten.GEGENSTAENDE[ruestung].rs)
	if "salzhaut" in talente: r += 2
	return r

func ausweichen() -> int:
	return int(attr.flink) * 2

func fert(id: String) -> int:
	var a := attr
	var g := 0
	match id:
		"schiessen": g = 10 + a.auge * 5
		"nahkampf": g = 12 + a.kraft * 3 + a.flink * 2
		"reden": g = 8 + a.stimme * 5
		"mechanik": g = 8 + a.kopf * 5
		"heilen": g = 8 + a.kopf * 3 + a.auge * 2
		"schleichen": g = 8 + a.flink * 5
		"handeln": g = 8 + a.stimme * 3 + a.kopf * 2
		"hacken": g = 8 + a.kopf * 4 + a.auge
	g += int(bonus.get(id, 0))
	if "taktgefuehl" in talente and id in ["reden", "handeln"]: g += 15
	if "feinmech" in talente and id in ["mechanik", "hacken"]: g += 15
	return mini(g, 120)

func xp_bis(s: int) -> int:
	return 100 * s * (s + 1) / 2

func gib_xp(n: int) -> void:
	xp += n
	meldung.emit("+%d Erfahrung" % n, Stil.WASSER)
	while xp >= xp_bis(stufe):
		stufe += 1
		punkte += 12 + int(attr.kopf)
		if stufe % 2 == 0: talent_offen += 1
		hp = mini(hp + 12, max_hp())
		meldung.emit("Stufe %d erreicht. Punkte verteilen: Taste C" % stufe, Stil.SENF)
		Ton.fx("stufe")
	geaendert.emit()

func gib(ding: String, n := 1, still := false) -> void:
	inv[ding] = int(inv.get(ding, 0)) + n
	if not still:
		meldung.emit("Erhalten: %s%s" % [Daten.GEGENSTAENDE[ding].n, " ×%d" % n if n > 1 else ""], Stil.SALZ)
		Ton.fx("nehmen")
	geaendert.emit()

func nimm(ding: String, n := 1) -> void:
	inv[ding] = int(inv.get(ding, 0)) - n
	if inv[ding] <= 0:
		inv.erase(ding)
		if waffe == ding: waffe = "faust"
		if ruestung == ding: ruestung = ""
	geaendert.emit()

func ausruesten(ding: String) -> void:
	var g: Dictionary = Daten.GEGENSTAENDE[ding]
	if g.art == "waffe": waffe = "faust" if waffe == ding else ding
	elif g.art == "ruestung": ruestung = "" if ruestung == ding else ding
	Ton.fx("klick"); geaendert.emit()

func heile(ding: String) -> int:
	var g: Dictionary = Daten.GEGENSTAENDE[ding]
	var n := int(g.heil * (1.0 + fert("heilen") / 100.0)) if ding == "tang" else int(g.heil)
	var vor := hp
	hp = mini(hp + n, max_hp()); nimm(ding); Ton.fx("heilen")
	meldung.emit("%s: +%d Lebenspunkte" % [g.n, hp - vor], Stil.WASSER)
	return hp - vor

func preis(ding: String, kauf: bool) -> int:
	var w := float(Daten.GEGENSTAENDE[ding].wert)
	var h := clampf(fert("handeln") / 100.0, 0, 1)
	if kapitel == 2: w *= marktlage(ding) * (1.0 - ansehen(Daten.heimat(ort)) * (.0025 if kauf else -.0015))
	return maxi(1, int(round(w * (1.35 - .35 * h)))) if kauf else maxi(1, int(w * (.4 + .35 * h)))

## Wo der Himmel offen ist, waechst wieder etwas; wo der Schirm haelt, gibt es Strom und Munition
func marktlage(ding: String) -> float:
	var o := Daten.heimat(ort); var essen: bool = Daten.GEGENSTAENDE[ding].art == "heilung"; var muni: bool = Daten.GEGENSTAENDE[ding].art == "munition"
	if f(o + "_offen"): return .7 if essen else (1.35 if muni else 1.0)
	if f(o + "_zu"): return 1.35 if essen else (.7 if muni else 1.0)
	return 1.0

# --- Dialogsprache -----------------------------------------------------------
func pruefe(bed: Array) -> bool:
	for b in bed:
		var s: String = b
		var nein := s.begins_with("!")
		if nein: s = s.substr(1)
		var t := s.split(":")
		var ok := false
		match t[0]:
			"hat": ok = hat(t[1], int(t[2]) if t.size() > 2 else 1)
			"geld": ok = geld >= int(t[1])
			"quest": ok = quest(t[1]) == int(t[2])
			"ab": ok = quest(t[1]) >= int(t[2])
			"ruf": ok = ansehen(Daten.heimat(ort)) >= int(t[1])
			"tat": ok = weiss(Daten.heimat(ort), t[1])
			"min": ok = wert(t[1]) >= int(t[2])
			"max": ok = wert(t[1]) <= int(t[2])
			_: ok = f(s)
		if ok == nein: return false
	return true

func probe(p: Array) -> bool:
	return wert(p[0]) >= int(p[1])

func wert(id: String) -> int:
	return int(attr[id]) if attr.has(id) else fert(id)

func wertname(id: String) -> String:
	return Daten.ATTRIBUTE[id][0] if Daten.ATTRIBUTE.has(id) else Daten.FERTIGKEITEN[id][0]

func wirke(liste: Array) -> void:
	for w in liste:
		var t: PackedStringArray = (w as String).split(":")
		match t[0]:
			"set": flaggen[t[1]] = true
			"gib": gib(t[1], int(t[2]))
			"nimm": nimm(t[1], int(t[2]))
			"geld":
				geld += int(t[1]); meldung.emit("%+d Watt" % int(t[1]), Stil.SENF)
			"xp": gib_xp(int(t[1]))
			"fert": bonus[t[1]] = int(bonus.get(t[1], 0)) + int(t[2]); meldung.emit("%s +%s" % [Daten.FERTIGKEITEN[t[1]][0], t[2]], Stil.WASSER)
			"quest": setze_quest(t[1], int(t[2]))
			"einmal":
				if not f(t[1]):
					flaggen[t[1]] = true
					wirke([":".join(t.slice(2))])
			"heile": hp = max_hp(); kira_hp = 46; Ton.fx("heilen")
			"ruhe":
				hp = max_hp(); kira_hp = 46; Ton.fx("heilen"); zeit_vergeht(10)
			"ton": Ton.fx(t[1])
			"station": entscheide(t[1])
			"ruf": aendere_ruf(Daten.heimat(ort) if t.size() < 3 else t[1], int(t[-1]))
			"tat": tu(t[1])
			"beitritt": flaggen["begleiter"] = true; aktion.emit("beitritt", "")
			"austritt": flaggen.erase("begleiter"); aktion.emit("austritt", "")
			_: aktion.emit(t[0], t[1] if t.size() > 1 else "")
	_merke_taten(); geaendert.emit()

## Was gerade geschehen ist, wird zur Tat und spricht sich herum
func _merke_taten() -> void:
	if kapitel != 2: return
	var o := Daten.heimat(ort)
	for t in Folgen.TATEN:
		if Folgen.TATEN[t].o == o and pruefe(Folgen.TATEN[t].f) and f(o + "_zugang"): tu(t)

func setze_quest(id: String, st: int) -> void:
	if quest(id) >= st or (st == 1 and f(str(Daten.QUEST_PERSON.get(id, "")) + "_tot")): return
	quests[id] = st
	meldung.emit({9: "Erledigt: ", 8: "Gescheitert: "}.get(st, "Auftrag: ") + Daten.QUESTS[id][0], Stil.KORALLE if st == 8 else Stil.SENF)
	Ton.fx("quest"); geaendert.emit()

## Eine namentlich bekannte Person ist tot: merken und Auftraege scheitern lassen
func person_tot(id: String) -> void:
	flaggen[id + "_tot"] = true
	for q in Daten.QUEST_PERSON:
		if Daten.QUEST_PERSON[q] == id and quest(q) > 0: setze_quest(q, 8)
	if id == "juno": flaggen.erase("juno_heim")

# --- Ruf ------------------------------------------------------------------------------
const RUFWORTE := [[60, "Man singt über dich"], [30, "Geschätzt"], [10, "Gern gesehen"], [-9, "Unbekannt"], [-29, "Schief angesehen"], [-59, "Verhasst"], [-999, "Gefürchtet"]]

func aendere_ruf(o: String, n: int) -> void:
	if kapitel != 2 or not Daten.STAEDTE.has(o) or n == 0: return
	ruf[o] = clampi(int(ruf.get(o, 0)) + n, -100, 100)
	meldung.emit("Ruf in %s %+d  (%s)" % [Daten.ORTE[o].n, n, rufwort(o)], Stil.WASSER if n > 0 else Stil.KORALLE)

func tu(id: String) -> void:
	for t in taten: if t[0] == id: return
	taten.append([id, Daten.heimat(ort), flugzeit])

## Funk ist schneller als der Kormoran, braucht aber eine Nacht, bis ihn jemand weitererzaehlt: Auf kurzen Fluegen bist du vor deinem Ruf da
func weiss(o: String, id: String) -> bool:
	for t in taten:
		if t[0] == id: return t[1] == o or flugzeit - int(t[2]) >= reisezeit(t[1], o) / 2 + 10
	return false

func neuigkeiten(o: String) -> Array:
	return taten.filter(func(t): return t[1] != o and Daten.TATEN.has(t[0]) and weiss(o, t[0])).map(func(t): return t[0])

## Eigener Ruf in der Stadt plus das, was man aus der Ferne gehoert hat
func ansehen(o: String) -> int:
	var n := int(ruf.get(o, 0))
	for t in neuigkeiten(o): n += int(Daten.TATEN[t].w)
	return clampi(n, -100, 100)

func rufwort(o: String) -> String:
	var n := ansehen(o)
	for r in RUFWORTE: if n >= r[0]: return r[1]
	return ""

func morde() -> int:
	var n := 0
	for o in wut: n += int(wut[o].tote)
	return n

func zeit_vergeht(n: int) -> void:
	stunden -= n
	if kapitel == 2:
		flugzeit += n; meldung.emit("%d Stunden vergangen. Tag %d der Reise." % [n, 1 + flugzeit / 24], Stil.SENF); return
	meldung.emit("%d Stunden vergangen. Der Zähler steht auf %d." % [n, maxi(stunden, 0)], Stil.SENF)
	if stunden <= 0 and not f("ende_da"): aktion.emit("ende", "spaet")

func reisezeit(a: String, b: String) -> int:
	if kapitel == 2: # Grosskreis, der Kormoran schafft 420 km/h
		a = Daten.heimat(a); b = Daten.heimat(b)
		var p: Array = [a, b].map(func(o): return (Daten.STAEDTE[o].STADT.lage if Daten.STAEDTE.has(o) else Daten.BERLIN) * PI / 180.0)
		return maxi(2, roundi(acos(clampf(sin(p[0].y) * sin(p[1].y) + cos(p[0].y) * cos(p[1].y) * cos(p[0].x - p[1].x), -1, 1)) * 6371 / 420.0))
	var k := "%s-%s" % [a, b]
	return Daten.WEGE.get(k, Daten.WEGE.get("%s-%s" % [b, a], 10))

# --- Die Welt --------------------------------------------------------------------
## Wie viele der zehn Stationen entschieden sind
func entschieden() -> int:
	return Daten.REIHE.filter(func(o): return f(o + "_offen") or f(o + "_zu")).size()

## Freigegebene Stationen, Berlin zaehlt mit
func offene() -> int:
	return (["berlin"] + Daten.REIHE).filter(func(o): return f(o + "_offen")).size()

func station_frei(o: String) -> bool:
	return Daten.stadt(o).STATION.frei.any(func(b): return pruefe(b))

func entscheide(art: String) -> void:
	var o := Daten.heimat(ort)
	if f(o + "_offen") or f(o + "_zu"): return
	flaggen[o + "_" + art] = true; setze_quest(o, 9); gib_xp(150); Ton.fx("flut" if art == "offen" else "glocke", -4)
	tu(o + ("_zu" if art == "zu" else ("_offen_b" if f(o + "_bereit") else "_offen_n"))); aktion.emit("himmel", art)
	if art == "offen": aendere_ruf(o, 12 if f(o + "_bereit") else -20)
	var n := entschieden()
	if n >= Daten.REIHE.size(): setze_quest("schirm", 9); aktion.emit("ende", "welt")
	else: meldung.emit("%d von 10 Stationen entschieden." % n, Stil.WASSER)

## Berlin ist entschieden, die Welt geht auf
func beginne_welt(berlin_offen: bool) -> void:
	kapitel = 2; ort = "berlin"; flugzeit = 0; flaggen.erase("ende_da"); wut = {}
	flaggen["berlin_offen" if berlin_offen else "berlin_zu"] = true; hp = max_hp(); kira_hp = 46
	setze_quest("schirm", 1)

# --- Speichern ----------------------------------------------------------------
const FELDER := ["rufname", "attr", "bonus", "talente", "stufe", "xp", "punkte", "talent_offen", "hp", "geld", "inv", "waffe", "ruestung", "flaggen", "quests", "kisten", "tote", "ort", "stunden", "kira_hp", "wut", "kapitel", "flugzeit", "ruf", "taten"]

func speichern(zelle := Vector2i(-1, -1)) -> bool:
	var d := {}
	for k in FELDER: d[k] = get(k)
	d["zelle"] = [zelle.x, zelle.y]
	var h := FileAccess.open(PFAD, FileAccess.WRITE)
	if h == null: return false
	h.store_string(JSON.stringify(d)); h.close()
	return true

func gibt_stand() -> bool:
	if not FileAccess.file_exists(PFAD): _hole_alten_stand()
	return FileAccess.file_exists(PFAD)

## Das Spiel hiess frueher "Neonflut" und speicherte in dessen Ordner.
func _hole_alten_stand() -> void:
	var alt := OS.get_user_data_dir().get_base_dir().path_join("Neonflut/neonflut_spielstand.json")
	if not FileAccess.file_exists(alt): return
	var h := FileAccess.open(PFAD, FileAccess.WRITE)
	if h: h.store_string(FileAccess.get_file_as_string(alt)); h.close()

func laden() -> Vector2i:
	wut = {}; kapitel = 1; flugzeit = 0; ruf = {}; taten = []
	var d = JSON.parse_string(FileAccess.get_file_as_string(PFAD))
	if not d is Dictionary: return Vector2i(-2, -2)
	for k in FELDER:
		if d.has(k):
			var alt = get(k)
			if alt is int: set(k, int(d[k]))
			else: set(k, d[k])
	for k in attr: attr[k] = int(attr[k])
	geaendert.emit()
	return Vector2i(int(d.zelle[0]), int(d.zelle[1]))
