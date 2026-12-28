class_name Blick extends RefCounted
## Was man sieht, wenn man genau hinsieht: Personen, Dinge, Boden, Haeuser. Und was man damit tun kann.

const LEUTE := {
	"grossmutter": "Groß wie ein Bus und so alt, dass auf ihr andere Krabben wohnen. Der Spiegel auf ihrem Rücken wirft alles zurück. Die Beine nicht. Unter dem Bauch glimmt es orange.",
	"kiel": "Rotes Auge, Kabel am Hals, kein Gramm zu viel. Er zählt beim Reden, man sieht es an den Fingern. In seiner Brust tickt etwas, das kein Herz ist.",
	"kielhai": "Einer von vierzehn. Er sieht erst zu Kiel, dann zum Feuer, dann auf die eigene Brust.",
	"ida": "Dreiundzwanzig und halb Beet. Aus ihren Schultern wachsen Blätter aus Blech. Sie sieht dich an, als hättest du sie gerade aus einem schönen Traum geweckt.",
	"drohne_ida": "Sie trägt Blätter wie eine Schürze. Solange eine Lampe brennt, steht sie immer wieder auf.",
	"lampe": "Violett, heiß, alt. Zwei Treffer, vielleicht drei.",
	"pfeife": "Sie ist hohl und summt. Der Ton hält die Anzüge aufrecht. Ohne ihn sind es nur Anzüge.",
	"chorist": "Schutzanzug von 2049, Kabel im Nacken, die Augen offen und woanders. Die Lippen bewegen sich auch dann, wenn er nicht dran ist.",
	"anselm": "Einundsechzig, die Hände immer gefaltet, als würde er sie festhalten. Wenn man ihn etwas fragt, antwortet er sofort. Wenn man ihn nichts fragt, auch.",
	"anzug": "Niemand drin. Er steht sehr gerade und legt den Kopf schief, sobald irgendwo etwas knarrt. Von hinten ist er weich.",
	"abholer_zwei": "Weiß, sauber, zwei Meter hoch, neuere Nummer. Der erste hat aus dir gelernt, und dieser hier hat es gelesen. Hinten trägt er trotzdem zwei rote Flaschen.",
	"intendantin": "Zweiundachtzig, Kragen gebügelt, Rücken gerade. Sie sieht einen an, wie man ein Kind ansieht, das gleich hinfallen wird. Man ist nicht sicher, wen sie dabei meint.",
	"cass": "Öl am Kinn, Schraubenzieher hinter jedem Ohr. Sie sieht zuerst auf deine Nähte und dann in dein Gesicht.", "sanne": "Sitzt, wie andere stramm stehen. Auf ihrem Handschuh sind Striche, sauber in Fünferreihen. Es fehlt noch einer.",
	"nuri": "Kopfhörer um den Hals, drei Teegläser vor sich, und sie redet mit jemandem, der nicht hier ist. Du kennst sie nicht anders.", "ragna": "Eis im Haar, Pickel in der Hand. Sie steht so, dass sie jeden Ausgang sieht, und lächelt so, dass man keinen davon nehmen möchte.",
	"elim": "Er hat die Ärmel hochgekrempelt und die Maske in der Tasche. Auf seinen Unterarmen stehen Namen und Uhrzeiten.", "wen": "Klein, krumm, Erde unter den Nägeln, die sie sich selbst mitgebracht haben muss. Sie hört dir mit den Händen zu.",
	"mika": "Zweiundzwanzig, voller Leuchtaufkleber. Er blinzelt nicht. Er blinzelt wirklich nicht.", "ivo": "Silberne Fäden in den Wimpern, Blätter im Haar. Er sieht glücklich aus, und es ist nicht leicht, das auszuhalten.",
	"abholer": "Weiß, sauber, zwei Meter hoch. Der Anzug hat Motoren an den Knien, und sie laufen, auch wenn er steht. Von vorn ist er eine Wand. Hinten trägt er zwei rote Flaschen und einen Schlauch, der bis ins Wasser reicht.",
	"hatice": "Vierundfünfzig, Rücken wie ein Mast, Augen wie nach einer Nachtschicht, die 2049 angefangen hat. An ihrem Gürtel hängen elf Schlüssel. Zu neun davon gibt es keine Tür mehr.",
	"zange": "Ein Mann aus Leder, Öl und Kleinteilen. Drei Finger der linken Hand sind Werkzeug, und er benutzt sie zum Essen.",
	"linh": "Saubere Hände. In dieser Stadt ist das ein Vermögen. Hinter dem linken Ohr steckt ein Skalpell wie bei anderen ein Bleistift.",
	"kira": "Steht so, dass sie jede Tür sieht. Die Harpune ist geölt, die Stiefel nicht. Sie kaut auf etwas, das vermutlich kein Kaugummi ist.",
	"milo": "Zehn, vielleicht elf. Erde unter den Fingernägeln, echte Erde. Er merkt, dass du es merkst, und steckt die Hände ein.",
	"bolle": "Groß, breit, freundlich und müde. Auf seiner Schockstange steht mit Filzstift »Eigentum vom Bolle«. Er hält sie wie einen Besen.",
	"stulle": "Seine Brille hat zwei verschiedene Gläser, und beide sind falsch. Er hört dem Generator zu wie andere einem Kind im Nebenzimmer.",
	"krause": "Uniformjacke der Verkehrsbetriebe, sechsundvierzig Jahre über das Dienstende hinaus gebügelt. Am Revers eine Nadel: »25 Jahre unfallfrei«.",
	"juno": "Klein, wach, dunkle Ringe. Ihre Finger tippen ununterbrochen auf etwas, das nicht da ist.",
	"edda": "Eine Gärtnerin ohne einen einzigen Sonnentag. Violettes Licht hat ihr Sommersprossen gemacht, wo keine sein dürften.",
	"vesna": "Fünf Kilo Axt in einer Hand, eine Nudelschüssel in der anderen. Sie hat dich längst eingeschätzt. Das Ergebnis behält sie für sich.",
	"horcher": "Ein Anzug, der seit siebzehntausend Tagen niemanden mehr verlässt. Hinter dem Glas ist es dunkel. Etwas darin dreht den Kopf mit, wenn du gehst.",
	"frau": "Eine von zweihundert. Der Mantel hat drei Vorbesitzer, der Husten auch.",
	"mann": "Einer von zweihundert. Er sieht zuerst auf deine Stiefel, dann in dein Gesicht, dann wieder auf die Stiefel.",
	"gaertner": "Lange Handschuhe, kurze Sätze. Riecht nach Tomatenblättern. Du könntest den ganzen Tag daneben stehen.",
	"krabbe": "Kein Tier und keine Maschine, eher ein Streit zwischen beiden. Unter dem Blech arbeitet Fleisch. Die Beine sind die schwache Stelle.",
	"drohne": "Drei Beine, ein Auge, keine Meinung. Der Rücken ist offen: Da saß einmal ein Deckel, und genau da gehört ein Kabel hinein.",
	"hai": "Zähne ins Visier gemalt, und nicht einmal schlecht. Darunter ist er höchstens zwanzig.", "haiklinge": "Sie wechselt die Klinge von Hand zu Hand, ohne hinzusehen. Das übt man, wenn man viel wartet.", "schuetze": "Liegt fast auf ihrem Nadler. Atmet aus, bevor sie abdrückt. Bleib nicht im Freien stehen.",
	"rosa": "Arme wie ein Türsteher, Stimme wie ein Kachelofen. Hinter ihr hängt eine Tafel mit den Namen aller, die noch zahlen müssen. Die meisten sind tot.",
	"lumen": "Er lächelt mit geschlossenen Augen. Die Lider sind rot, als hätte er zu lange in etwas Helles gesehen.",
	"quast": "Ärmelschoner, Stempelkissen, Krawatte. Das Amt besteht aus ihm, und es hat gerade Sprechstunde.",
	"addo": "Achtundsiebzig und schneller als ihre Regale. An der Kette trägt sie keine Brille, sondern eine Lupe.",
	"jupp": "Nase dreimal gebrochen, Anzug nie. Er spricht auch dann mit dem ganzen Saal, wenn nur du da bist.",
	"nour": "Kreide an den Händen, ein Kind am Mantel, eine Antwort auf der Zunge. Sie schläft offenbar im Stehen, in den Pausen.",
	"kalle": "Er rührt seit elf Jahren in demselben Topf. Man hat das Gefühl, der Topf rührt inzwischen ihn.",
	"wanda": "Mehl bis zu den Ellenbogen und ein Unterarm, der Türen ersetzt. Sie lächelt nur dem Teig zu.",
	"muhme": "Sie trägt alles, was sie hat. Es klappert im Takt, und der Takt ist gut.", "goere": "Drei Antennen im Haar, zwei davon echt. Sie hört dir zu, aber nicht nur dir.",
	"kurier": "Läuft auf der Stelle, wenn er steht. Auf seiner Tasche klebt: BITTE NICHT SCHÜTTELN.", "pelzmann": "Unter dem Pelz ist noch ein Pelz. Darunter ein kleiner Mann, der friert.",
	"puppe_chef": "Der Lack ist an den Lippen gesprungen, genau da, wo sie lächelt. In ihrem Rücken steckt ein Schlüssel. Er dreht sich noch.",
	"puppe": "Größe achtunddreißig, unverkäuflich. Die Augen folgen dir mit einer Sekunde Verspätung.",
	"ringer1": "Er federt auf den Zehen und sieht dauernd zum Ausgang. Seine Mutter wohnt nebenan.", "ringer2": "Sieben Kerben im Gürtel, und Platz für eine achte.", "ringer3": "Jemand hat ihr eine Schleife auf den Kopf geschweißt. Darunter läuft ein Motor, der für Lastwagen gebaut wurde.",
	"spaeher1": "Trägt eine echte Flosse auf dem Rücken. Niemand traut sich zu fragen, von wem.", "spaeher2": "Sie macht Striche auf die Wand. Vier senkrecht, einen quer. Es sind sehr viele.", "spaeher3": "Schläft mit offenen Augen. Nicht sehr überzeugend.",
	"hofkrabbe": "Sie hat sich aus einem Kinderwagen ein Haus gemacht. Der Kinderwagen war leer. Hoffentlich.",
}
const DINGE := {
	"hausstille": {"stuehle": "Rotes Leder, sehr weich. In die Messingschilder hat jemand mit dem Fingernagel Namen geritzt.", "pult": "Eine Orgel aus Antennen. Elf Register, elf Städte. Man könnte darauf spielen. Vielleicht tut das jemand.", "tochter": "Hinter dem Glas schläft ein Mädchen. Alle Leitungen führen zu ihr oder von ihr weg, das ist schwer zu sagen.", "filter": "Dosen voller Luft, nach Jahren sortiert.", "lueftung": "Ein Ventilator wie ein Karussell. Er dreht sich, seit es dieses Haus gibt.", "haken": "Elf Haken für elf Anzüge.", "tisch": "Gedeckt für zwei. Der Tee dampft noch.", "koje": "Betten mit Nummern. Aus einem sieht dich jemand an.", "exit": "Der Kormoran. Er sieht hier sehr schmutzig aus und sehr lebendig."},
	"alex": {"leck": "Daumendicke Kabel, jedes mit einem Zettel, und auf jedem Zettel steht etwas anderes als auf dem Plan.", "kugel": "Die Kugel des Fernsehturms. Beim Einschlag ist sie heruntergefallen und einfach liegen geblieben. Jetzt schlafen zweihundert Leute darin.", "exit": "Ein flaches Boot mit Elektromotor. Hatice nennt es Leihgabe, Bolle nennt es Sarg mit Aussicht.",
		"kapsel": "Deine Kapsel. Von innen hast du sie größer in Erinnerung. Der Fallschirm hängt darüber wie ein Zirkuszelt nach der letzten Vorstellung.", "uhr": "Sie zeigt die Zeit in Städten, von denen es die Hälfte noch gibt. Berlin geht nach.", "neptun": "Ein Mann mit Dreizack, umgeben von Wasser, das ihn nicht mehr ernst nimmt.", "anzeige": "Klappbuchstaben. Ab und zu fällt einer um, und alle sehen hoch.", "server": "Der Rechner summt in Es. Auf dem Schirm klebt ein Zettel.",
		"jukebox": "Verchromt, verbeult, geliebt. Taste B 7 ist blank gedrückt.", "archiv": "Vier Meter Akten. Unten sind sie nass, oben sind sie falsch.", "backofen": "Warm. Er war seit neun Jahren nicht aus.", "schalter": "Zwölf Schalter für zwölf Straßen. An elf klebt ein Zettel: AUS LASSEN.", "altar": "Sehr viel Licht für eine Kirche ohne Stromrechnung.", "plakat": "Siebzig Schichten Papier. Unter der obersten steht ein Konzert vom September 2049.", "wal": "Rippen, höher als du. Kinder haben Glöckchen daran gehängt."},
	"quadriga": {"grab": "Ein flacher Hügel, eine Lampe, ein Name. Jemand kommt regelmäßig her.", "quadriga": "Vier Pferde, ein Wagen, und auf dem Wagen fehlt die Fahrerin. Darunter steht das ganze Tor im Wasser.", "exit": "Dein Boot. Es zerrt am Seil, als wüsste es etwas."},
	"kuppel": {"beet": "Tomaten, Bohnen, Radieschen. Und in der Ecke eine Reihe leerer Töpfe mit Namen darauf.", "regler": "Ein Kasten mit vier Anzeigen. Drei stehen im roten Bereich, eine ist aufgemalt.", "exit": "Dein Boot. Eine Biene sitzt darauf. Eine echte."},
	"oberbaum": {"kaefig": "Ein Hundezwinger für einen sehr großen Hund. Das Schloss ist neuer als der Rest der Brücke.", "exit": "Dein Boot. Jemand hat in deiner Abwesenheit den Akku gestreichelt."},
	"teufelsberg": {"pult": "Drei Monitore. Der mittlere zeigt den Himmel von oben. Er ist weiß, und er bewegt sich.", "tuer": "Neun Namen, acht sind durchgestrichen. Die Striche werden nach unten hin zittriger.", "mast": "Die Schüssel zeigt senkrecht nach oben. Sie hört nicht zu. Sie sendet.", "exit": "Dein Boot. Von hier oben sieht es aus wie ein Fehler."}}
const BODEN := ["Beton, Schlamm, Beton. Dazwischen glitzert es silbern: Fäden aus dem Regen von gestern.", "Eine Schuhsohle, Größe sechsunddreißig. Der Rest ist weitergegangen.", "Muscheln auf einem Zebrastreifen. Sie haben Vorfahrt.", "Hier lief einmal eine Straßenbahn. Die Schienen führen genau bis zu der Stelle, an der sie aufhören.", "Asche, in Schichten wie ein Kuchen. Ganz unten liegt der September 2049.", "Jemand hat mit Kreide einen Kreis gemalt und »HIER WAR TROCKEN« hineingeschrieben.", "Risse im Boden, und in einem davon Moos. Echtes. Es sieht aus, als hielte es die Luft an.", "Ein Kabel, das von nirgendwo nach nirgendwo führt. Es ist warm."]
const PFUETZE := ["Eine Pfütze. Nur ein Fingerbreit Wasser, aber ein Kabel darin reicht für alle, die mit nassen Füßen dastehen.", "Regen, Meer und etwas Öl, zu gleichen Teilen. Die Leuchtschrift darin steht auf dem Kopf und liest sich so auch nicht schlechter.", "In der Pfütze liegt eine Münze. Bei näherem Hinsehen ist es das Auge einer Puppe."]
const WASSER := ["Knöcheltiefes Wasser, dunkel wie Kaffee. Strom läuft hier schneller als du.", "Auf der Oberfläche schwimmt ein Film aus Asche. Darunter zieht etwas Kleines vorbei, sehr beschäftigt.", "Dein Spiegelbild. Es sieht müde aus. Dahinter ist der Himmel, der sieht noch müder aus."]
const TIEF := ["Tiefes Wasser. Zehn Meter weiter unten brennt eine Straßenlaterne.", "Das Meer, oder was davon zurückgeblieben ist. Es riecht nach Eisen."]
const WAND := ["Trümmer. Da kommst du nicht drüber, aber es hat auch noch niemand behauptet.", "Eine Wand, die einmal zu einem Zimmer gehörte. An einer Stelle hängt noch Tapete mit kleinen Segelbooten."]
const HUSTEN := ["Atmet frei. Entweder jung oder sehr vorsichtig.", "Räuspert sich nach jedem Satz. Die Fäden sitzen im Hals, noch nicht tiefer.", "Trockener Husten, silberner Schimmer auf den Lippen. Aschelunge, zweites Stadium.", "Pfeift beim Einatmen. Ein Winter noch, vielleicht zwei, wenn niemand etwas unternimmt."]

static func zustand(f: Figur) -> String:
	return "Unverletzt" if f.hp >= f.hp_max else ("Angeschlagen" if f.hp > f.hp_max * .6 else ("Schwer verletzt" if f.hp > f.hp_max * .25 else "Fast am Ende"))

## Ein und dieselbe Person sieht jeden Tag gleich aus
static func _fest(f: Figur, n: int) -> int: return absi(hash(f.id + f.marke + str(Spiel.keim))) % n

static func figur(k: Karte, f: Figur) -> Array:
	var u: String = str(f.daten.get("u", ""))
	if f.daten.has("fass"): return [f.anzeigename(), u, "Randvoll, und der Deckel sitzt nicht. Ein Treffer genügt. Besser, du stehst dann woanders."]
	if f.tot: return [f.anzeigename(), "Tot", ("In den Taschen ist noch etwas." if not f.beute.is_empty() else "Rührt sich nicht mehr. Die Taschen sind leer.")]
	var z: Array = [LEUTE.get(f.id, "")]
	if z[0] == "": z = []
	var tier := Wesen.art(f.id) != "mensch"
	z.append(zustand(f) + (", %d von %d Leben" % [f.hp, f.hp_max] if int(Spiel.attr.auge) >= 6 or f.feindlich else "") + ".")
	if f.aus: z.append("Abgeschaltet.")
	elif f.angst: z.append("Hat Angst vor dir.")
	elif f.daten.get("kind", false): z.append("Ein Kind.")
	else:
		var w: String = f.daten.get("waffe", "faust")
		if not tier and w != "faust": z.append("Trägt: %s." % Daten.GEGENSTAENDE[w].n)
		var s: Array = f.daten.get("s", [2, 5]); var wucht: float = float(f.hp_max) * (s[0] + s[1]) / 2.0; var du: Dictionary = Waffen.akt(); var ich: float = float(Spiel.hp + Spiel.schutz() * 6) * (du.s[0] + du.s[1]) / 2.0 * 1.35
		if f.id == "kira" and not f.feindlich: z.append("Auf deiner Seite.")
		elif wucht < ich * .45: z.append("Gegen dich hätte %s keine Chance." % ("das" if tier else "so jemand"))
		elif wucht < ich: z.append("Das könntest du gewinnen, aber es würde wehtun.")
		else: z.append("Leg dich hier besser nicht an, jedenfalls nicht so, wie du gerade dastehst.")
	if Tracht.rat(f) != "" and not f.daten.get("kind", false): z.append(Tracht.rat(f))
	if not tier and Spiel.fert("heilen") >= 34 and not f.daten.get("kind", false): z.append(HUSTEN[_fest(f, 4)])
	if stehlbar(k, f) and Spiel.fert("schleichen") >= 34: z.append(["In der Manteltasche klappert etwas.", "Die rechte Tasche hängt schwerer als die linke.", "Ein Beutel am Gürtel, nur mit einem Knoten."][_fest(f, 3)])
	return [f.anzeigename(), u, " ".join(z)]

static func ding(k: Karte, m: String) -> Array:
	var g: String = k.ort + "/" + m
	if Daten.KISTEN.has(g):
		if Spiel.kisten.get(g, false): return [k.ding_name(m), "", "Leer. Du warst gründlich."]
		var d: Dictionary = Daten.KISTEN[g]
		if not d.has("schloss"): return [d.n, "Nicht verschlossen", "Der Deckel sitzt locker." + (" Aber das gehört jemandem, und der Jemand schaut her." if d.has("diebstahl") else "")]
		return [d.n, "Schloss %d" % Spiel.schloss(int(d.schloss)), "Technik oder Hacken von mindestens %d macht es leise auf. Du hast %d. Wer kräftig genug ist, kann es auch aufbrechen, aber das hört man." % [Spiel.schloss(int(d.schloss)), maxi(Spiel.fert("mechanik"), Spiel.fert("hacken"))]]
	var t: String = DINGE.get(k.ort, {}).get(m, "")
	if t == "" and Daten.in_welt(k.ort): t = str(Daten.stadt(k.ort).HINWEISE.get(m, "Ein Pult hinter Glas. Zwei Stellungen, FREI und HALTEN." if m == "station" else ("Der Kormoran. Älter als der Einschlag und beleidigt, wenn man klopft." if m == "exit" else "Sieht aus, als wäre schon einmal jemand daran gewesen. Von hier erkennst du nicht mehr.")))
	return [k.ding_name(m), "", t if t != "" else "Von hier erkennst du nicht mehr."]

# --- Untersuchen ---------------------------------------------------------------------------
static func name_von(k: Karte, w: Variant, z: Vector2i) -> String:
	if w is Figur: return w.anzeigename()
	if w is String: return k.ding_name(w)
	if w is Fund: return w.anzeigename()
	if w is int: return moebelname(k, k.moebel.d[w])
	return feld(k, z)[0]

static func moebelname(k: Karte, m: Dictionary) -> String:
	return Schau.name_von(m.art) + (" (leer)" if Beute.leer(k, m) else "")

static func fremd(k: Karte, w: Variant) -> Figur:
	if w is int: return Beute.besitzer(k, k.moebel.d[w].zelle, k.moebel.d[w].haus, k.moebel.d[w].art) if Beute.behaelter(k.moebel.d[w]) and not Beute.leer(k, k.moebel.d[w]) else null
	if w is Fund: return Beute.besitzer(k, w.zelle, w.haus)
	if w is String and Daten.KISTEN.has(k.ort + "/" + w) and not Spiel.kisten.get(k.ort + "/" + w, false): return Beute.kiste_besitz(k, w)
	return null

## Genau hinsehen: Der Text steht danach oben links, und manchmal geht dadurch etwas Neues
static func untersuche(k: Karte, w: Variant, z: Vector2i) -> void:
	if w is int: _untersuche_moebel(k, k.moebel.d[w]); return
	var t: Array = figur(k, w) if w is Figur else (ding(k, w) if w is String else ([w.anzeigename(), "", Ausbau.TOVE[w.ding][1] if Ausbau.TOVE.has(w.ding) else str(Daten.GEGENSTAENDE[w.ding].txt)] if w is Fund else feld(k, z)))
	k.hinweis.emit("%s%s: %s" % [t[0], " (%s)" % t[1] if t[1] != "" else "", t[2]])
	if w is Figur and not w.tot:
		if not w == k.strippe: k.strippe.blicke(w.zelle)
		var n: String = "gesehen_" + w.id
		if Genau.FRAGEN.has(w.id) and not Spiel.f(n): Spiel.flaggen[n] = true; k.hinweis.emit("Darauf könntest du %s ansprechen." % w.anzeigename())
	elif w is String and Genau.DINGE.has(k.ort + "/" + w):
		var g: Dictionary = Genau.DINGE[k.ort + "/" + w]; var f := "genau_%s_%s" % [k.ort, w]
		if not Spiel.f(f) and Spiel.pruefe(g.get("wenn", [])): Spiel.flaggen[f] = true; k.hinweis.emit(g.t); Spiel.wirke(g.get("do", [])); if g.has("notiz"): Spiel.notiere(f, g.notiz)

static func _untersuche_moebel(k: Karte, m: Dictionary) -> void:
	var a := Beute.akte(k, m, true); var neu: bool = not a.has("u"); a["u"] = true; k.strippe.blicke(m.zelle); var n := Schau.name_von(m.art)
	if k.moebel.merk.has(m.nr) and Spiel.pruefe(k.moebel.merk[m.nr].get("wenn", [])):
		var e: Dictionary = k.moebel.merk[m.nr]; k.hinweis.emit("%s: %s" % [n, e.t])
		if neu:
			Spiel.wirke(e.get("do", [])); if e.has("notiz"): Spiel.notiere(e.id, e.notiz)
			Merkwuerdig.nach_fund(k)
		return
	if k.moebel.hinweise.has(m.nr):
		var s: int = k.moebel.hinweise[m.nr]; var t := Beute.zahltext(Beute.zahl(k, s), absi(hash(k.ort + str(s)))); k.hinweis.emit("%s: %s" % [n, t]); Spiel.notiere("zahl_%s_%d" % [k.ort, s], "%s, %s: %s" % [k.stadt.hausname(m.haus) if k.stadt else Daten.ORTE[k.ort].n, n, t])
		if neu: Spiel.gib_xp(10)
		return
	k.hinweis.emit("%s: %s" % [n, Schau.text(m, k.ort, k.heim)])
	if Beute.behaelter(m) and Beute.leer(k, m): k.hinweis.emit("Leer. Du warst gründlich.")
	elif Beute.behaelter(m) and Beute.schloss(k, m) > 0: k.hinweis.emit("Verschlossen, Stufe %d." % Beute.schloss(k, m))
	var v := Beute.versteck(k, m)
	if v == "" or a.has("v") or not k.moebel.erreichbar(m): return
	var auge: int = 0 if v == "safe" else int(Beute.VERSTECK[m.art][2]); if int(Spiel.attr.auge) < auge: return
	a["v"] = 1; k.hinweis.emit("Du siehst genauer hin. Das Bild hängt an Scharnieren. Dahinter: ein Safe, drei Ringe." if v == "safe" and m.art == "gemaelde" else ("Du siehst genauer hin. Die Rückwand sitzt nicht richtig. Dahinter ist Stahl: ein Safe, drei Ringe." if v == "safe" else "Du siehst genauer hin. " + Schau.GEHEIM[v][0])); Spiel.gib_xp(8)

static func oeffne_versteck(k: Karte, m: Dictionary) -> void:
	var a := Beute.akte(k, m, true); var v := Beute.versteck(k, m)
	if not a.has("vr"): a["vr"] = Beute.schatz(k, m)
	if v != "safe": k.hinweis.emit(Schau.GEHEIM[v][2])
	k.pluendern_m.emit("Safe" if v == "safe" else "Versteck", a.vr, m, fremd_von(k, m), true)

static func fremd_von(k: Karte, m: Dictionary) -> Figur: return Beute.besitzer(k, m.zelle, m.haus, m.art)

static func _geh(k: Karte, m: Dictionary, danach: Callable) -> void:
	var z := k.moebel.platz(m, true)
	if z.x < 0: k.hinweis.emit("Da kommst du nicht heran."); return
	k.laufe_zu(z, func(): k.strippe.blicke(m.zelle); danach.call())

## Aufmachen, was sich aufmachen laesst
static func durchsuche(k: Karte, m: Dictionary) -> void:
	if not k.moebel.erreichbar(m): k.hinweis.emit("Da kommst du nicht heran."); return
	if Beute.leer(k, m): k.hinweis.emit("Leer."); return
	_geh(k, m, func():
		var s := Beute.schloss(k, m)
		if s > 0 and maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) < s: Ton.fx("schloss_zu"); k.hinweis.emit("Verschlossen. Technik oder Hacken %d nötig, du hast %d." % [s, maxi(Spiel.fert("mechanik"), Spiel.fert("hacken"))]); return
		var a := Beute.akte(k, m, true)
		if s > 0: a["auf"] = true; Spiel.gib_xp(18); Ton.fx("schloss_auf"); Ton.spaeter(.5, "kiste")
		else: Ton.fx("kiste", -4)
		if not a.has("r"): a["r"] = Beute.inhalt(k, m) if s == 0 else _nach_schloss(k, m)
		if a.r.is_empty(): a["leer"] = true; k.hinweis.emit(["Nichts, was du brauchen könntest.", "Staub. Ordentlicher Staub, aber Staub.", "Jemand war vor dir da.", "Leer, bis auf eine Büroklammer. Du lässt ihr die Freiheit.", "Nur Dinge, die einmal jemandem wichtig waren."].pick_random()); return
		k.pluendern_m.emit(Schau.name_von(m.art), a.r, m, fremd_von(k, m), false))

static func _nach_schloss(k: Karte, m: Dictionary) -> Array:
	var r := RandomNumberGenerator.new(); r.seed = Beute._z(k, m, 1); r.randi_range(0, 99); return Beute._wuerfle(k, m.art, r, int(Beute.INHALT[m.art][1]) + (1 if int(Beute.INHALT[m.art][2]) < 100 else 0))

## Mit Gewalt: laut, und jeder in der Naehe weiss Bescheid
static func brich_auf(k: Karte, m: Dictionary) -> void:
	_geh(k, m, func():
		var a := Beute.akte(k, m, true); Ton.fx("treffer_blech"); a["r"] = _nach_schloss(k, m); a["auf"] = true; k.hinweis.emit("Es kracht. Das hat man bis zur nächsten Ecke gehört.")
		if a.r.size() > 1 and randf() < .4: a.r.pop_back(); k.hinweis.emit("Etwas darin hat das nicht überlebt.")
		var b := fremd_von(k, m)
		for f in k.figuren:
			if f.feindlich and not f.tot and Karte.abstand(f.zelle, k.strippe.zelle) < 16: k.kampf.beginne(""); if k.kampf.aktiv: return
		if b and Karte.abstand(b.zelle, k.strippe.zelle) < 14: Beute.ertappt(k, b); return
		k.pluendern_m.emit(Schau.name_von(m.art), a.r, m, null, false))

static func _schritt(k: Karte, m: Dictionary) -> void:
	_geh(k, m, func():
		var a := Beute.akte(k, m, true); var i := int(a.get("s", 0)); var e: Dictionary = k.moebel.merk[m.nr].dann[i]
		if e.has("p"):
			var ok: bool = Spiel.geld >= int(e.p[1]) if e.p[0] == "geld" else (Spiel.wert(e.p[0]) if e.p[0] in Spiel.attr else Spiel.fert(e.p[0])) >= int(e.p[1])
			if not ok: k.hinweis.emit(e.get("n", "Das gelingt dir nicht.")); return
		a["s"] = i + 1; k.hinweis.emit(e.t); Spiel.wirke(e.get("do", [])))

static func feld(k: Karte, z: Vector2i) -> Array:
	if z.x < 0 or z.y < 0 or z.x >= k.N or z.y >= k.N: return ["Weit weg", "", "Dunst, und dahinter mehr Dunst."]
	var h := 0
	if k.stadt:
		h = k.stadt.deck[z.y * k.N + z.x]
		if h == 0: h = k.haus_bei(z)
		var n := k.stadt.hausname(h)
		if n != "" and h != k.haus_bei(k.strippe.zelle):
			var war: bool = Spiel.f("war_%s_%s" % [k.ort, n])
			return [n, Daten.gross(k.ort).HAEUSER.get(n, ""), "Dort warst du schon." if war else ("Man kann hineingehen. Du warst noch nicht dort." if Daten.gross(k.ort).ZIELE.has(n) else "")]
		if h > 0 and n == "": return ["Eine Ruine", "", "Die Treppe endet im zweiten Stock. Darüber hängt noch eine Badewanne."]
	var v := k.wert(z); var i := absi(z.x * 7 + z.y * 13)
	var l: Array = PFUETZE if k.pfuetzen.has(z) else BODEN if v == 0 else (WASSER if v == 2 else (WAND if v == 1 or v == 4 else TIEF))
	if k.pfuetzen.has(z): return ["Eine Pfütze", "", l[i % l.size()]]
	return [["Boden", "Trümmer", "Seichtes Wasser", "Tiefes Wasser", "Trümmer"][clampi(v, 0, 4)] if not (v == 3 and h == 0 and k.stadt == null) else "Kein Durchkommen", "", l[i % l.size()]]

## Hinsetzen bringt nichts. Oder fast nichts
static func _ruhe(k: Karte, m: Dictionary) -> void:
	var a := Beute.akte(k, m, true)
	if a.has("sass"): k.hinweis.emit("Du sitzt. Es ist genauso schön wie vorhin."); return
	a["sass"] = true; var n := mini(3, Spiel.max_hp() - Spiel.hp)
	if n > 0: Spiel.hp += n; k.strippe.hp = Spiel.hp; Spiel.geaendert.emit()
	k.hinweis.emit("Du setzt dich. Eine Minute lang will niemand etwas von dir." + (" (+%d Leben)" % n if n > 0 else ""))

# --- Stehlen ------------------------------------------------------------------------------
static func _dieb(k: Karte, f: Figur) -> String: return "stahl_%s_%s" % [k.ort, f.marke]
static func stehlbar(k: Karte, f: Figur) -> bool:
	return not (f.tot or f.feindlich or f.aus or f.angst or f.ist_begleiter or f.id in Spiel.team or f.daten.get("kind", false) or f.daten.has("fass") or Wesen.art(f.id) != "mensch" or k.kampf.aktiv or Spiel.f(_dieb(k, f)))

static func chance(k: Karte, f: Figur) -> int:
	var hin := Vector2(k.strippe.zelle - f.zelle).angle(); var blickt := absf(angle_difference(hin, f.richtung * PI / 4)) < 1.2
	return clampi(18 + int(Spiel.fert("schleichen") * .85) - int(f.daten.get("flink", 4)) * 3 - (14 if blickt else (-25 if Spiel.schleicht and Talente.hat("sohlen") else 0)) + (12 if Spiel.schleicht else 0) + (15 if "klettfinger" in Spiel.talente else 0), 4, 92)

static func stiehl(k: Karte, f: Figur) -> void:
	if not stehlbar(k, f): return
	k.strippe.blicke(f.zelle)
	if randi() % 100 < chance(k, f):
		Spiel.flaggen[_dieb(k, f)] = true; Spiel.gib_xp(15); Spiel.wirke(["geld:%d" % randi_range(4, 18)])
		for b in f.daten.get("beute", []): if randf() < float(b[2]) * .6 and Daten.GEGENSTAENDE[b[0]].get("art", "") != "quest": Spiel.gib(b[0], maxi(1, int(b[1]) / 2)); break
		var s: Array = Ausbau.STREU[randi() % 5]; Spiel.gib(s[0], 1); k.hinweis.emit("%s hat nichts gemerkt." % f.anzeigename()); return
	Ton.fx("fehler", -8); f.blicke(k.strippe.zelle); k.schwebetext(f.position, "He!", Stil.KORALLE, 30); Spiel.aendere_ruf(k.heim, -5)
	var g := k.gruppe(f)
	if g == "haie" or (Daten.FEINDGRUPPEN.has(g) and not Spiel.f(g + "_weg")): k.hinweis.emit("Du hast die Hand noch in der falschen Tasche, als es laut wird."); k.kampf.beginne(g); return
	f.angst = true; k.hinweis.emit("»Finger weg!« %s will heute nichts mehr mit dir zu tun haben." % f.anzeigename())

# --- Was man tun kann ----------------------------------------------------------------------
## [Zeichen, Beschriftung, Aufruf, geht das gerade]
static func taten(k: Karte, w: Variant, z: Vector2i, hud: Hud) -> Array:
	var r: Array = []; var ka := k.kampf
	if w is Figur:
		var f: Figur = w
		if f == k.strippe: return [["werte", "Werte ansehen", func(): hud.haupt._umschalten("Bogen", func(): return Bogen.neu(hud.haupt)), true], ["tasche", "Tasche öffnen", func(): hud.haupt._umschalten("Tasche", func(): return Tasche.neu(hud.haupt)), true]]
		if ka.aktiv:
			if not f.tot and f != k.strippe and not f.daten.get("kind", false):
				var g := ka.warum_nicht(f); r.append(["normal", "Angreifen" if g == "" else "Angreifen: " + g, func(): k.greife_person_an(f), g == "" and ka.am_zug == k.strippe])
				if f.feindlich and not f.daten.has("fass"): r.append(["gezielt", "Gezielt angreifen", func(): hud.waehle_art("gezielt"); ka.greife_an(f), g == "" and ka.am_zug == k.strippe])
			return r
		if f.tot: return [["tasche", "Durchsuchen", func(): k.laufe_zu(k.nahe(f.zelle), func(): k.pluendern.emit(f.anzeigename(), f.beute, 0, "")), not f.beute.is_empty()]]
		if not (f.feindlich or f.daten.has("fass") or f.aus): r.append(["auftrag", "Reden", func(): k.sprich_an(f), not f.angst])
		if stehlbar(k, f): r.append(["schleichen", "Bestehlen  (%d %%)" % chance(k, f), func(): k.laufe_zu(k.nahe(f.zelle, 1.7), func(): stiehl(k, f)), true])
		if f.ist_begleiter and Spiel.hat("tang") and f.hp < f.hp_max: r.append(["heilen", "Verbinden (1 Nanoverband)", func(): Spiel.nimm("tang"); f.hp = mini(f.hp_max, f.hp + 18); Spiel.team_hp[f.id] = f.hp; Ton.fx("heilen"); Spiel.mag(f.id, 1), true])
		if not f.aus and not f.daten.get("kind", false): r.append(["normal", "Angreifen", func(): k.greife_person_an(f), true])
	elif w is Fund: r.append(["tasche", "Aufheben" if fremd(k, w) == null else "Stehlen", func(): k.nimm_fund(w), true])
	elif w is int:
		if ka.aktiv: return r
		var m: Dictionary = k.moebel.d[w]; var a := Beute.akte(k, m)
		if not k.moebel.erreichbar(m): return r
		if Beute.behaelter(m) and not Beute.leer(k, m):
			var s := Beute.schloss(k, m); var kann := maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) >= s; var verb: String = Beute.VERB.get(m.art, "Durchsuchen")
			r.append(["tasche", verb if s == 0 else "Schloss knacken (Stufe %d)" % s, func(): durchsuche(k, m), kann])
			if s > 0 and not kann: r.append(["normal", "Aufbrechen (Kraft 6, laut)", func(): brich_auf(k, m), Spiel.wert("kraft") >= 6])
		if a.has("v") and not a.get("vleer", false):
			var v := Beute.versteck(k, m)
			if v == "safe":
				if a.get("safe_auf", false): r.append(["tasche", "In den Safe greifen", func(): _geh(k, m, func(): oeffne_versteck(k, m)), true])
				else:
					r.append(["zeigen", "Safe: Zahl einstellen", func(): _geh(k, m, func(): hud.haupt.oeffne(Zahlenschloss.neu(hud.haupt, k, m))), true])
					var h := 52 + Beute.stufe_ort(k); r.append(["hacken", "Safe knacken (Technik %d)" % h, func(): _geh(k, m, func(): Beute.akte(k, m, true)["safe_auf"] = true; Spiel.gib_xp(45); Ton.fx("schloss_auf"); oeffne_versteck(k, m)), Spiel.fert("mechanik") >= h])
			elif v != "": r.append(["tasche", Schau.GEHEIM[v][1], func(): _geh(k, m, func(): oeffne_versteck(k, m)), true])
		if a.has("u") and k.moebel.merk.has(w):
			var dann: Array = k.moebel.merk[w].get("dann", []); var i := int(a.get("s", 0))
			if i < dann.size(): r.append(["zeigen", dann[i].l, func(): _schritt(k, m), true])
		if a.has("u") and m.art in ["stuhl", "bank", "sofa"]: r.append(["heilen", "Kurz ausruhen", func(): _geh(k, m, func(): _ruhe(k, m)), true])
	elif w is String:
		if ka.aktiv: return r
		var g2: String = k.ort + "/" + w
		if Daten.KISTEN.has(g2):
			if Spiel.kisten.get(g2, false): return r
			var d: Dictionary = Daten.KISTEN[g2]; var auf: bool = not d.has("schloss") or maxi(Spiel.fert("mechanik"), Spiel.fert("hacken")) >= Spiel.schloss(int(d.schloss))
			r.append(["tasche", "Öffnen" if not d.has("schloss") else "Schloss knacken", func(): k.benutze(w), auf])
			if d.has("schloss") and not auf: r.append(["normal", "Aufbrechen (Kraft 6, laut)", func(): k.laufe_zu(k.nahe(k.marken[w], 1.5), func(): k.brich_auf(w)), Spiel.wert("kraft") >= 6])
		else: r.append(["zeigen", "Ablegen" if w == "exit" else "Benutzen", func(): k.benutze(w), true])
	elif not ka.aktiv:
		var ziel := z
		if k.stadt:
			var h: int = k.stadt.deck[z.y * k.N + z.x] if z.x >= 0 and z.y >= 0 and z.x < k.N and z.y < k.N else 0; var n := k.stadt.hausname(h)
			if n != "" and Daten.gross(k.ort).ZIELE.has(n): ziel = k.marken[Daten.gross(k.ort).ZIELE[n]]; r.append(["weiter", "Hineingehen", func(): k.laufe_zu(k.nahe(ziel)), true]); return r
		if k.begehbar(z): r.append(["weiter", "Hierher gehen", func(): k.laufe_zu(z), true])
	return r
