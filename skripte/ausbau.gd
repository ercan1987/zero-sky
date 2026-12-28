class_name Ausbau extends RefCounted
## Sammeln mit Sinn: Material, was man daraus baut, und Toves Liste.

const MATERIAL := ["draht", "gewebe", "zelle", "keramik", "schaltung", "spiegelkern"]
const GEGENSTAENDE := {
	"draht": {"n": "Kupferdraht", "art": "material", "wert": 4, "txt": "Aus Wänden gezogen. Ohne ihn geht hier nichts, mit ihm geht fast alles."},
	"gewebe": {"n": "Filtergewebe", "art": "material", "wert": 5, "txt": "Fein genug für die silbernen Fäden. Riecht nach fremder Lunge."},
	"zelle": {"n": "Pufferzelle", "art": "material", "wert": 7, "txt": "Hält die Ladung einer Woche. Oder einer sehr schlechten Nacht."},
	"keramik": {"n": "Keramikplatte", "art": "material", "wert": 7, "txt": "Früher saß sie an einem Bremsbelag. Hält Hitze, Klingen und schlechte Laune ab."},
	"schaltung": {"n": "Schaltkreis", "art": "material", "wert": 9, "txt": "Klein, grün und älter als du. Funktioniert trotzdem."},
	"spiegelkern": {"n": "Spiegelkern", "art": "material", "wert": 60, "txt": "Steckt in allem, was einmal im All war. Wirft jedes Funkfeld zurück. Selten."},
}
## Woraus loses Material am Boden besteht: [Ding, kleinste, groesste Menge, Gewicht]
const STREU := [["draht", 1, 2, 26], ["gewebe", 1, 2, 22], ["zelle", 1, 1, 16], ["keramik", 1, 1, 16], ["schaltung", 1, 1, 13], ["watt", 4, 14, 9]]
## Was beim Zerlegen herauskommt
const ZERLEGT := {"schrott": {"schaltung": 1, "draht": 1}, "messer": {"keramik": 1, "zelle": 1}, "haken": {"draht": 3, "zelle": 2}, "axt": {"keramik": 3, "zelle": 2}, "nagler": {"draht": 2, "schaltung": 2, "zelle": 1}, "harpune": {"draht": 4, "schaltung": 2, "zelle": 2},
	"pistole": {"zelle": 3, "keramik": 2}, "oelzeug": {"gewebe": 3}, "kette": {"keramik": 4, "gewebe": 1}, "taucher": {"keramik": 5, "schaltung": 2, "zelle": 2}, "mantel": {"gewebe": 4, "keramik": 2}, "klinge2": {"zelle": 3, "schaltung": 2, "keramik": 2}, "haken2": {"draht": 6, "zelle": 3, "schaltung": 1}, "beil2": {"keramik": 5, "zelle": 4}, "nagler2": {"draht": 4, "schaltung": 4, "zelle": 2}, "harpune2": {"draht": 7, "schaltung": 4, "zelle": 2}, "pistole2": {"zelle": 5, "keramik": 3, "schaltung": 1}, "schlagring": {"keramik": 1}, "schockfaust": {"draht": 2, "zelle": 2}, "kolbenfaust": {"keramik": 4, "zelle": 3, "draht": 2}, "saebel": {"keramik": 2, "zelle": 1, "draht": 1}, "gabel": {"draht": 4, "zelle": 2, "keramik": 1}, "hammer": {"keramik": 5, "draht": 1}, "streuer": {"draht": 3, "schaltung": 2, "keramik": 1}, "gummiharpune": {"draht": 2, "gewebe": 1}, "zuender": {"zelle": 2, "keramik": 1}, "muenze": {"draht": 1}}

## Teile: Name, Gruppe, Stufen [Wirkung, Preis]
const TEILE := {
	"platten": ["Brustplatten", "anzug", [["+1 Schutz", {"keramik": 4, "gewebe": 2}], ["+2 Schutz", {"keramik": 8, "gewebe": 3, "schaltung": 2}], ["+3 Schutz", {"keramik": 13, "gewebe": 5, "schaltung": 4}]]],
	"filter": ["Atemfilter", "anzug", [["+8 Leben", {"gewebe": 5, "zelle": 1}], ["+16 Leben, und nach jedem Kampf kommen 6 Punkte zurück", {"gewebe": 9, "zelle": 3, "schaltung": 2}], ["+26 Leben, und nach jedem Kampf kommen 14 Punkte zurück", {"gewebe": 15, "zelle": 6, "schaltung": 4}]]],
	"gelenke": ["Servogelenke", "anzug", [["+1 Aktionspunkt", {"draht": 5, "zelle": 3, "schaltung": 1}], ["+8 Ausweichen", {"draht": 9, "zelle": 5, "schaltung": 3}], ["Noch ein Aktionspunkt", {"draht": 14, "zelle": 8, "schaltung": 6}]]],
	"schirm": ["Abschirmung", "anzug", [["Der Störgürtel um den Teufelsberg lässt dich durch. +5 Hacken", {"draht": 6, "schaltung": 4, "spiegelkern": 1}], ["+12 Hacken, Strom und Feuer schaden dir nur halb", {"draht": 9, "schaltung": 7, "spiegelkern": 1}], ["+20 Hacken, Störer kommen nicht mehr durch", {"draht": 14, "schaltung": 11, "spiegelkern": 1}]]],
	"visier": ["Visier", "anzug", [["Du siehst, wo etwas herumliegt. +4 Schießen", {"schaltung": 3, "zelle": 2}], ["+10 Schießen", {"schaltung": 6, "zelle": 4, "draht": 3}], ["+10 Schießen und 8 % mehr kritische Treffer", {"schaltung": 10, "zelle": 6, "draht": 6}]]],
	"motor": ["Bootsmotor", "boot", [["Ein Viertel schneller", {"draht": 6, "zelle": 3}], ["Um die Hälfte schneller", {"draht": 10, "zelle": 6, "schaltung": 2}], ["Drei Viertel schneller", {"draht": 15, "zelle": 9, "schaltung": 4}]]],
	"lampe": ["Suchlicht", "boot", [["Ein Drittel mehr Sicht auf der Karte", {"zelle": 3, "schaltung": 2}], ["Zwei Drittel mehr Sicht", {"zelle": 5, "schaltung": 4}], ["Doppelte Sicht", {"zelle": 8, "schaltung": 6}]]],
	"rumpf": ["Bootsrumpf", "boot", [["Ein Viertel weniger Überfälle", {"keramik": 5, "gewebe": 3}], ["Halb so viele Überfälle", {"keramik": 9, "gewebe": 5}], ["Kaum noch jemand legt sich mit dir an", {"keramik": 14, "gewebe": 8}]]],
}
const WAFFENPREIS := [{"keramik": 2, "schaltung": 1, "draht": 2}, {"keramik": 4, "schaltung": 3, "draht": 4}, {"keramik": 7, "schaltung": 5, "draht": 7}]

const BAU_AUS := {"leicht": {"gewebe": 3}, "mittel": {"keramik": 3, "gewebe": 1}, "schwer": {"keramik": 3, "schaltung": 2, "zelle": 1}, "tiefsee": {"gewebe": 2, "keramik": 2}}
static func zerlegt(d: String) -> Dictionary: return ZERLEGT[d] if ZERLEGT.has(d) else (BAU_AUS[Tracht.GEGENSTAENDE[d].bau] if Tracht.GEGENSTAENDE.has(d) else {})

static func stufe(t: String) -> int: return int(Spiel.ausbau.get(t, 0))

## Preis der naechsten Stufe, leer = fertig ausgebaut
static func preis(t: String) -> Dictionary:
	var s := stufe(t)
	if t.begins_with("w_"): return WAFFENPREIS[s] if s < WAFFENPREIS.size() else {}
	var l: Array = TEILE[t][2]; return l[s][1] if s < l.size() else {}

static func bezahlbar(t: String) -> bool:
	var p := preis(t)
	return not p.is_empty() and p.keys().all(func(d): return Spiel.hat(d, p[d]))

static func baue(t: String) -> bool:
	if not bezahlbar(t): return false
	var p := preis(t); for d in p: Spiel.nimm(d, p[d])
	Spiel.ausbau[t] = stufe(t) + 1; Ton.fx("schloss_auf"); Ton.spaeter(.35, "stufe"); Spiel.gib_xp(20 * stufe(t))
	if t == "schirm" and Spiel.quest("guertel") == 1: Spiel.meldung.emit("Der Störgürtel sollte dich jetzt durchlassen.", Stil.WASSER)
	Spiel.geaendert.emit(); return true

static func zerlege(d: String) -> void:
	if zerlegt(d).is_empty() or not Spiel.hat(d): return
	var aus := zerlegt(d)
	Spiel.nimm(d); Ton.fx("treffer_blech", -8)
	for m in aus: Spiel.gib(m, aus[m])

static func boot(t: String) -> float:
	match t:
		"motor": return 1.0 + .25 * stufe("motor")
		"lampe": return 1.0 + stufe("lampe") / 3.0
		"rumpf": return [1.0, .75, .5, .15][stufe("rumpf")]
	return 1.0

# --- Toves Liste -------------------------------------------------------------------------
## Zwoelf Dinge, nach denen deine Nichte gefragt hat: Name, ihre Frage, was du ihr sagen wirst, wo es liegt (Karte, Marke, Versatz) oder "" = ein Fund auf dem Wasser
const TOVE := {
	"t_muschel": ["Muschel", "Hört man das Meer darin wirklich?", "Ja. Sogar hier, wo es keiner mehr hören will.", "alex", "neptun", [3, 2]],
	"t_murmel": ["Glasmurmel", "Womit spielen Kinder, wenn sie so viel Platz haben?", "Mit einer Kugel, halb so groß wie dein Daumen. Sie brauchen dafür einen Quadratmeter.", "alex", "schule2", [1, 1]],
	"t_kassette": ["Musikkassette", "Kann man Musik anfassen?", "Diese hier ja. Sie heißt »Tanzabend 7«, und jemand hat ein Herz daraufgemalt.", "alex", "bar3", [-1, 1]],
	"t_schnee": ["Schneekugel", "Was ist Schnee?", "Du schüttelst ein Glas, und es wird still darin. So ungefähr.", "alex", "hotel2", [1, 1]],
	"t_karte": ["Fahrkarte", "Wohin sind die Leute alle gefahren?", "Meistens nach Hause. Kurzstrecke, einfache Fahrt.", "alex", "krause", [3, 3]],
	"t_feder": ["Feder", "Wie schwer ist ein Vogel?", "Leichter, als du denkst. Ich habe ein Stück davon.", "quadriga", "quadriga", [5, 5]],
	"t_kern": ["Sonnenblumenkern", "Weiß ein Samen, was er einmal wird?", "Ich glaube, ja. Er verrät es nur nicht.", "kuppel", "beet", [2, 2]],
	"t_brille": ["Sonnenbrille", "War es wirklich einmal zu hell?", "So hell, dass die Leute sich etwas vor die Augen gehängt haben. Freiwillig.", "oberbaum", "vesna", [3, 2]],
	"t_zapfen": ["Kiefernzapfen", "Machen Bäume eigentlich irgendwas?", "Sie werfen einem Sachen auf den Kopf. Hier ist der Beweis.", "teufelsberg", "mast", [3, 3]],
	"t_stein": ["Bernstein", "Wie alt kann eine Fliege werden?", "Vierzig Millionen Jahre. Sie sieht gut aus.", "", "", []],
	"t_hase": ["Stoffhase", "Hatten die Kinder dort Angst im Dunkeln?", "Ja. Aber sie hatten jemanden dabei.", "", "", []],
	"t_sterne": ["Sternkarte", "Kann man uns von dort aus sehen?", "Man konnte. Ihr seid der kleine rote Punkt neben dem Daumenabdruck.", "", "", []],
}

static func tove_zahl() -> int: return TOVE.keys().filter(func(t): return Spiel.f(t)).size()

static func finde_tove(t: String) -> void:
	if Spiel.f(t): return
	Spiel.flaggen[t] = true; Ton.fx("quest"); var n := tove_zahl()
	Spiel.meldung.emit("Für Tove: %s  (%d von %d)" % [TOVE[t][0], n, TOVE.size()], Stil.SENF)
	Spiel.meldung.emit("»%s«" % TOVE[t][1], Stil.SALZ); Spiel.gib_xp(40)
	if n == 1: Spiel.meldung.emit("Toves Fragen stehen jetzt in deiner Tasche unter »Für Tove«.", Stil.WASSER)
	match n:
		4: Spiel.talent_offen += 1; Spiel.meldung.emit("Vier Antworten für Tove. Du weißt wieder, wofür du das machst: ein Implantat frei (Taste C).", Stil.SENF)
		8: Spiel.attr_offen += 1; Spiel.meldung.emit("Acht Antworten für Tove: ein Attributpunkt frei (Taste C).", Stil.SENF)
		12: Spiel.attr_offen += 1; Spiel.talent_offen += 1; Spiel.meldung.emit("Alle zwölf. Tove wird tagelang nicht schlafen: ein Attributpunkt und ein Implantat frei (Taste C).", Stil.SENF)
	Spiel.geaendert.emit()

# --- Was herumliegt ----------------------------------------------------------------------
## Verteilt Fundstuecke auf einer Karte: fuer jeden Spielstand anders, bei jedem Besuch gleich. [[Nummer, Feld, Ding, Menge]]
static func streue(k: Karte) -> Array:
	var r: Array = []; var o := k.ort
	if o in ["see", "hausstille"]: return r
	var weg: Array = Spiel.funde.get(o, [])
	for t: String in TOVE: # die festen zuerst
		if TOVE[t][3] == o and not Spiel.f(t) and k.marken.has(TOVE[t][4]):
			r.append([t, k.freie_zelle(k.marken[TOVE[t][4]] + Vector2i(TOVE[t][5][0], TOVE[t][5][1]), k.strippe.zelle), t, 1])
	var rng := RandomNumberGenerator.new(); rng.seed = hash("%s%d" % [o, Spiel.keim]); var zahl := 16 if k.stadt else 4 # das meiste steckt in Regalen, Schraenken und Kisten
	var belegt := {}; var versuche := 0; var i := 0
	while i < zahl and versuche < 6000:
		versuche += 1
		var z := Vector2i(rng.randi_range(2, k.N - 3), rng.randi_range(2, k.N - 3)); var w := rng.randf()
		var ding: Array = STREU[0]; var x := rng.randi_range(0, 101)
		for s in STREU:
			if x < s[3]: ding = s; break
			x -= s[3]
		var menge := rng.randi_range(ding[1], ding[2])
		if k.wert(z) != 0 or belegt.has(z / 4): continue
		var h := k.haus_bei(z)
		if k.stadt:
			if h == 0 and (w > .45 or k.stadt.deck[z.y * k.N + z.x] > 0): continue # lieber in Haeusern, und nie hinter einem
			if k.stadt.insel[z.y * k.N + z.x] != k.stadt.insel[k.strippe.zelle.y * k.N + k.strippe.zelle.x]: continue
		elif not k.erreichbar(k.strippe.zelle, z): continue
		belegt[z / 4] = true
		if not i in weg: r.append([i, z, ding[0], menge])
		i += 1
	return r
