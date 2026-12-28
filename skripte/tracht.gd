class_name Tracht extends RefCounted
## Was die Figur am Koerper traegt: Plaetze, Kleidungsstuecke, Schadensarten, Gewicht. Auch die Panzerung der Gegner.

const PLAETZE := {"kopf": "Kopf", "gesicht": "Gesicht", "koerper": "Körper", "arme": "Arme", "beine": "Beine", "ruecken": "Rücken"}
const ARTEN := ["hieb", "stich", "hitze", "strom"]
const ARTNAME := {"hieb": "Hieb", "stich": "Durchschlag", "hitze": "Hitze", "strom": "Strom"}
const ARTTEXT := {"hieb": "Fäuste, Klingen, Äxte, Zähne", "stich": "Nadeln und Harpunen", "hitze": "Feuer, Thermo und Plasma", "strom": "Schock, Blitz und Überlastung"}
const ARTFARBE := {"hieb": Color("e6edf3"), "stich": Color("b9a4ff"), "hitze": Color("ff8a3a"), "strom": Color("2be4ff")}
const BAU := {"leicht": "Leicht", "mittel": "Mittel", "schwer": "Schwer", "tiefsee": "Tiefsee"}
## Drei Teile derselben Bauart
const SATZ := {"leicht": "Ausweichen +6", "mittel": "+1 Schutz gegen alles", "schwer": "Kritische Treffer machen nur normalen Schaden", "tiefsee": "Du fängst kein Feuer"}
## Der Anzug aus Tiefhall ist immer darunter
const ANZUG := {"hieb": 1, "stich": 1, "hitze": 2, "strom": 2}

## v = Schutz gegen Hieb, Durchschlag, Hitze, Strom. mod = was es sonst noch tut. gew = Kilogramm
const GEGENSTAENDE := {
	"kapuze": {"n": "Netzkapuze", "platz": "kopf", "bau": "leicht", "v": [0, 0, 0, 1], "mod": {"schleichen": 6}, "gew": .5, "wert": 25, "txt": "Gestrickt aus altem Netzwerkkabel. Darunter sieht dich keiner und versteht dich kaum einer."},
	"helm": {"n": "Keramikhelm", "platz": "kopf", "bau": "mittel", "v": [0, 1, 1, 0], "mod": {"kopfschutz": 50}, "gew": 2.5, "wert": 90, "txt": "Innen steht ein Name, durchgestrichen, und darunter noch einer, durchgestrichen."},
	"kupferhelm": {"n": "Kupferhelm", "platz": "kopf", "bau": "tiefsee", "v": [1, 1, 2, 0], "mod": {"kopfschutz": 75, "schleichen": -6}, "gew": 6.0, "wert": 140, "txt": "Drei Fenster, ein Ventil. Wenn du darin niest, hörst du es noch lange."},
	"exohelm": {"n": "Exohelm", "platz": "kopf", "bau": "schwer", "v": [1, 1, 1, 0], "mod": {"kopfschutz": 100, "schleichen": -5}, "gew": 5.0, "wert": 250, "txt": "Schließt mit einem Geräusch, nach dem alle anderen ruhiger werden."},
	"geisterkapuze": {"n": "Geisterkapuze", "platz": "kopf", "bau": "leicht", "v": [1, 1, 0, 1], "mod": {"schleichen": 12}, "gew": .4, "wert": 220, "txt": "Kameras sehen dort, wo sie ist, einen Taubenschwarm."},
	"maske": {"n": "Filtermaske", "platz": "gesicht", "bau": "leicht", "v": [0, 0, 0, 0], "mod": {"rausch": -33, "reden": -3}, "gew": .6, "wert": 60, "txt": "Zwei Patronen, ein Rest fremder Atem. Hält die silbernen Fäden draußen."},
	"zielvisier": {"n": "Zielvisier", "platz": "gesicht", "bau": "mittel", "v": [0, 0, 0, 0], "mod": {"schiessen": 6}, "gew": .6, "wert": 110, "txt": "Malt um alles einen Kreis. Auch um Dinge, auf die du nicht schießen willst."},
	"nachtauge": {"n": "Nachtauge", "platz": "gesicht", "bau": "leicht", "v": [0, 0, 0, 0], "mod": {"schiessen": 10, "krit": 5}, "gew": .4, "wert": 260, "txt": "Drei Linsen. Die dritte zwinkert manchmal von allein."},
	"oelzeug": {"n": "Signaljacke", "platz": "koerper", "bau": "leicht", "v": [1, 0, 0, 1], "gew": 2.0, "wert": 30, "txt": "Orange, damit man dich im Nebel findet."},
	"kette": {"n": "Keramikweste", "platz": "koerper", "bau": "mittel", "v": [2, 2, 1, 0], "gew": 8.0, "wert": 120, "txt": "Hat schon jemandem gehört, der sie nicht mehr braucht."},
	"tauchanzug": {"n": "Alter Taucheranzug", "platz": "koerper", "bau": "tiefsee", "v": [2, 1, 4, -2], "mod": {"schleichen": -5}, "gew": 9.0, "wert": 110, "txt": "Gummi, Messing und ein Bleigürtel. Im Feuer eine Wohltat, am Weidezaun ein Fehler."},
	"taucher": {"n": "Exopanzer", "platz": "koerper", "bau": "schwer", "v": [4, 4, 2, -1], "mod": {"ap": -1, "schleichen": -20}, "kraft": 6, "gew": 18.0, "wert": 260, "txt": "Ein Bauroboter ohne Roboter. Du bist jetzt der Roboter."},
	"mantel": {"n": "Carbonmantel", "platz": "koerper", "bau": "leicht", "v": [2, 2, 1, 2], "mod": {"schleichen": 8}, "gew": 3.0, "wert": 240, "txt": "Leicht, schwarz, reisetauglich."},
	"panzer3": {"n": "Tiefseepanzer", "platz": "koerper", "bau": "tiefsee", "v": [5, 4, 6, -2], "mod": {"ap": -1, "schleichen": -15}, "kraft": 6, "gew": 22.0, "wert": 480, "txt": "Gebaut für vier Kilometer Wasser. An Land fragt er sich, wo es geblieben ist."},
	"bastion": {"n": "Bastionspanzer", "platz": "koerper", "bau": "schwer", "v": [7, 7, 4, -1], "mod": {"ap": -1, "schleichen": -25}, "kraft": 7, "gew": 26.0, "wert": 640, "txt": "Auf der Brust eine Seriennummer und drei Einschläge, alle auf der Eins."},
	"wickel": {"n": "Kabelwickel", "platz": "arme", "bau": "leicht", "v": [0, 0, 0, 1], "mod": {"mechanik": 5}, "gew": .8, "wert": 30, "txt": "Fünf Meter Isolierband und genug Draht für jede Gelegenheit."},
	"schienen": {"n": "Keramikschienen", "platz": "arme", "bau": "mittel", "v": [1, 1, 0, 0], "mod": {"nahkampf": 4}, "gew": 2.5, "wert": 80, "txt": "Man hält den Arm hin, und der andere bereut es."},
	"exofaust": {"n": "Exofäuste", "platz": "arme", "bau": "schwer", "v": [1, 1, 0, 0], "mod": {"wucht": 2, "schiessen": -4}, "gew": 5.0, "wert": 190, "txt": "Gut für Türen, schlecht für Türklinken."},
	"tastfinger": {"n": "Tastfinger", "platz": "arme", "bau": "leicht", "v": [0, 0, 0, 1], "mod": {"mechanik": 10, "hacken": 8}, "gew": .5, "wert": 240, "txt": "Zehn dünne Finger über deinen zehn dicken. Sie sind schneller als du und wissen das."},
	"gummistiefel": {"n": "Gummistiefel", "platz": "beine", "bau": "tiefsee", "v": [0, 0, 1, 0], "mod": {"nass": 1}, "gew": 2.0, "wert": 35, "txt": "Das wichtigste Kleidungsstück der Welt, seit die Welt aus Wasser ist."},
	"knie": {"n": "Gelenkschienen", "platz": "beine", "bau": "mittel", "v": [0, 1, 0, 0], "mod": {"ausweichen": 4}, "gew": 2.5, "wert": 90, "txt": "Knien ist damit fast ein Vergnügen."},
	"bleischuhe": {"n": "Bleischuhe", "platz": "beine", "bau": "tiefsee", "v": [1, 1, 1, 0], "mod": {"stand": 1, "ausweichen": -4}, "gew": 8.0, "wert": 130, "txt": "Damit bleibst du unten. Auch, wenn dich jemand umwerfen will."},
	"exobeine": {"n": "Exobeine", "platz": "beine", "bau": "schwer", "v": [1, 1, 1, 0], "mod": {"last": 15, "schleichen": -5}, "gew": 6.0, "wert": 190, "txt": "Trägt sich selbst und noch ein bisschen von dir."},
	"sprungsohlen": {"n": "Sprungsohlen", "platz": "beine", "bau": "leicht", "v": [0, 0, 0, 0], "mod": {"ap": 1}, "gew": 1.5, "wert": 290, "txt": "Federstahl unter jeder Ferse. Treppen sind jetzt eine Beleidigung."},
	"seesack": {"n": "Seesack", "platz": "ruecken", "bau": "leicht", "v": [0, 0, 0, 0], "mod": {"last": 15}, "gew": 1.0, "wert": 40, "txt": "Unten ist ein Loch, gestopft mit einer Socke. Hält seit neun Jahren."},
	"rueckenakku": {"n": "Rückenakku", "platz": "ruecken", "bau": "mittel", "v": [0, 0, 0, 0], "mod": {"hacken": 8}, "gew": 4.0, "wert": 120, "txt": "Brummt in einer Tonart, die Hunde nicht mögen."},
	"tarnumhang": {"n": "Tarnumhang", "platz": "ruecken", "bau": "leicht", "v": [0, 0, 1, 0], "mod": {"schleichen": 12}, "gew": 1.0, "wert": 130, "txt": "Grau wie alles hier. Das ist der ganze Trick."},
	"gestell": {"n": "Trägergestell", "platz": "ruecken", "bau": "schwer", "v": [0, 0, 0, 0], "mod": {"last": 40, "schleichen": -5}, "gew": 5.0, "wert": 270, "txt": "Früher trugen damit zwei Leute ein Klavier. Einer reicht."},
}
const MODTEXT := {"schleichen": "Schleichen", "schiessen": "Schießen", "nahkampf": "Nahkampf", "mechanik": "Technik", "hacken": "Hacken", "reden": "Reden", "handeln": "Handeln", "ausweichen": "Ausweichen", "ap": "Aktionspunkt", "wucht": "Schaden im Nahkampf", "last": "kg Traglast"}

static func gegenstaende() -> Dictionary:
	var r := {}
	for d: String in GEGENSTAENDE: var g: Dictionary = GEGENSTAENDE[d].duplicate(true); g["art"] = "ruestung"; r[d] = g
	return r

# --- Was die Figur anhat --------------------------------------------------------------------
static func teile() -> Array: return Spiel.tracht.values().filter(func(d): return d != "" and GEGENSTAENDE.has(d))
static func an(d: String) -> bool: return d in Spiel.tracht.values()
static func mod(m: String, ohne := "", dazu := "") -> int:
	var n := 0
	for d: String in teile():
		if d != ohne: n += int(GEGENSTAENDE[d].get("mod", {}).get(m, 0))
	return n + (int(GEGENSTAENDE[dazu].get("mod", {}).get(m, 0)) if dazu != "" else 0)
static func satz(b: String) -> bool: return zahl(b) >= 3
static func zahl(b: String) -> int: return teile().filter(func(d): return GEGENSTAENDE[d].bau == b).size()
static func kraft_da(d: String) -> bool: return Spiel.wert("kraft") >= int(GEGENSTAENDE[d].get("kraft", 0))

## Schutz der Figur je Schadensart. grund = was Implantate und Brustplatten dazugeben
static func schutz() -> Dictionary:
	var r := {}; var i := 0
	var mehr := (2 if "salzhaut" in Spiel.talente else 0) + (3 if "ballast" in Spiel.talente else 0) + Ausbau.stufe("platten") + (1 if satz("mittel") else 0) + (2 if Talente.hat("narben") else 0)
	for a in ARTEN:
		var n: int = ANZUG[a] + mehr
		for d: String in teile(): n += int(GEGENSTAENDE[d].v[i])
		r[a] = maxi(0, n); i += 1
	return r

## Was sich aendert, wenn man d anlegt (oder ablegt, wenn es schon an ist): [Name, vorher, nachher]
static func vergleich(d: String) -> Array:
	var p: String = GEGENSTAENDE[d].platz; var war: String = Spiel.tracht.get(p, ""); var neu := "" if war == d else d; var r: Array = []
	var messen := func() -> Array:
		var s := schutz(); var l: Array = []
		for a in ARTEN: l.append([ARTNAME[a], s[a]])
		l.append(["Aktionspunkte", Spiel.max_ap()]); l.append(["Ausweichen", Spiel.ausweichen()]); l.append(["Schleichen", Spiel.fert("schleichen")])
		for f in ["schiessen", "nahkampf", "hacken", "mechanik", "reden"]: l.append([Daten.FERTIGKEITEN[f][0], Spiel.fert(f)])
		l.append(["Traglast", int(traglast())]); return l
	var vor: Array = messen.call(); Spiel.tracht[p] = neu; var nach: Array = messen.call(); Spiel.tracht[p] = war
	for i in vor.size(): if vor[i][1] != nach[i][1]: r.append([vor[i][0], vor[i][1], nach[i][1]])
	return r

## Was ein Teil kann, in Worten
static func wirkung(d: String) -> Array:
	var g: Dictionary = GEGENSTAENDE[d]; var r: Array = []; var m: Dictionary = g.get("mod", {})
	for k: String in m:
		var n := int(m[k])
		match k:
			"kopfschutz": r.append("%d %% der kritischen Treffer gegen dich werden normale" % n if n < 100 else "Kritische Treffer gegen dich werden normale")
			"rausch": r.append("Das Rauschen steigt um ein Drittel langsamer")
			"krit": r.append("+%d %% kritische Treffer" % n)
			"nass": r.append("Nasser Boden bremst dich nicht")
			"stand": r.append("Lähmende Treffer rauben dir nur halb so viele Aktionspunkte")
			_: r.append("%+d %s" % [n, MODTEXT[k]] if k != "ap" or absi(n) == 1 else "%+d Aktionspunkte" % n)
	if g.has("kraft"): r.append("Braucht Kraft %d" % int(g.kraft))
	return r

# --- Gewicht --------------------------------------------------------------------------------
const GEWICHT := {"messer": 1.0, "haken": 3.0, "axt": 5.0, "nagler": 4.0, "harpune": 7.0, "pistole": 2.0, "klinge2": 1.0, "haken2": 3.0, "beil2": 5.0, "nagler2": 5.0, "harpune2": 8.0, "pistole2": 2.5, "naegel": .02, "bolzen": .1, "leucht": .05}
static func gewicht(d: String) -> float:
	if GEGENSTAENDE.has(d): return float(GEGENSTAENDE[d].gew)
	if GEWICHT.has(d): return GEWICHT[d]
	if Waffen.GEGENSTAENDE.has(d): return float(Waffen.GEGENSTAENDE[d].gew)
	return {"waffe": 3.0, "munition": .05, "heilung": .3, "material": .1, "kram": .2}.get(Daten.GEGENSTAENDE.get(d, {}).get("art", ""), 0.0)
static func last() -> float:
	var s := 0.0
	for d: String in Spiel.inv: s += gewicht(d) * int(Spiel.inv[d])
	for d: String in teile(): s -= gewicht(d) * .5 # am Koerper traegt es sich halb so schwer
	return s
static func traglast() -> float: return 25.0 + 5.0 * Spiel.wert("kraft") + mod("last") + (30.0 if Talente.hat("packesel") else 0.0)
static func ueberladen() -> bool: return last() > traglast() + .05

# --- Schadensarten --------------------------------------------------------------------------
const TON := {"treffer": "hieb", "blech": "hieb", "nagler": "stich", "harpune": "stich", "leucht": "hitze", "blitz": "strom", "boje": "strom", "wurf": "hieb"}
static func art_von(ton: String, fern: bool, waffe := "") -> String:
	var g: Dictionary = Waffen.akt(waffe) if waffe == Spiel.waffe and waffe != "" else Daten.GEGENSTAENDE.get(waffe, {})
	if g.has("typ"): return g.typ
	return "stich" if fern and ton in ["blech", "treffer"] else TON.get(ton, "hieb")

## Womit jemand gepanzert ist: richtet sich danach, was er ist und wie viel er aushaelt
static func panzer_bau(f: Figur) -> String:
	var a := Wesen.art(f.id); var rs := int(f.daten.get("rs", 0))
	if a == "maschine" or a == "falke": return "maschine"
	if a in ["krabbe", "kaefer", "kaiman"]: return "chitin"
	if a != "mensch" or rs <= 0: return ""
	return f.daten.get("bau", "leicht" if rs < 3 else ("mittel" if rs < 5 else "schwer"))
const PANZER := {"": [0, 0, 0, 0], "leicht": [0, -1, 0, 1], "mittel": [0, 1, 0, -2], "schwer": [1, 1, -1, -4], "tiefsee": [0, 0, 3, -4], "chitin": [2, 0, 0, -3], "maschine": [0, 2, -2, -3]}
static func panzer(f: Figur, a: String, rs := -1) -> int:
	if rs < 0: rs = int(f.daten.get("rs", 0))
	return maxi(0, rs + int(PANZER[panzer_bau(f)][ARTEN.find(a)]) - int(f.zonen.get("spalt", 0)))
const RAT := {"leicht": "Trägt Stoff und Folie. Strom schluckt das, Nadeln nicht.", "mittel": "Trägt Keramik. Nadeln prallen ab, Strom geht durch.", "schwer": "Steckt in schwerem Metall. Klingen und Nadeln kannst du vergessen, Strom nicht.", "tiefsee": "Steckt in einem Taucherpanzer. Feuer ist dem egal, Strom nicht.", "chitin": "Der Panzer hält Klingen aus. Strom findet trotzdem hinein.", "maschine": "Blech und Kabel. Nadeln bleiben stecken, Hitze und Strom tun weh."}
## Wo es was zu kaufen gibt, zusaetzlich zur Ware der Leute
const WARE := {"zange": ["helm", "schienen", "zielvisier", "taucher"], "linh": ["maske"], "mettke": ["gummistiefel", "tauchanzug", "kupferhelm", "bleischuhe", "seesack"], "rosa": ["kapuze", "wickel"], "kalle": ["gummistiefel"], "edda": ["maske", "tarnumhang"],
	"haruto": ["nachtauge", "tastfinger", "rueckenakku"], "maeve": ["exohelm", "exofaust", "gestell"], "imogen": ["kupferhelm", "bleischuhe", "maske"], "fenn": ["tauchanzug", "gummistiefel"], "bastien": ["geisterkapuze", "tarnumhang"], "teemann": ["kapuze", "seesack"], "samira": ["maske", "schienen", "knie"], "krempel": ["helm", "zielvisier", "exobeine"], "noura": ["exohelm", "taucher"], "mona": ["geisterkapuze", "sprungsohlen"], "gold": ["bastion"], "anaya": ["exobeine", "exofaust", "helm"], "wei": ["bastion", "exohelm", "nachtauge"], "luana": ["sprungsohlen", "gestell", "tastfinger"], "oyelaran": ["seesack", "gummistiefel", "kupferhelm"], "yunus_fern": ["exohelm", "exobeine"]}
static func fuelle(laden: Dictionary) -> void:
	for w: String in WARE:
		if not laden.has(w): continue
		laden[w] = laden[w].duplicate(true)
		for d in WARE[w]: if not laden[w].any(func(e): return e[0] == d): laden[w].append([d, 1])

## Gelegentlich ist nach einem Kampf noch etwas heil
const RESTE := {"": ["kapuze", "wickel", "gummistiefel"], "leicht": ["kapuze", "wickel", "tarnumhang", "seesack", "oelzeug"], "mittel": ["helm", "schienen", "knie", "zielvisier", "kette"], "schwer": ["exohelm", "exofaust", "exobeine"], "tiefsee": ["bleischuhe", "kupferhelm"]}
static func abgelegt(f: Figur) -> String:
	if Wesen.art(f.id) != "mensch" or f.daten.has("boss"): return ""
	if randf() < .10: return (["rauchdose", "brandflasche", "schockkugel", "fangnetz"] if Spiel.kapitel == 1 else Waffen.REZEPTE.keys()).pick_random()
	var b := panzer_bau(f); return RESTE[b].pick_random() if randf() < (.05 if b == "" else .28) else ""

static func rat(f: Figur) -> String: return RAT.get(panzer_bau(f), "")
