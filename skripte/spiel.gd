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
## Gelernte Talente (siehe Talente) und wie viele noch zu waehlen sind
var gelernt: Array = []
var lern_offen := 0
var stufe := 1
var xp := 0
var punkte := 0
var talent_offen := 0
## Alle fuenf Stufen ein Attributpunkt
var attr_offen := 0
var wunden: Array = []
var hp := 42
var geld := 40
var inv := {}
var waffe := "messer"
## Was die Figur anhat: Platz -> Gegenstand (siehe Tracht). "ruestung" ist der Koerper
var tracht := {}
var ruestung: String:
	get: return tracht.get("koerper", "")
	set(v): tracht["koerper"] = v
var waffe2 := ""
var guertel: Array = ["", "", ""]
var flaggen := {}
var quests := {}
var kisten := {}
var tote := {}
## Wer wo liegt: {Ort: [{i Figur, m Marke, z Feld, a Bewegung, r Richtung, b Beute, t Stunde}]}
var leichen := {}
var ort := "alex"
var stunden := START_STUNDEN
## Wer mitreist (hoechstens zwei), wie es ihnen geht und was sie von dir halten
var team: Array = []
var team_hp := {}
var naehe := {}
## Orte, an denen du jemanden angegriffen hast: {ort: {"seit": Stunden, "tote": Zahl}}
var wut := {}
var schleicht := false
## 1 = Berlin, 2 = die Welt
var kapitel := 1
## Ausgebaute Teile (siehe ausbau.gd), was schon aufgehoben ist und die Zahl, aus der sich die Fundstellen ergeben
var ausbau := {}
var funde := {}
var keim := 0
## Reisekarte von Berlin: wo das Boot liegt und welche Felder schon zu sehen sind (0/1 je Feld)
var boot: Array = []
var aufgedeckt := ""
var flugzeit := 0
## Zwischenlandung auf dem Wrack: wer dort ist und wohin es danach geht
var see := ""
var flugziel := ""
## Wie laut du die anderen hoerst, seit du dich angesteckt hast (0 bis 100)
var rauschen := 0
## Was in Moebeln noch steckt, was man daran entdeckt hat, wo man beim Stehlen erwischt wurde, was man sich notiert hat
var moebel := {}
var reste := {}
var ertappt := {}
var notizen := {}
## Dein Ruf je Stadt, -100 bis 100
var ruf := {}
## Was du getan hast und wann: [[tat, stadt, flugzeit]]. Nachrichten reisen langsamer als du.
var taten: Array = []

func neu() -> void:
	bonus = {}; talente = []; gelernt = []; lern_offen = 0; stufe = 1; xp = 0; punkte = 0; talent_offen = 0; attr_offen = 0; wunden = []
	geld = 40; inv = {"messer": 1, "tang": 2, "wasser": 1}; waffe = "messer"; tracht = {}; waffe2 = ""; guertel = ["tang", "wasser", ""]
	flaggen = {"akt1": true}; quests = {}; kisten = {}; tote = {}; leichen = {}; ort = "alex"; stunden = START_STUNDEN; wut = {}
	team = []; team_hp = {}; naehe = {}; schleicht = false; kapitel = 1; flugzeit = 0; ruf = {}; taten = []; rauschen = 0; moebel = {}; reste = {}; ertappt = {}; notizen = {}
	ausbau = {}; funde = {}; keim = randi() % 100000; boot = []; aufgedeckt = ""
	hp = max_hp()

## Etwas Wichtiges beobachtet: steht danach unter Auftraege
func notiere(id: String, t: String) -> void:
	if notizen.get(id, "") == t: return
	notizen[id] = t; meldung.emit("Notiert (Taste J)", Stil.WASSER)

func f(n: String) -> bool:
	return flaggen.get(n, false)

func quest(id: String) -> int:
	return int(quests.get(id, 0))

func hat(ding: String, n := 1) -> bool:
	return int(inv.get(ding, 0)) >= n

## Implantat eingebaut und seine Nebenwirkung nicht behoben (Dr. Lin in Suzhou)
func neben(t: String) -> bool: return t in talente and not f("mild_" + t)

func max_hp() -> int:
	return 26 + int(attr.kraft) * 4 + (mini(stufe, 20) - 1) * 4 + maxi(0, stufe - 20) * 3 + Talente.leben() + (14 if "zaeh" in talente else 0) - (8 if neben("schattenhaut") else 0) - (10 if neben("nanoblut") else 0) + [0, 8, 16, 26][Ausbau.stufe("filter")]

func max_ap() -> int:
	var a := 6 + int(attr.flink) / 2
	if "wache" in talente: a += 1
	a += [0, 1, 1, 2][Ausbau.stufe("gelenke")]
	if neben("ballast"): a -= 1
	if "adrenalin" in talente and hp * 2 < max_hp(): a += 2
	if "bein" in wunden: a -= 2
	if Talente.hat("dauerlauf"): a += 1
	a += (maxi(0, Tracht.mod("ap")) if Talente.hat("berg") else Tracht.mod("ap")) - (2 if Tracht.ueberladen() else 0)
	return maxi(a, 3)

func schutz() -> int:
	var s := Tracht.schutz(); return roundi((s.hieb + s.stich + s.hitze + s.strom) / 4.0)
func schutz_gegen(a: String) -> int: return Tracht.schutz()[a]

func ausweichen() -> int:
	return int(attr.flink) * 2 + (8 if Ausbau.stufe("gelenke") > 1 else 0) + (maxi(0, Tracht.mod("ausweichen")) if Talente.hat("berg") else Tracht.mod("ausweichen")) + (6 if Tracht.satz("leicht") else 0)

## Schwelle eines Schlosses fuer dich
func schloss(n: int) -> int: return n - (15 if "klettfinger" in talente else 0) - (12 if Talente.hat("dietrich") else 0)

func fert(id: String) -> int:
	var a := attr
	var g := 0
	match id:
		"schiessen": g = 10 + a.auge * 5
		"nahkampf": g = 12 + a.kraft * 3 + a.flink * 2
		"reden": g = 8 + a.stimme * 5
		"mechanik": g = 8 + a.kopf * 5
		"heilen": g = 8 + a.kopf * 3 + a.auge * 2
		"schleichen": g = 8 + a.flink * 5 + (8 if waffe != "faust" and Waffen.fam(waffe) == "klinge" and Waffen.umbau("b", waffe) else 0)
		"handeln": g = 8 + a.stimme * 3 + a.kopf * 2
		"hacken": g = 8 + a.kopf * 4 + a.auge
	g += int(bonus.get(id, 0))
	if "taktgefuehl" in talente and id in ["reden", "handeln"]: g += 15
	if id == "reden" and Talente.hat("kenner"): g += 8
	if "feinmech" in talente and id in ["mechanik", "hacken"]: g += 15
	for m in FERT_MOD: if m in talente and (neben(m) or int(FERT_MOD[m].get(id, 0)) > 0): g += int(FERT_MOD[m].get(id, 0))
	if "kopf" in wunden and id in ["hacken", "mechanik", "schiessen"]: g -= 12
	if "arm" in wunden and id in ["schiessen", "nahkampf"]: g -= 12
	if id == "hacken": g += [0, 5, 12, 20][Ausbau.stufe("schirm")]
	if id == "schiessen": g += [0, 4, 10, 10][Ausbau.stufe("visier")]
	g += Tracht.mod(id)
	return clampi(g, 1, 120)

const FERT_MOD := {"schattenhaut": {"schleichen": 25}, "eisenlunge": {"schleichen": -12}, "kaltauge": {"reden": -10}, "traumauge": {"hacken": 20}, "hydraulik": {"mechanik": -12}, "spiegelhaut": {"schleichen": -25}, "zweitstimme": {"handeln": -12}, "klettfinger": {"schiessen": -8}, "totmann": {"schiessen": -6, "nahkampf": -6}}
const WUNDEN := {"arm": ["Arm verletzt", "−12 auf Schießen und Nahkampf"], "bein": ["Bein verletzt", "−2 Aktionspunkte"], "kopf": ["Kopf getroffen", "−12 auf Hacken, Technik und Schießen"]}

## Schwere Treffer hinterlassen Verletzungen. Aerzte, Schlaf und Klarsaft helfen, und wer gut heilt, braucht nur Verbaende
func verwunde(w: String) -> void:
	if w in wunden: return
	wunden.append(w); meldung.emit("%s: %s. Arzt, Schlaf oder Klarsaft helfen." % WUNDEN[w], Stil.KORALLE); geaendert.emit()

func xp_bis(s: int) -> int:
	return 24 * s * s + 76 * s
const HOECHSTE := 50

## Was eine Stufe bringt
func _steige() -> void:
	stufe += 1; punkte += 8 + int(attr.kopf) / 2 + (3 if Talente.hat("schueler") else 0)
	if stufe % 3 == 0: lern_offen += 1
	if stufe % 5 == 0: attr_offen += 1

func gib_xp(n: int) -> void:
	xp += n
	meldung.emit("+%d Erfahrung" % n, Stil.WASSER)
	while stufe < HOECHSTE and xp >= xp_bis(stufe):
		_steige(); hp = mini(hp + 8, max_hp())
		meldung.emit("Stufe %d erreicht. %s: Taste C" % [stufe, "Ein neues Talent wartet" if stufe % 3 == 0 else "Punkte verteilen"], Stil.SENF)
		Ton.fx("stufe")
	geaendert.emit()

func gib(ding: String, n := 1, still := false) -> void:
	inv[ding] = int(inv.get(ding, 0)) + n
	if Daten.GEGENSTAENDE[ding].get("art", "") == "quest": flaggen["hatte_" + ding] = true
	if Nachlass.WISSEN.has(ding): wirke(Nachlass.WISSEN[ding])
	if not still:
		meldung.emit("Erhalten: %s%s" % [Daten.GEGENSTAENDE[ding].n, " ×%d" % n if n > 1 else ""], Stil.SALZ)
		Ton.fx("munition" if Daten.GEGENSTAENDE[ding].get("art", "") == "munition" else "nehmen")
	geaendert.emit()

func nimm(ding: String, n := 1) -> void:
	inv[ding] = int(inv.get(ding, 0)) - n
	if inv[ding] <= 0:
		inv.erase(ding)
		if waffe == ding: waffe = waffe2 if waffe2 != "" else "faust"; waffe2 = ""
		if waffe2 == ding: waffe2 = ""
		for p in tracht: if tracht[p] == ding: tracht[p] = ""
	geaendert.emit()

func ausruesten(ding: String) -> void:
	var g: Dictionary = Daten.GEGENSTAENDE[ding]
	if g.art == "waffe":
		if waffe == ding: waffe = "faust"
		else:
			if waffe2 == ding: waffe2 = "" if waffe == "faust" else waffe
			waffe = ding
	elif g.art == "ruestung":
		var p: String = g.platz
		if tracht.get(p, "") == ding: tracht[p] = ""
		elif not Tracht.kraft_da(ding): meldung.emit("%s: Dafür brauchst du Kraft %d." % [g.n, int(g.kraft)], Stil.KORALLE); Ton.fx("fehler", -8); return
		else: tracht[p] = ding
		hp = mini(hp, max_hp())
	Ton.fx("nachladen" if g.has("mun") and waffe == ding else "nehmen"); geaendert.emit()

func heile(ding: String) -> int:
	var g: Dictionary = Daten.GEGENSTAENDE[ding]
	var n := int(g.heil * (1.0 + fert("heilen") / 100.0)) if ding == "tang" else int(g.heil)
	if Talente.hat("magen"): n = int(n * 1.25)
	if neben("adrenalin"): n = int(n * .75)
	if not wunden.is_empty() and (ding == "tran" or (ding == "tang" and fert("heilen") >= 50)): meldung.emit("%s: versorgt." % WUNDEN[wunden.pop_back()][0], Stil.WASSER)
	var vor := hp
	hp = mini(hp + n, max_hp()); nimm(ding); Ton.fx("heilen")
	meldung.emit("%s: +%d Lebenspunkte" % [g.n, hp - vor], Stil.WASSER)
	return hp - vor

func preis(ding: String, kauf: bool) -> int:
	var w := float(Daten.GEGENSTAENDE[ding].wert)
	var h := clampf(fert("handeln") / 100.0, 0, 1)
	if kapitel == 2: w *= marktlage(ding) * (1.0 - ansehen(Daten.heimat(ort)) * (.0025 if kauf else -.0015))
	if kauf and "marktader" in talente: w *= .84
	if Talente.hat("feilscher"): w *= .9 if kauf else 1.1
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
			"talent": ok = t[1] in talente
			"viele": ok = flaggen.keys().filter(func(k): return (k as String).begins_with(t[1])).size() >= int(t[2])
			"min": ok = wert(t[1]) >= int(t[2])
			"max": ok = wert(t[1]) <= int(t[2])
			"zorn": ok = int(wut.get(t[1], {}).get("tote", 0)) > 0 # dort redet niemand mehr mit dir
			_: ok = f(s)
		if ok == nein: return false
	return true

func probe(p: Array) -> bool:
	return wert(p[0]) + (12 if int(p[1]) > 10 and Daten.FERTIGKEITEN.has(p[0]) and Talente.hat("legende") else 0) >= int(p[1])

func wert(id: String) -> int:
	if id == "rauschen": return rauschen
	if id == "freiwillige": return Haus.freiwillige()
	return int(attr[id]) + (2 if id == "kraft" and "hydraulik" in talente else 0) if attr.has(id) else fert(id)

func wertname(id: String) -> String:
	return Daten.ATTRIBUTE[id][0] if Daten.ATTRIBUTE.has(id) else Daten.FERTIGKEITEN[id][0]

func wirke(liste: Array) -> void:
	for w in liste:
		var t: PackedStringArray = (w as String).split(":")
		match t[0]:
			"set": flaggen[t[1]] = true
			"los": flaggen.erase(t[1])
			"gib": gib(t[1], int(t[2]))
			"nimm": nimm(t[1], int(t[2]))
			"geld":
				geld += int(t[1]); Ton.fx("geld", -7); meldung.emit("%+d Watt" % int(t[1]), Stil.SENF)
			"xp": gib_xp(int(t[1]))
			"fert": bonus[t[1]] = int(bonus.get(t[1], 0)) + int(t[2]); meldung.emit("%s +%s" % [Daten.FERTIGKEITEN[t[1]][0], t[2]], Stil.WASSER)
			"quest": setze_quest(t[1], int(t[2]))
			"einmal":
				if not f(t[1]):
					flaggen[t[1]] = true
					wirke([":".join(t.slice(2))])
			"heile": hp = max_hp(); wunden = []; team_hp = {}; Ton.fx("heilen")
			"ruhe" when Nacht.steht_aus() and ort == "alex": aktion.emit("nacht", "warten") # wer sich heute schlafen legt, wacht im Dunkeln auf
			"ruhe":
				hp = max_hp(); wunden = []; team_hp = {}; Ton.fx("heilen"); zeit_vergeht(10)
			"ton": Ton.fx(t[1])
			"rausch" when int(t[1]) > 1 and Talente.hat("lunge") and not t.size() > 2: wirke(["rausch:%d:x" % maxi(1, int(t[1]) * 2 / 3)])
			"rausch": rauschen = clampi(rauschen + (int(t[1]) if int(t[1]) <= 0 or Tracht.mod("rausch") == 0 else maxi(1, int(t[1]) * (100 + Tracht.mod("rausch")) / 100)), 0, 100)
			"akt": aktion.emit("akt", t[1] + ":" + t[2])
			"station": entscheide(t[1])
			"aufbrechen":
				var hier := Daten.heimat(ort); flaggen[hier + "_gewalt"] = true; aendere_ruf(hier, -15); setze_quest(hier, 2)
			"ruf": aendere_ruf(Daten.heimat(ort) if t.size() < 3 else t[1], int(t[-1]))
			"tat": tu(t[1])
			"einbau": aktion.emit("einbau", t[1])
			"mild": flaggen["mild_" + t[1]] = true; meldung.emit("%s eingestellt: keine Nebenwirkung mehr" % Daten.IMPLANTATE[t[1]][0], Stil.WASSER)
			"nah": mag(t[1], int(t[2]))
			"tove": Ausbau.finde_tove(t[1])
			"schaden": hp = maxi(1, hp - int(t[1])); Ton.fx("treffer_fleisch", -6); meldung.emit("−%s Lebenspunkte" % t[1], Stil.KORALLE)
			"sicht": Spree.vorbereiten(); Spree.decke_auf(Vector2(float(t[1]), float(t[2])), float(t[3])); meldung.emit("Deine Karte ist größer geworden.", Stil.WASSER)
			"treibe":
				var q := Vector2(boot[0], boot[1]) + Vector2.from_angle(randf() * TAU) * randf_range(260, 520); q = q.clamp(Vector2(60, 60), Spree.MASSE - Vector2(60, 60))
				if q.distance_to(Spree.LAGE.teufelsberg) < Spree.GUERTEL + 60: q = Spree.LAGE.teufelsberg + Vector2(Spree.GUERTEL + 200, -120)
				boot = [q.x, q.y]; Spree.decke_auf(q, 150); zeit_vergeht(2)
			"wunde": verwunde(t[1])
			"zeit": zeit_vergeht(int(t[1]))
			"beitritt": tritt_bei(t[1] if t.size() > 1 else "kira")
			"austritt": tritt_aus(t[1] if t.size() > 1 else "kira")
			_: aktion.emit(t[0], t[1] if t.size() > 1 else "")
	_merke_taten(); Crew.pruefe_gezaehlt(); geaendert.emit()

## Was gerade geschehen ist, wird zur Tat und spricht sich herum
func _merke_taten() -> void:
	if kapitel != 2: return
	var o := Daten.heimat(ort)
	for t in Folgen.TATEN:
		if Folgen.TATEN[t].o == o and pruefe(Folgen.TATEN[t].f) and f(o + "_zugang"): tu(t)

# --- Begleiter --------------------------------------------------------------------------
const TEAM := {"kira": ["begleiter", 46], "zehn": ["mit_zehn", 78], "pip": ["mit_pip", 50]}

func team_max(id: String) -> int: return int((int(TEAM[id][1]) + (stufe - 1) * 5) * (1.25 if Talente.hat("anfuehrer") else 1.0))
func team_leben(id: String) -> int: return clampi(int(team_hp.get(id, team_max(id))), 1, team_max(id))

## Naehe zu einem Begleiter aendern. Wer zu oft enttaeuscht wird, geht
func mag(id: String, n: int) -> void:
	if not id in team or n == 0: return
	naehe[id] = clampi(int(naehe.get(id, 0)) + n, -12, 15)
	meldung.emit("%s %s." % [Daten.FIGUREN[id].n, "gefällt das" if n > 0 else "gefällt das nicht"], Stil.WASSER if n > 0 else Stil.KORALLE)
	if naehe[id] <= -8:
		aktion.emit("sagt", "%s|%s" % [id, {"kira": "Ich steige aus. Nicht aus dem Boot. Aus dem hier.", "zehn": "ICH GEHE JETZT. ICH HABE GELERNT, DASS MAN DAS DARF.", "pip": "Ein König weiß, wann er abdankt. Leb wohl."}[id]]); naehe[id] = -4; tritt_aus(id)

func tritt_bei(id: String) -> void:
	if id in team: return
	if team.size() >= 2: meldung.emit("Im Kormoran ist nur Platz für zwei Begleiter.", Stil.KORALLE); Ton.fx("fehler", -10); return
	team.append(id); flaggen[TEAM[id][0]] = true; aktion.emit("beitritt", id)

func tritt_aus(id: String) -> void:
	team.erase(id); flaggen.erase(TEAM[id][0]); aktion.emit("austritt", id)

func setze_quest(id: String, st: int) -> void:
	if quest(id) >= st or (st == 1 and f(str(Daten.QUEST_PERSON.get(id, "")) + "_tot")): return
	quests[id] = st
	if st == 1 and not _pruefend: pruefe_auftraege([], id)
	meldung.emit({9: "Erledigt: ", 8: "Gescheitert: "}.get(st, "Auftrag: ") + Daten.QUESTS[id][0], Stil.KORALLE if st == 8 else Stil.SENF)
	Ton.fx("quest"); geaendert.emit()

## Eine namentlich bekannte Person ist tot: merken und Auftraege scheitern lassen
func person_tot(id: String) -> void:
	flaggen[id + "_tot"] = true; flaggen.erase(id + "_mit"); flaggen.erase(id + "_bleibt")
	for q in Daten.QUEST_PERSON:
		if Daten.QUEST_PERSON[q] == id and quest(q) > 0: setze_quest(q, 8)
	if id == "juno": flaggen.erase("juno_heim")
	wirke(Nachlass.FOLGE.get(id, []))

## Wer nicht mehr hilft: Tote, und alle an einem Ort, an dem es durch deine Hand Tote gab
func stumme() -> Array:
	var r: Array = []
	for f: String in flaggen: if f.ends_with("_tot") and flaggen[f] and Daten.FIGUREN.has(f.trim_suffix("_tot")): r.append(f.trim_suffix("_tot"))
	if f("kalle_weg") and not "kalle" in r: r.append("kalle")
	for o in wut: if int(wut[o].tote) > 0: for i in Daten.FIGUREN: if Daten.FIGUREN[i].get("grp", "") == o and not i in r and not (i == "juno" and not f("juno_heim")): r.append(i)
	return r

## Welche offenen Auftraege gehen mit den Fehlenden nicht mehr, die ohne sie noch gegangen waeren? (siehe ausweg.gd)
var _pruefend := false
func pruefe_auftraege(vorher: Array, nur := "") -> void:
	var weg := stumme(); if weg.is_empty() or _pruefend: return
	var offen: Array = quests.keys().filter(func(q): return quests[q] > 0 and quests[q] < 8 and (nur == "" or q == nur)); if offen.is_empty(): return
	var karten: Array = Ausweg.BERLIN if kapitel == 1 else (Daten.karten(Daten.heimat(ort)) if nur != "" else Daten.REIHE.map(func(o): return Daten.karten(o)).reduce(func(x, y): return x + y, []))
	var st := {"flaggen": flaggen.duplicate(), "inv": inv, "quests": quests, "kisten": kisten, "zorn": wut.keys().filter(func(o): return int(wut[o].tote) > 0)}
	var a := Ausweg.rechne(karten, vorher, st.merged({"zorn": []}, true)); var b := Ausweg.rechne(karten, weg, st); var hin: Array = offen.filter(func(q): return a.schafft(q) and not b.schafft(q))
	_pruefend = true
	for q in hin:
		if hin.size() > 3: quests[q] = 8
		else: setze_quest(q, 8)
	_pruefend = false
	if hin.size() > 3: meldung.emit("%d Aufträge sind gescheitert. Es redet niemand mehr mit dir, der dabei helfen könnte." % hin.size(), Stil.KORALLE); Ton.fx("quest"); geaendert.emit()

# --- Ruf ------------------------------------------------------------------------------
const RUFWORTE := [[60, "Man singt über dich"], [30, "Geschätzt"], [10, "Gern gesehen"], [-9, "Unbekannt"], [-29, "Schief angesehen"], [-59, "Verhasst"], [-999, "Gefürchtet"]]

func aendere_ruf(o: String, n: int) -> void:
	if kapitel != 2 or not Daten.STAEDTE.has(o) or n == 0: return
	if n > 0 and neben("marktader"): n = ceili(n * .75)
	if n > 0 and Talente.hat("name"): n = ceili(n * 1.5)
	ruf[o] = clampi(int(ruf.get(o, 0)) + n, -100, 100)
	meldung.emit("Ruf in %s %+d  (%s)" % [Daten.ORTE[o].n, n, rufwort(o)], Stil.WASSER if n > 0 else Stil.KORALLE)

func tu(id: String) -> void:
	for t in taten: if t[0] == id: return
	taten.append([id, Daten.heimat(ort), flugzeit])
	var m: Dictionary = Daten.MEINUNG.get(id, {})
	for a in Reise.MEINUNG_JEDE: if id == Daten.heimat(ort) + "_" + a: m = Reise.MEINUNG_JEDE[a]
	for b in team.duplicate():
		if m.has(b): aktion.emit("sagt", "%s|%s" % [b, m[b][1]]); mag(b, m[b][0])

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
		var p: Array = [a, b].map(func(o): return (Daten.STAEDTE[o].STADT.lage if Daten.STAEDTE.has(o) else Daten.ORTE.get(o, {}).get("lage", Daten.BERLIN)) * PI / 180.0)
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
	return f(o + "_gewalt") or Daten.stadt(o).STATION.frei.any(func(b): return pruefe(b))

## Notausgang: Wer in einer Stadt getoetet hat, bekommt das Pult auch ohne Hilfe auf. Es kostet Blut, einen Tag und den Ruf
func aufbrechbar(o: String) -> bool:
	return stumme().any(func(i): return Daten.FIGUREN[i].get("grp", "") == o or Daten.stadt(o).FIGUREN.has(i))

func entscheide(art: String) -> void:
	var o := Daten.heimat(ort)
	if f(o + "_offen") or f(o + "_zu"): return
	flaggen[o + "_" + art] = true; setze_quest(o, 9); gib_xp(150); Ton.fx("flut" if art == "offen" else "glocke", -4)
	tu(o + ("_zu" if art == "zu" else ("_offen_b" if f(o + "_bereit") else "_offen_n"))); aktion.emit("himmel", art)
	if art == "offen": aendere_ruf(o, 12 if f(o + "_bereit") else -20)
	var n := entschieden()
	Crew.haus_sucht()
	if n >= Daten.REIHE.size(): setze_quest("schirm", 9); setze_quest("haus", 1); aktion.emit("haus", "leer")
	else: meldung.emit("%d von 10 Stationen entschieden." % n, Stil.WASSER)

## Berlin ist entschieden, die Welt geht auf
func beginne_welt(berlin_offen: bool) -> void:
	kapitel = 2; ort = "berlin"; flugzeit = 0; flaggen.erase("ende_da"); wut = {}
	setze_quest("crew", 2); flaggen["berlin_offen" if berlin_offen else "berlin_zu"] = true; hp = max_hp(); team_hp = {}
	setze_quest("schirm", 1)

# --- Speichern ----------------------------------------------------------------
## Aussehen der Spielfigur aus dem Figuren-Builder, siehe Aussehen.VORGABE
var aussehen := {}
const FELDER := ["ausbau", "funde", "keim", "boot", "aufgedeckt", "aussehen", "rufname", "attr", "bonus", "talente", "gelernt", "lern_offen", "stufe", "xp", "punkte", "talent_offen", "attr_offen", "wunden", "hp", "geld", "inv", "waffe", "waffe2", "tracht", "guertel", "flaggen", "quests", "kisten", "tote", "leichen", "ort", "stunden", "team", "team_hp", "naehe", "wut", "kapitel", "flugzeit", "ruf", "taten", "see", "flugziel", "rauschen", "moebel", "reste", "ertappt", "notizen"]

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

const ALTES_AUSSEHEN := {"kleidung": "erde", "haltung": {}, "alter": 41.0, "frisur": 2, "bart": 2, "haarfarbe": 0, "auge": 0, "hut": "brille", "verband": ["verbandarm"], "brand": [1], "dreck": 1.0}
func laden() -> Vector2i:
	gelernt = []; lern_offen = 0; tracht = {}; waffe2 = ""; guertel = ["tang", "wasser", ""]; wut = {}; leichen = {}; kapitel = 1; flugzeit = 0; ruf = {}; taten = []; wunden = []; attr_offen = 0; aussehen = {}; ausbau = {}; funde = {}; keim = 0; boot = []; aufgedeckt = ""; rauschen = 0; moebel = {}; reste = {}; ertappt = {}; notizen = {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(PFAD))
	if not d is Dictionary: return Vector2i(-2, -2)
	for k in FELDER:
		if d.has(k):
			var alt = get(k)
			if alt is int: set(k, int(d[k]))
			else: set(k, d[k])
	if not d.has("tracht") and d.get("ruestung", "") != "": tracht = {"koerper": d.ruestung} # Spielstaende von frueher kannten nur eine Ruestung
	for k in attr: attr[k] = int(attr[k])
	if not d.has("gelernt"): # Spielstaende von frueher: neue Stufen, Talente statt Implantate beim Aufstieg
		lern_offen = stufe / 3 + talent_offen; talent_offen = 0
		while stufe < HOECHSTE and xp >= xp_bis(stufe): _steige()
	for k in ["nacht_an", "abholer_feind", "n_blind", "n_hinterhalt"]: flaggen.erase(k) # mitten in der Nacht gespeichert: Der Abend beginnt noch einmal
	for k in ausbau: ausbau[k] = int(ausbau[k])
	for o in funde: funde[o] = funde[o].map(func(n): return int(n) if n is float else n)
	if keim == 0: keim = 1 + randi() % 100000
	if not aussehen.has("kleidung"): aussehen = ALTES_AUSSEHEN.merged(aussehen, true) # begonnen, bevor die Hauptfigur vom Mars kam
	if f("begleiter") and not "kira" in team: team.append("kira") # Spielstaende von frueher
	if f("horcher_getroffen"): flaggen["war_teufelsberg"] = true
	if kapitel == 1 and f("hatice_getroffen") and not d.has("aufgedeckt"): for o in ["quadriga", "kuppel", "oberbaum", "teufelsberg"]: flaggen["weiss_" + o] = true
	if kapitel == 2 and f("ende_da") and quest("haus") < 9: flaggen.erase("ende_da") # vor Haus Stille zu Ende gespielt: Es geht weiter
	if kapitel == 2 and entschieden() >= Daten.REIHE.size() and quest("haus") == 0: setze_quest("haus", 1); flaggen["haus_einladung"] = true
	var z := Vector2i(int(d.zelle[0]), int(d.zelle[1]))
	if _zieh_um(): z = Vector2i(-1, -1)
	pruefe_auftraege([])
	hp = clampi(hp, 1, max_hp())
	geaendert.emit()
	return z

## Spielstaende von frueher: Aus mehreren kleinen Karten ist eine grosse Stadt geworden. Tote und geoeffnete Kisten wandern mit
func _zieh_um() -> bool:
	var neu := false
	for o: String in Daten.STAEDTE:
		var alt: Dictionary = Daten.STAEDTE[o].get("ALT", {})
		if alt.is_empty() or f(o + "_gross") or f(o + "_umgezogen"): continue
		var weg: Array = []
		for v: String in alt:
			for m in tote.get(v, []): if alt[v].has(m): weg.append(alt[v][m])
			for m: String in alt[v]:
				if m.begins_with("kiste") and kisten.has(v + "/" + m): kisten[o + "/" + alt[v][m]] = kisten[v + "/" + m]; kisten.erase(v + "/" + m)
			tote.erase(v)
		if not weg.is_empty(): tote[o] = weg
		if ort in alt: ort = o; neu = true
		flaggen[o + "_umgezogen"] = true
	return neu

# --- Berlin auf dem Wasser ---------------------------------------------------------------
## Der Stoerguertel um den Teufelsberg laesst nur durch, wer eine Kennung und einen abgeschirmten Anzug hat
func kennung() -> bool: return f("losung") or hat("chip") or f("drohnen_aus")
func guertel_frei() -> bool: return f("war_teufelsberg") or f("weg_tunnel") or f("weg_vesna") or f("weg_ida") or (kennung() and Ausbau.stufe("schirm") > 0)

## Kapitel 2 im Titel erst, wenn Berlin einmal entschieden wurde
const BERLIN_FERTIG := "user://zero_sky_berlin_fertig"
func welt_offen() -> bool:
	if FileAccess.file_exists(BERLIN_FERTIG): return true
	if not gibt_stand(): return false
	var d = JSON.parse_string(FileAccess.get_file_as_string(PFAD))
	return d is Dictionary and int(d.get("kapitel", 1)) == 2
func merke_berlin() -> void:
	var h := FileAccess.open(BERLIN_FERTIG, FileAccess.WRITE)
	if h: h.store_string("1"); h.close()
