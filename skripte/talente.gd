class_name Talente extends RefCounted
## Was man durch Uebung lernt: drei Baeume mit je 15 Talenten. Jede dritte Stufe bringt eins, bei Stufe 50 sind es 16.
## Implantate sind etwas anderes, siehe Implantate. Gelernte Talente stehen in Spiel.gelernt, freie in Spiel.lern_offen.

const BAEUME := {"k": ["Körper", "Einstecken, tragen, weitergehen"], "s": ["Klinge und Schuss", "Treffen, bevor es der andere tut"], "h": ["Kopf", "Reden, schleichen, schrauben, hacken"]}
const AB := [3, 15, 30]
const RANG := ["Früh", "Mitte", "Spät"]
## [Baum, Rang, Name, Wirkung]
const DATEN := {
	"haut": ["k", 0, "Dicke Haut", "+8 Leben, ab Stufe 20 sind es 16, ab Stufe 40 sind es 24."],
	"packesel": ["k", 0, "Packesel", "Du trägst 30 Kilo mehr."],
	"stand": ["k", 0, "Fester Stand", "Lähmende Treffer rauben dir höchstens 1 Aktionspunkt, und Netze halten dich nur eine Runde."],
	"magen": ["k", 0, "Eiserner Magen", "Essen und Heilmittel wirken um ein Viertel stärker."],
	"antritt": ["k", 0, "Schneller Antritt", "In der ersten Runde jedes Kampfes hast du 2 Aktionspunkte mehr."],
	"lunge": ["k", 0, "Flacher Atem", "Das Rauschen in deiner Brust wächst um ein Drittel langsamer."],
	"atem": ["k", 1, "Zweiter Atem", "Einmal je Kampf bekommst du 4 Aktionspunkte zurück, sobald dir die Puste ausgeht."],
	"narben": ["k", 1, "Narbenhaut", "+2 Schutz gegen alles."],
	"feuerfest": ["k", 1, "Gebranntes Kind", "Feuer und Strom schaden dir ein Drittel weniger, und du brennst nie länger als eine Runde."],
	"knochen": ["k", 1, "Harte Knochen", "Schwere Treffer verletzen dich nur noch selten."],
	"wuchs": ["k", 1, "Nachwachsen", "Nach jedem gewonnenen Kampf heilt ein Viertel deines Lebens."],
	"unbeugsam": ["k", 2, "Unbeugsam", "Unter einem Viertel Leben nimmst du nur noch halben Schaden."],
	"berg": ["k", 2, "Wie ein Berg", "Rüstung kostet dich keine Aktionspunkte und kein Ausweichen mehr."],
	"aufstehen": ["k", 2, "Noch nicht", "Einmal je Kampf stehst du nach dem letzten Treffer mit einem Viertel Leben wieder auf."],
	"dauerlauf": ["k", 2, "Dauerläufer", "+1 Aktionspunkt, für immer."],
	"ruhig": ["s", 0, "Ruhige Hand", "+10 % Treffer beim gezielten Angriff."],
	"finger": ["s", 0, "Flinke Finger", "Die Waffe wechselst du umsonst, und Werfen kostet 1 Aktionspunkt weniger."],
	"wucht": ["s", 0, "Volle Wucht", "+2 Schaden im Nahkampf, ab Stufe 20 sind es 4."],
	"korn": ["s", 0, "Gutes Korn", "Entfernung schadet deinen Schüssen nur halb so sehr."],
	"sparsam": ["s", 0, "Sparsam", "Jeder dritte Schuss kostet dich keine Munition."],
	"erster": ["s", 0, "Erster Eindruck", "Dein erster Treffer in jedem Kampf ist kritisch."],
	"gegen": ["s", 1, "Gegenschlag", "Wer dich im Nahkampf verfehlt, wird getroffen."],
	"schwach": ["s", 1, "Schwachstelle", "Deine Treffer übergehen 3 Punkte Rüstung."],
	"meister": ["s", 1, "Meisterschaft", "Der besondere Angriff deiner Waffe kostet 1 Aktionspunkt weniger."],
	"werfer": ["s", 1, "Weiter Wurf", "Wurfsachen fliegen 2 Felder weiter und machen die Hälfte mehr Schaden."],
	"ecke": ["s", 1, "Um die Ecke", "Deckung und Rauch schützen niemanden mehr vor deinen Schüssen."],
	"bolzen": ["s", 2, "Letzter Bolzen", "Der letzte Schuss deiner Runde trifft immer kritisch, wenn es mindestens der zweite war."],
	"henker": ["s", 2, "Kurzer Prozess", "Wer unter einem Drittel Leben steht, bekommt von dir halb so viel Schaden obendrauf."],
	"rausch": ["s", 2, "Im Fluss", "Wer durch dich fällt, gibt dir 3 Aktionspunkte zurück."],
	"doppelt": ["s", 2, "Doppelschlag", "Jeder vierte Nahkampftreffer schlägt gleich noch einmal zu."],
	"sohlen": ["h", 0, "Leise Sohlen", "Von hinten hört dich niemand, solange du schleichst."],
	"schueler": ["h", 0, "Schnelle Schule", "3 Punkte mehr bei jedem Aufstieg."],
	"feilscher": ["h", 0, "Feilscher", "Du kaufst ein Zehntel billiger ein und bekommst beim Verkaufen ein Zehntel mehr."],
	"dietrich": ["h", 0, "Dietrich", "Schlösser sind für dich 12 Punkte leichter."],
	"spuernase": ["h", 0, "Spürnase", "In Schränken und Kisten findest du öfter etwas, und mehr davon."],
	"name": ["h", 0, "Guter Name", "Dein Ruf steigt um die Hälfte schneller."],
	"kenner": ["h", 1, "Menschenkenner", "Du siehst, wer etwas verschweigt, und ob es dir schadet, wenn eine Probe misslingt. +8 auf Reden."],
	"feldarzt": ["h", 1, "Feldarzt", "Heilen kostet im Kampf 1 statt 2 Aktionspunkte und stoppt Blut und Feuer."],
	"hintertuer": ["h", 1, "Hintertür", "Hacken kostet 1 Aktionspunkt weniger und gelingt um 10 % öfter."],
	"anfuehrer": ["h", 1, "Anführer", "Deine Begleiter treffen besser, machen ein Viertel mehr Schaden und halten mehr aus."],
	"nichts": ["h", 1, "Aus dem Nichts", "Ein Erstschlag aus dem Schleichen macht mit jeder Waffe doppelten Schaden."],
	"netz": ["h", 2, "Stimme im Netz", "Gehackte Drohnen und Maschinen kämpfen für dich."],
	"kaltstart": ["h", 2, "Kaltstart", "Wen du hackst, dem fehlt eine ganze Runde."],
	"voraus": ["h", 2, "Drei Züge voraus", "Du handelst immer zuerst, und in der ersten Runde haben alle Gegner 2 Aktionspunkte weniger."],
	"legende": ["h", 2, "Legende", "Proben im Gespräch sind für dich 12 Punkte leichter."],
}

static func hat(t: String) -> bool: return t in Spiel.gelernt
static func frei(t: String) -> bool: return Spiel.stufe >= AB[DATEN[t][1]]
static func lernbar(t: String) -> bool: return Spiel.lern_offen > 0 and not hat(t) and frei(t)

static func lerne(t: String) -> void:
	if not lernbar(t): return
	Spiel.gelernt.append(t); Spiel.lern_offen -= 1; Ton.fx("stufe"); Spiel.hp = mini(Spiel.hp, Spiel.max_hp())
	Spiel.meldung.emit("Gelernt: %s" % DATEN[t][2], Stil.SENF); Spiel.geaendert.emit()

static func leben() -> int: return (24 if Spiel.stufe >= 40 else (16 if Spiel.stufe >= 20 else 8)) if hat("haut") else 0
static func hieb() -> int: return (4 if Spiel.stufe >= 20 else 2) if hat("wucht") else 0

## Was ein Menschenkenner sieht: [Bedingungen, Gedanke]. Die erste passende Zeile gilt
const VERSCHWEIGT := {
	"hatice": [["!pakt_offen"], "Sie zählt die Filter zu genau. Vierzig im Jahr, und sie sagt nicht, von wem."],
	"krause": [["!krause_weiss"], "Er redet von seiner Frau in der Vergangenheit und deckt trotzdem für zwei."],
	"anselm": [[], "Er hat eine Antwort fertig, bevor du gefragt hast. So antwortet man, wenn man geübt hat."],
	"ada": [["!ada_brief"], "Sie spricht von einem Ort, an dem sie nie gewesen sein will, als wäre er nebenan."],
	"kiel": [["!kiel_vorbei"], "Er lächelt nur, wenn Vesna wegsieht."],
	"vesna": [[], "Sie droht viel. Wer so viel droht, hat vor allem Angst um seine Leute."],
	"intendantin": [[], "Bei dem Wort Tochter macht sie eine Pause, die sie sich sonst nicht erlaubt."],
	"horcher": [["!horcher_ada"], "Er fragt zu beiläufig, wer dir von ihm erzählt hat."],
	"sterling": [["!newyork_zugang"], "Bei jedem Gebot sieht er auf seinen Koffer, nie auf die Tafel."],
	"pip": [["!pip_raeumt"], "Er redet von Zoll und fasst sich an die Manteltasche. Dort ist etwas, das er nicht verzollt hat."],
	"bastien": [["!bastien_verraten"], "Mehl am Ärmel, Ruß an den Händen. Ein Ofen, der angeblich kalt ist, macht keinen Ruß."],
	"odile": [["!paris_zugang"], "Sie glaubt an ihre Liste. Nur beim eigenen Namen wird sie schneller."],
	"cemal": [["!versoehnt"], "Er schimpft auf Defne, und seine Stimme wird dabei weich."],
	"defne": [["!versoehnt"], "Sie weiß genau, wann sein Boot vorbeifährt. Zu genau für jemanden, dem es egal ist."],
	"yunus": [["!kairo_zugang"], "Er kennt die Tafel besser als Samira. Er sagt es nur nicht laut."],
	"karim": [["!dubai_zugang"], "Er weicht der Frage nach den Kapseln aus. Für einen Roboter ist das eine beachtliche Leistung."],
	"rao": [["!mumbai_zugang"], "Er tut, als wäre ihm das Mittagessen egal. Sein Blick hängt an den Dosen."],
	"shen": [["!shanghai_zugang"], "Sie trägt den Koffer selbst. Alles andere lässt sie tragen."],
	"wei": [["!shanghai_zugang"], "Er sagt »wir« und meint sich. Er schuldet mehr, als er zugibt."],
	"okabe": [["!tk_miete_9"], "Er kennt die Ritter beim Vornamen. Er merkt es selbst und hustet."],
	"onca": [["!onca_freund"], "Der Riemen ist ihr nicht so wichtig wie der, der ihn holen kommt."],
}
static func gedanke(wer: String) -> String:
	if not hat("kenner") or not VERSCHWEIGT.has(wer) or not Spiel.pruefe(VERSCHWEIGT[wer][0]): return ""
	return VERSCHWEIGT[wer][1]

## Was passiert, wenn die Probe misslingt: ein Wort dazu oder nichts
static func folge(d: Dictionary, a: Dictionary) -> String:
	if not hat("kenner"): return ""
	var k: Dictionary = d.get(a.get("nein", ""), {}); var l := str(k.get("do", []))
	return "gefährlich" if l.contains("kampf") or l.contains("_feind") or l.contains("schaden:") else ("kostet dich etwas" if l.contains("ruf:-") or l.contains("geld:-") or l.contains("nah:") and l.contains(":-") or l.contains("quest:") else "harmlos")
