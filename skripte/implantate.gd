class_name Implantate extends RefCounted
## Implantate liegen als Ding in der Tasche ("i_" + Kennung), bis sie jemand einsetzt: eine Aerztin ohne Risiko, du selbst mit.
## Eingesetzt stehen sie in Spiel.talente (der Name ist von frueher). Mehr als platz() vertraegt der Koerper nicht.

const WERT := {"seebeine": 120, "salzhaut": 220, "taktgefuehl": 170, "zaeh": 200, "wache": 340, "kielholer": 190, "feinmech": 170, "windleser": 160, "schattenhaut": 260, "adrenalin": 280, "eisenlunge": 260, "kaltauge": 340, "traumauge": 240, "marktader": 260, "hydraulik": 320, "spiegelhaut": 300, "nanoblut": 380, "klettfinger": 240, "ballast": 300, "totmann": 360, "zweitstimme": 260}
const WARE := {"linh": ["seebeine", "salzhaut"], "edda": ["klettfinger"], "zange": ["kielholer"], "rosa": ["taktgefuehl"],
	"haruto": ["traumauge", "wache"], "maeve": ["hydraulik", "ballast"], "imogen": ["eisenlunge"], "bastien": ["schattenhaut"], "noura": ["spiegelhaut"], "mona": ["marktader"], "gold": ["nanoblut", "marktader"], "wei": ["nanoblut", "totmann", "adrenalin"], "samira": ["zaeh"], "krempel": ["windleser"], "anaya": ["feinmech", "adrenalin"], "luana": ["klettfinger", "kielholer"], "yunus_fern": ["kaltauge"], "teemann": ["zweitstimme"]}
## Verdient statt gekauft: Merker -> [Implantat, was man dazu liest]
const LOHN := {
	"gm_vorbei": ["hydraulik", "Zwischen den Trümmern am Tor liegt ein Arm, der nie zu einem Menschen gehört hat. Die Hydraulik zuckt noch."],
	"kiel_tot": ["adrenalin", "Kiels Pumpe läuft weiter, als hätte ihr keiner Bescheid gesagt. Du nimmst sie mit."],
	"kiel_bleibt": ["kielholer", "Kiel wirft dir etwas zu. »Hat mir nie gepasst. Dir vielleicht.«"],
	"ida_vorbei": ["feinmech", "Unter der Kuppel, im Wurzelwerk, steckt eine Buchse. Sie ist sauber und sucht einen neuen Kopf."],
	"lore_frei": ["totmann", "Im leeren weißen Anzug sitzt ein Schalter, der jemanden achtundvierzig Jahre lang nicht hat sterben lassen."],
	"chor_frei": ["zweitstimme", "Der Chor lässt dir eine Stimme da. Es ist die leiseste von acht."],
	"chor_tot": ["zweitstimme", "Eine der acht Stimmen flüstert noch. Du steckst sie ein, bevor du darüber nachdenken kannst."],
}
const KOSTEN := 40

static func gegenstaende() -> Dictionary:
	var r := {}
	for t: String in WERT:
		var d: Array = Daten.TALENTE[t] if Daten.TALENTE.has(t) else Daten.IMPLANTATE[t]
		r["i_" + t] = {"n": d[0], "art": "implantat", "wert": WERT[t], "gew": .3, "txt": "%s%s" % [d[1], " " + d[2] if d.size() > 2 else ""]}
	return r

static func fuelle(laden: Dictionary) -> void:
	for w: String in WARE:
		if not laden.has(w): continue
		laden[w] = laden[w].duplicate(true)
		for t in WARE[w]: laden[w].append(["i_" + t, 1])

static func platz() -> int: return 3 + int(Spiel.attr.kraft) / 3
static func voll() -> bool: return Spiel.talente.size() >= platz()
static func geht(t: String) -> bool: return Spiel.hat("i_" + t) and not t in Spiel.talente and not voll()

## Selbst eingesetzt kostet es ein Drittel Leben, und wer nicht heilen kann, verletzt sich dabei
static func setze_ein(t: String, arzt := false) -> void:
	if not geht(t) or arzt and Spiel.geld < KOSTEN: return
	Spiel.nimm("i_" + t, 1); Spiel.talente.append(t); Ton.fx("schloss_auf"); Ton.spaeter(.4, "stufe")
	if arzt: Spiel.geld -= KOSTEN
	else:
		Spiel.hp = maxi(1, Spiel.hp - Spiel.max_hp() / 3); Ton.fx("treffer_fleisch", -4)
		if Spiel.fert("heilen") < 45: Spiel.verwunde(["arm", "kopf", "bein"].pick_random())
	Spiel.hp = mini(Spiel.hp, Spiel.max_hp()); Spiel.meldung.emit("Eingesetzt: %s" % name_von(t), Stil.WASSER); Spiel.geaendert.emit()

static func nimm_heraus(t: String) -> void:
	if not t in Spiel.talente or Spiel.geld < KOSTEN: return
	Spiel.geld -= KOSTEN; Spiel.talente.erase(t); Spiel.gib("i_" + t, 1, true); Spiel.hp = mini(Spiel.hp, Spiel.max_hp()); Ton.fx("schloss_auf"); Spiel.geaendert.emit()

static func name_von(t: String) -> String: return (Daten.TALENTE[t] if Daten.TALENTE.has(t) else Daten.IMPLANTATE[t])[0]

## Nach jedem Gespraech und jedem Kampf: Wurde etwas verdient?
static func lohn() -> void:
	for m: String in LOHN:
		if Spiel.f(m) and not Spiel.f("lohn_" + m):
			Spiel.flaggen["lohn_" + m] = true
			if m.begins_with("chor") and Spiel.f("lohn_chor"): continue
			if m.begins_with("chor"): Spiel.flaggen["lohn_chor"] = true
			Spiel.meldung.emit(LOHN[m][1], Stil.SALZ); Spiel.gib("i_" + LOHN[m][0], 1)
