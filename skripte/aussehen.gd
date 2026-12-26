class_name Aussehen
## Was der Figuren-Builder einstellen kann, dazu fertige Koepfe. Gespeichert wird nur ein kleines Dictionary (Spiel.aussehen).
const GESICHT := {
	"Schädel": [["kopf_breit", "Breite"], ["kopf_lang", "Länge"], ["kopf_kantig", "Rund bis kantig"], ["stirn", "Stirn"], ["wangenknochen", "Wangenknochen"], ["wangen_voll", "Wangen"], ["ohren_gross", "Ohren: Größe"], ["ohren_ab", "Ohren: Abstehen"]],
	"Augen": [["augen_gross", "Größe"], ["augen_abstand", "Abstand"], ["augen_schraeg", "Neigung"], ["augen_offen", "Offen"], ["saecke", "Tränensäcke"], ["brauen_hoch", "Brauen: Höhe"], ["brauen_winkel", "Brauen: Neigung"]],
	"Nase": [["nase_breit", "Breite"], ["nase_lang", "Länge"], ["nase_hoecker", "Höcker"], ["nase_spitze", "Spitze"], ["nase_fluegel", "Nasenflügel"], ["nase_schief", "Gebrochen"]],
	"Mund und Kinn": [["mund_breit", "Mund: Breite"], ["lippe_oben", "Oberlippe"], ["lippe_unten", "Unterlippe"], ["mund_winkel", "Mundwinkel"], ["kinn_breit", "Kinn: Breite"], ["kinn_lang", "Kinn: Länge"], ["kinn_vor", "Kinn: Vorsprung"], ["kiefer", "Kiefer"]]}
static var GESICHT_ALLE: Array = _alle()
static func _alle() -> Array:
	var r := []
	for g in GESICHT.values(): for x in g: r.append(x[0])
	return r
const HAUT := {"ca": [[.86, .72, .62], [.74, .57, .46], [.58, .42, .32]], "as": [[.86, .74, .62], [.72, .57, .44], [.56, .41, .30]], "af": [[1.0, .90, .80], [.80, .68, .58], [.56, .46, .40]]}
const HAARFARBEN := [["Schwarz", "#1a1613"], ["Dunkelbraun", "#33241a"], ["Braun", "#523725"], ["Rot", "#7a3a1c"], ["Aschblond", "#8a7350"], ["Blond", "#a98a58"], ["Grau", "#8b8881"], ["Weiß", "#bdb9b0"], ["Tanggrün", "#2f5a4a"], ["Neonblau", "#1f5f8c"], ["Rostrosa", "#94405f"], ["Violett", "#5a3a78"]]
const AUGEN := [["ice", "Eis"], ["blue", "Blau"], ["green", "Grün"], ["grey", "Grau"], ["brown", "Braun"], ["darkbrown", "Fast schwarz"]]
const MANTEL := [["Flickenplane", ""], ["Rost", "#7a4a30"], ["Teer", "#34343a"], ["Moos", "#56603c"], ["Tiefsee", "#2f4a5c"], ["Senf", "#8a6c30"], ["Hafenrot", "#6e2c26"], ["Segeltuch", "#8d8470"]]
const HOSE := [["Arbeitsbraun", ""], ["Schiefer", "#464c54"], ["Oliv", "#555a3c"], ["Ruß", "#302e2c"], ["Sand", "#857660"], ["Jeans", "#3c4c66"]]
const SCHAL := [["Ausgeblichen", ""], ["Rot", "#7c2c26"], ["Türkis", "#2f6a68"], ["Senf", "#94742c"], ["Teer", "#2e2e32"], ["Violett", "#573c66"]]
const FRISUREN := ["Glatze", "Geschoren", "Kamm", "Strubbel", "Zottel", "Zopf", "Krause", "Mähne", "Scheitel", "Zurückgekämmt", "Schulterlang"]
const BAERTE := ["Keiner", "Stoppeln", "Vollbart", "Schnauzer", "Kinnbart", "Rauschebart"]
const HUETE := [["", "Nichts"], ["brille", "Brille"], ["muetze", "Wollmütze"], ["kapitaen", "Schirmmütze"], ["kopftuch", "Kopftuch"]]
const VERBAENDE := [["verbandkopf", "Kopfverband"], ["augenklappe", "Augenklappe"], ["verbandarm", "Armverband"]]
const NARBEN := [[1, "Durch das Auge"], [2, "Durch die Lippe"], [3, "Alte Schlägereien"]]
const BRAND := [[1, "Verbranntes Gesicht"], [2, "Verbrannter Hals und Arm"]]
## Haltung: ruecken -1 gebeugt bis 1 aufrecht, kopf -1 gesenkt bis 1 erhoben, stand -1 bis 1 Gewicht links oder rechts
const HALTUNG := [["ruecken", "Rücken", "gebeugt", "aufrecht"], ["kopf", "Kopf", "gesenkt", "erhoben"], ["stand", "Gewicht", "links", "rechts"]]
const HALTUNGEN := [["Aufmerksam", {"ruecken": .3, "kopf": .2, "stand": 0.0}], ["Stolz", {"ruecken": 1.0, "kopf": .7, "stand": 0.0}], ["Erschöpft", {"ruecken": -.8, "kopf": -.6, "stand": .3}], ["Auf der Hut", {"ruecken": -.5, "kopf": .5, "stand": -.2}], ["Lässig", {"ruecken": -.1, "kopf": .3, "stand": .9}]]
const VORGABE := {"g": "m", "kleidung": "anzug", "haltung": {"ruecken": .3, "kopf": .2, "stand": 0.0}, "alter": 34.0, "statur": 0.0, "groesse": .5, "herkunft": "ca", "ton": 1, "gesicht": {}, "frisur": 8, "bart": 1, "haarfarbe": 2, "braue": 0, "auge": 2, "hut": "", "schal": true, "flicken": true, "verband": [], "narben": [], "brand": [], "dreck": .12, "mantel": 0, "hose": 0, "tuch": 0}
static func voll(a: Dictionary) -> Dictionary:
	var r := VORGABE.duplicate(true)
	for k in a: if r.has(k): r[k] = a[k]
	if not r.haltung is Dictionary: r.haltung = {}
	r.g = "w" if r.g == "w" else "m"
	if not HAUT.has(r.herkunft): r.herkunft = "ca"
	for k in ["narben", "brand"]: r[k] = r[k].map(func(x): return int(x))
	if r.g == "w": r.bart = 0
	return r
