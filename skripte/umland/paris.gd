extends RefCounted
## Versailles: neun Spiegel, zu wenig Licht, und drei, die es brauchen
const FIGUREN := {
	"solange": {"n": "Solange Vidal", "u": "Gärtnerin der Orangerie", "wer": true, "bild": "solange_0", "por": "solange", "grp": "paris", "mut": 50, "hp": 38, "ap": 8, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 6, "rs": 0, "flink": 5, "xp": 20, "beute": [["wasser", 2, 1]]},
	"graf": {"n": "Graf Aurèle", "u": "Von allem hier der Letzte", "wer": true, "bild": "graf_0", "por": "graf", "grp": "paris", "mut": 25, "hp": 34, "ap": 8, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 10, "rs": 0, "flink": 6, "xp": 20, "beute": [["muenze", 1, 1]]},
	"hofgast": {"n": "Ballgast", "u": "Kommt jeden Abend zu Fuß", "bild": "pariserin_0", "por": "pariserin", "grp": "paris", "bummelt": true, "mut": 28, "hp": 32, "ap": 8, "s": [3, 6], "wap": 3, "rw": 1, "fert": 50, "aus": 8, "rs": 0, "flink": 5, "xp": 15, "beute": [["fisch", 1, .4]]},
}
const DINGE := {"zum_spiegel": "Nach Versailles"}
const VIERTEL := {"paris_spiegel": {"n": "Versailles, Spiegelgarten", "u": "Hier wird das bisschen Tag gesammelt", "musik": "paris", "sonne": Color(1.05, 1.0, .98), "schatten": Color(.82, .78, .90),
	"BESETZUNG": {"p1": "solange", "p2": "graf", "p3": "hofgast", "p4": "hofgast", "p6": "hofgast", "g3": "hofgast"},
	"DINGE": {"beete": "Vierhundert Sorten", "spiegel": "Der große Spiegel", "brunnen": "Brunnen", "grammophon": "Grammophon", "vitrine": "Vitrine des Museums", "zum_haupt": "Zum Eiffelturm"}}}
const DIALOGDINGE := {"spiegel": "ps_spiegel_", "vitrine": "ps_vitrine", "grammophon": "ps_grammophon", "beete": "ps_beete"}
const WICHTIG := {"spiegel": ["quest:ps_spiegel:1"], "vitrine": ["graf_getroffen", "!ausweis_da"]}
const HINWEISE := {"brunnen": "Im Becken schwimmen dreizehn Goldfische. Sie sind die Einzigen hier, die keine Meinung zu den Spiegeln haben."}
const SPRUECHE := {
	"hofgast": [[["spiegel_paris"], "»Wir tanzen jetzt im Dunkeln. Man tritt sich öfter auf die Füße. Man entschuldigt sich öfter. Es hat was.«"], [["spiegel_strahl"], "»Um drei wird der große gedreht, dann ist drüben in Paris Nachmittag. Wir haben den Nachmittag erfunden, stell dir vor.«"], "»Siebzehn Kilometer mit dem Ruderboot. Für einen Walzer. Hast du eine Ahnung, wie gut der Walzer ist.«", "»Der Graf sagt zu jedem ›Hoheit‹. Ich verkaufe Seife.«", "»Solange lässt keinen an die Beete. Ich durfte einmal an einer Tomate riechen. Einmal.«"],
	"pariserin": [[["!solange_getroffen"], "»In Versailles geben sie jeden Abend einen Ball. Durch das grüne Tor, siebzehn Kilometer rudern. Es lohnt sich.«"], [["spiegel_strahl"], "»Um drei kommt es über die Dächer, wie ein Balken. Genau eine Stunde. Meine Katze steht schon um zwei am Fenster.«"], [["spiegel_paris"], "»Drei Stunden Licht für jeden! Und kein Brot. Ich habe noch nie so genau gesehen, dass mein Teller leer ist.«"]]}
const KISTEN := {
	"paris_spiegel/kiste_a": {"n": "Garderobe", "drin": [["buch_ps", 1], ["muenze", 1]]},
	"paris_spiegel/kiste_b": {"n": "Werkkiste der Glaser", "schloss": 46, "drin": [["folie", 2], ["schrott", 1]]},
	"paris_spiegel/kiste_c": {"n": "Picknickkoffer, 1998", "drin": [["tran", 1], ["wasser", 2]], "geld": 30}}
const NEBEN := {
	"ps_spiegel": ["Neun Spiegel", {
		1: "In Versailles sammeln neun Spiegel das wenige Tageslicht für Solanges Orangerie. Vierhundert Sorten wachsen dort, auch der Weizen für Bastiens Brot. In Paris würde dasselbe Licht reichen, um jedem drei Stunden statt einer zu geben. Und der Graf, dem die Spiegel angeblich gehören, will damit vor allem tanzen.",
		2: "Es könnte für alle reichen, wenn man die Spiegel nach der Uhr dreht: morgens die Beete, nachmittags Paris. Dafür braucht es oben im Turm einen Gegenspiegel (zwei Rollen Spiegelfolie und den Aufzug), und der Graf müsste zustimmen.",
		9: "Das Licht ist verteilt."}],
	"ps_graf": ["Saal neun", {
		1: "In der Vitrine von Versailles liegt ein Dienstausweis: Aurèle Petit, Aufsicht, Saal neun. Das Foto kommt dir bekannt vor.",
		9: "Der Graf und sein Ausweis haben sich ausgesprochen."}],
	"ps_samen": ["Vierhundert Sorten", {
		1: "Solange traut keinem einzelnen Glashaus. Sie hat dir Saatgut mitgegeben, eins für die Uferbauern bei Dr. Samira in Kairo, eins für Professora Ivone im Wald über Rio. Wenn hier etwas schiefgeht, wächst es wenigstens dort.",
		2: "Ein Tütchen hat Erde gefunden. Das andere wartet noch.",
		9: "Versailles wächst jetzt an drei Orten."}]}
const NEBEN_PERSON := {"ps_spiegel": "solange", "ps_samen": "solange"}
const TATEN := {
	"ps_strahl": {"t": "Zwischen Versailles und dem Eiffelturm steht jeden Nachmittag ein Lichtstrahl, und du hast ihn gespannt.", "s": "»Siebzehn Kilometer Licht, über das Wasser, wie ein Seil! Meine Tante sagt, die Möwen fliegen drumherum.«", "w": 8},
	"ps_licht": {"t": "Paris hat drei Stunden Licht am Tag und kein Brot mehr. Beides verdankt es dir.", "s": "»Du hast den Parisern Licht gebracht und das Brot genommen. Haben die sich bedankt? Ich frage ehrlich.«", "w": 0},
	"ps_samen": {"t": "In Kairo und Rio keimt etwas aus einem Glashaus bei Paris.", "s": "»In Kairo wächst Gras aus Frankreich. Der Bauer hat einen Zaun drumgemacht und redet mit ihm.«", "w": 6}}
const MEINUNG := {
	"ps_strahl": {"kira": [2, "Ich habe mich eine Minute reingestellt. Nur eine. Na gut, vier."], "zehn": [2, "ICH HABE DAS LICHT GEHALTEN. ES HAT DURCH MEINE HAND GESCHIENEN."], "pip": [1, "Ich hätte Eintritt genommen. Ich habe nichts gesagt. Ich wollte nur, dass du es weißt."]},
	"ps_licht": {"kira": [-1, "Es ist heller. Und es riecht nach nichts mehr."], "zehn": [0, "SIE LESEN JETZT MEHR ALS EINE SEITE."]},
	"ps_samen": {"kira": [1, "Halme. Du schmuggelst Halme um die Welt. Ich mag diesen Job."], "zehn": [2, "ICH HABE DAS TÜTCHEN GETRAGEN. ES WAR NICHT SCHWER. ES WAR WICHTIG."]}}
const NACHKLANG := [
	[["spiegel_strahl"], "Nachmittags um drei dreht der Aufseher von Saal neun den großen Spiegel, und über Paris geht eine Stunde lang jemand spazieren, ganz ohne Grund."],
	[["spiegel_paris"], "In der Orangerie von Versailles steht das Glas offen. Solange hat die leeren Töpfe nach Größe sortiert und wartet auf besseres Wetter."],
	[["spiegel_beete"], "In der Orangerie wachsen vierhundert Sorten. Solange hat eine neue gezogen, eine kleine, zähe, die mit fast nichts auskommt. Sie hat sie nach Odile benannt."]]
const START := {
	"solange": [[["spiegel_paris"], "leer"], [["spiegel_strahl"], "froh"], [["solange_getroffen"], "wieder"]],
	"graf": [[["graf_petit"], "petit"], [["graf_getroffen"], "wieder"]],
	"ps_spiegel_": [[["spiegel_fertig"], "danach"], [["quest:ps_spiegel:0"], "schau"]],
	"ps_vitrine": [[["ausweis_da"], "danach"]],
	"ps_beete": [[["spiegel_paris"], "leer"]]}
const FRAGEN := {
	"odile": {"an": {
		"wieder": [{"t": "In Versailles stehen neun Spiegel, die Licht sammeln.", "wenn": ["ab:ps_spiegel:1", "!spiegel_fertig", "!odile_spiegel"], "zu": "spiegel"}],
		"danach": [{"t": "In Versailles stehen neun Spiegel, die Licht sammeln.", "wenn": ["ab:ps_spiegel:1", "!spiegel_fertig", "!odile_spiegel"], "zu": "spiegel"}]},
		"neu": {"spiegel": {"t": "Neun. Mit welchem Durchmesser? … Das wären drei Stunden. Für jeden. Drei! Ich könnte die Marken abschaffen. Ich könnte die Garde nach Hause schicken und ihnen sagen, sie sollen etwas lesen. Wem gehören die Spiegel? Nein. Ich will es nicht wissen. Holen Sie sie.", "do": ["set:odile_spiegel"], "a": [
				{"t": "Davon lebt dort ein Garten. Auch Bastiens Weizen.", "zu": "spiegel2"}, {"t": "Ich sehe, was ich tun kann.", "zu": ""}]},
			"spiegel2": {"t": "Natürlich. Natürlich lebt davon etwas. Es lebt immer irgendetwas davon. … Eine Stunde am Tag würde reichen, wenn sie alle auf einmal kämen. Mittags. Nein, nachmittags. Gab es das nicht mal, Nachmittage?", "do": ["quest:ps_spiegel:2"], "a": [{"t": "Man müsste sie nach der Uhr drehen.", "zu": ""}]}}},
	"bastien": {"an": {
		"wieder": [{"t": "Woher hast du eigentlich dein Mehl?", "zu": "mehl"}],
		"frei": [{"t": "Woher hast du eigentlich dein Mehl?", "zu": "mehl"}]},
		"neu": {"mehl": {"t": "Von einer Frau mit sehr großem Hut. Sie wohnt in Versailles in einem Glashaus und schimpft, wenn man auf die Schwelle tritt. Einmal im Monat stellt sie mir einen Sack hin und sagt: »Nicht verschwenden.« Ich glaube, sie mag mich.", "a": [{"t": "Das glaube ich auch.", "zu": ""}]}}}}
const D := {
"solange": {
	"erst": {"t": "Nicht auf die Schwelle! … Danke. Darunter schläft der Schnittlauch. Vidal. Das hier ist die Orangerie, und bevor Sie fragen: Nein, Sie dürfen nichts probieren. Doch, riechen. Einmal. Kurz.", "do": ["set:solange_getroffen", "quest:ps_spiegel:1"], "a": [
		{"t": "(Kurz riechen.)", "zu": "riechen"},
		{"t": "Woher kommt das Licht?", "zu": "licht"},
		{"t": "Ich passe auf den Schnittlauch auf.", "zu": ""}]},
	"riechen": {"t": "Das ist Tomate. Nicht die Frucht, das Blatt. Manche weinen dabei, das ist normal. Es sind vierhundert Sorten. Ein paar davon gibt es sonst nirgends mehr, und von zweien weiß ich nicht mal, was sie werden wollen.", "do": ["einmal:solange_tomate:xp:30"], "a": [{"t": "Woher kommt das Licht?", "zu": "licht"}, {"t": "Danke.", "zu": ""}]},
	"licht": {"t": "Von den Spiegeln. Neun Stück, früher hing damit ein ganzer Saal voll. Es ist auch hier dunkel, aber neunmal ein bisschen ist genug für Weizen. Der Graf behauptet, sie gehören ihm. Er leiht sie mir tagsüber. Nachts dreht er sie um und tanzt.", "a": [
		{"t": "In Paris bekommt jeder eine Stunde Licht pro Woche.", "zu": "paris"},
		{"t": "Was wächst hier alles?", "zu": "sorten"},
		{"t": "Großzügig von ihm.", "zu": ""}]},
	"paris": {"t": "Ich weiß. Ich habe eine Schwester dort. Sie hat Marke 806. Und trotzdem: Wenn ich die Spiegel weggebe, haben neuntausend Leute drei schöne Stunden und in fünf Wochen keinen Weizen mehr. Dann haben sie helles Nichts.", "a": [
		{"t": "Wie viel Licht brauchen die Pflanzen wirklich?", "probe": ["heilen", 34], "zu": "wieviel", "nein": "wieviel_nein"},
		{"t": "Das verstehe ich.", "zu": ""}]},
	"wieviel_nein": {"t": "Alles. Fragen Sie eine Mutter, wie viel ihr Kind braucht.", "a": [{"t": "Schon gut.", "zu": ""}]},
	"wieviel": {"t": "Sie kennen sich mit Lebewesen aus, was? … Fünf Stunden. Am Vormittag. Danach stehen sie nur noch da und sehen gut aus. Aber wenn ich das laut sage, stehen morgen zwölf Leute mit Schraubenschlüsseln hier.", "do": ["quest:ps_spiegel:2", "xp:60"], "a": [
		{"t": "Vormittags die Beete, nachmittags Paris. Wer dreht die Spiegel?", "zu": "drehen"}]},
	"drehen": {"t": "Das kann nur er. Er hat es dreißig Jahre lang gemacht, jeden Morgen, jeden Abend, auf den Millimeter. Ein Graf! Ich habe mich immer gewundert, wo ein Graf so etwas lernt.", "a": [{"t": "Das wundert mich auch.", "zu": ""}]},
	"sorten": {"t": "Bohnen, Weizen, Fenchel, drei Sorten Hoffnung, eine davon bitter. Wenn hier einmal der Hagel durchs Dach kommt, ist alles weg, auf der ganzen Welt. Ich schlafe schlecht. Sie fliegen doch herum, oder?", "a": [
		{"t": "Soll ich etwas davon mitnehmen?", "zu": "samen"}, {"t": "Zu viel Verantwortung.", "zu": ""}]},
	"samen": {"t": "Zwei Tütchen. Eins nach Kairo, dort gibt es eine Doktorin, die alles beschriftet, das gefällt mir. Eins nach Rio, dort soll noch ein Wald stehen, und eine alte Frau davor, die beißt. Trocken halten. Nicht reinniesen. Und nicht aus Versehen essen.", "do": ["gib:samen:2", "quest:ps_samen:1", "set:samen_da"], "a": [{"t": "Ich niese nie.", "zu": ""}]},
	"wieder": {"t": "Schwelle!", "a": [
		{"t": "Hast du etwas gegen Spiegel, die sich drehen?", "wenn": ["quest:ps_spiegel:1"], "zu": "paris"},
		{"t": "Wissen Sie, dass der Graf keiner ist?", "wenn": ["hat:ausweis:1"], "zu": "ausweis"},
		{"t": "Was wächst hier alles?", "wenn": ["!samen_da"], "zu": "sorten"},
		{"t": "Die Tütchen sind angekommen.", "wenn": ["quest:ps_samen:9", "!samen_dank"], "zu": "samen_dank"},
		{"t": "Ich steige drüber.", "zu": ""}]},
	"samen_dank": {"t": "Beide? Und jemand gießt? … Entschuldigen Sie, ich habe nur etwas im Auge. Erde. Hier. Die ist reif. Ich habe neun Monate gewartet, und ich glaube, ich habe auf Sie gewartet.", "do": ["set:samen_dank", "gib:tran:2", "gib:brot:1", "xp:160"], "a": [{"t": "(Die beste Tomate der Welt essen.)", "zu": ""}]},
	"ausweis": {"t": "Petit, Aufsicht, Saal neun. Ach, der. Natürlich weiß ich das. Er hat mir vor dreißig Jahren verboten, einen Kaugummi unter die Bank zu kleben. Ein Graf hätte das nicht bemerkt. Sagen Sie ihm nicht, dass ich es weiß. Sagen Sie ihm höchstens, dass es niemanden stört.", "do": ["set:solange_wusste"], "a": [{"t": "Das sage ich ihm.", "zu": ""}]},
	"froh": {"t": "Fünf Stunden für die Bohnen, eine für meine Schwester. Sie hat mir geschrieben, sie habe Sommersprossen bekommen. Sie ist einundsechzig!", "a": [
		{"t": "Was wächst hier alles?", "wenn": ["!samen_da"], "zu": "sorten"},
		{"t": "Die Tütchen sind angekommen.", "wenn": ["quest:ps_samen:9", "!samen_dank"], "zu": "samen_dank"},
		{"t": "Grüßen Sie sie.", "zu": ""}]},
	"leer": {"t": "Sie können ruhig auf die Schwelle treten. Der Schnittlauch war einer der ersten.", "a": [
		{"t": "Was ist übrig?", "wenn": ["!samen_da"], "zu": "leer2"}, {"t": "Es tut mir leid.", "zu": ""}]},
	"leer2": {"t": "Zwei Tütchen Samen. Mehr habe ich nicht gerettet. Nehmen Sie sie mit, irgendwohin, wo keiner Spiegel braucht. Kairo. Rio. Mir egal. Weit.", "do": ["gib:samen:2", "quest:ps_samen:1", "set:samen_da"], "a": [{"t": "Ich finde einen Platz.", "zu": ""}]}},
"graf": {
	"erst": {"t": "Hoheit! Sie kommen zu früh zum Ball oder achtundvierzig Jahre zu spät. Beides verzeihe ich. Aurèle de Brisé-Montclair, Graf, der Letzte. Bitte beachten Sie das Parkett. Es ist aus dem achtzehnten Jahrhundert, und die Pfütze auch.", "do": ["set:graf_getroffen", "quest:ps_spiegel:1"], "a": [
		{"t": "Die Spiegel gehören Ihnen?", "zu": "spiegel"},
		{"t": "Sie geben jeden Abend einen Ball?", "zu": "ball"},
		{"t": "Hoheit verabschiedet sich.", "zu": ""}]},
	"ball": {"t": "Jeden. Es kommen vierzig, fünfzig Leute, mit dem Boot, im Regen. Seifenhändler, Netzflicker. Ich nenne sie alle Hoheit. Haben Sie eine Ahnung, was das mit einem Rücken macht, wenn ihn einmal am Tag jemand Hoheit nennt?", "a": [{"t": "Er wird gerade.", "zu": "ball2"}, {"t": "Die Spiegel gehören Ihnen?", "zu": "spiegel"}]},
	"ball2": {"t": "Er wird gerade! Sie verstehen Architektur.", "a": [{"t": "Und die Spiegel?", "zu": "spiegel"}, {"t": "Guten Abend, Graf.", "zu": ""}]},
	"spiegel": {"t": "Seit Generationen. Man hat mir schon viel dafür geboten. Aber ohne Spiegel ist ein Ball nur eine Menge Leute im Dunkeln, die nicht wissen, wohin mit den Händen.", "a": [
		{"t": "Paris bräuchte sie eine Stunde am Tag. Würden Sie sie drehen?", "wenn": ["quest:ps_spiegel:2"], "zu": "drehen"},
		{"t": "Ich habe Ihren Dienstausweis gefunden, Monsieur Petit.", "wenn": ["hat:ausweis:1"], "zu": "ausweis"},
		{"t": "Verstehe.", "zu": ""}]},
	"drehen": {"t": "Eine Stunde? Jeden Tag? Ein Graf hat keinen Dienstplan, Hoheit. Dienstpläne sind etwas für … für Personal.", "a": [
		{"t": "Neuntausend Leute würden jeden Nachmittag gerade stehen.", "probe": ["reden", 60], "zu": "ja", "nein": "drehen_nein"},
		{"t": "Ein Tanz. Wenn ich nicht stolpere, drehen Sie.", "probe": ["flink", 7], "zu": "tanz", "nein": "stolpern"},
		{"t": "Schade.", "zu": ""}]},
	"drehen_nein": {"t": "Sie sprechen wie ein Minister. Ich hatte früher mit Ministern zu tun. Ich musste ihnen sagen, dass man die Bilder nicht anfasst. Ich meine: ließ ihnen sagen.", "a": [{"t": "Ließen Sie. Natürlich.", "zu": ""}]},
	"stolpern": {"t": "Das war mein Fuß, Hoheit. Und das der andere. Üben Sie. Der Ball ist jeden Abend.", "a": [{"t": "Verzeihung.", "zu": ""}]},
	"tanz": {"t": "Er zählt leise mit, eins zwei drei, eins zwei drei, und führt so genau, als läge auf dem Boden eine Linie, die nur er sieht. Am Ende verbeugt er sich vor dir. »Ich drehe«, sagt er. »Um drei Uhr. Man hätte mich nur einmal auffordern müssen.«", "do": ["set:graf_dreht", "xp:130"], "a": [{"t": "Um drei.", "zu": ""}]},
	"ja": {"t": "Jeden Nachmittag, neuntausend, gleichzeitig … Das wäre der größte Ball, den dieses Haus je gegeben hat. Und keiner wüsste, dass es einer ist. Um drei Uhr, sagen Sie? Ich werde pünktlich sein. Ich war immer pünktlich. Als Graf, meine ich.", "do": ["set:graf_dreht", "xp:120"], "a": [{"t": "Als Graf. Natürlich.", "zu": ""}]},
	"ausweis": {"t": "… Wo haben Sie den … Saal neun. Achtundzwanzig Jahre lang. »Bitte Abstand halten.« »Bitte nicht berühren.« Das ist alles, was ich je gesagt habe. Dann kam das Wasser, und es war keiner mehr da, der wusste, wer ich nicht bin. Werden Sie es ihnen sagen?", "do": ["quest:ps_graf:1"], "a": [
		{"t": "(Ihm den Ausweis geben.) Hier. Den hat niemand gesehen.", "zu": "geben"},
		{"t": "Solange weiß es seit dreißig Jahren. Wegen eines Kaugummis.", "wenn": ["solange_wusste"], "zu": "wusste"},
		{"t": "Alle sollten es wissen. Heute Abend, vor dem ersten Tanz.", "zu": "alle"}]},
	"geben": {"t": "Er steckt den Ausweis in die Innentasche, dorthin, wo bei anderen das Herz ist. »Danke«, sagt er. »Hoheit.« Und diesmal meint er es wörtlich.", "do": ["nimm:ausweis:1", "quest:ps_graf:9", "set:graf_dreht", "xp:140", "ruf:3"], "a": [{"t": "Um drei Uhr, Graf. Paris wartet auf Licht.", "zu": ""}]},
	"wusste": {"t": "Der Kaugummi! Das war SIE? … Dreißig Jahre. Und sie nennt mich jeden Morgen Graf. Mit diesem Gesicht. Wissen Sie, was das heißt? Ich war nie allein damit. Ich war dreißig Jahre lang nicht allein damit, und keiner sagt mir was!", "do": ["nimm:ausweis:1", "quest:ps_graf:9", "set:graf_petit", "set:graf_dreht", "xp:200", "ruf:5", "gib:mantel:1"], "a": [{"t": "Sie sagt, es stört niemanden.", "zu": ""}]},
	"alle": {"t": "Am Abend steht er auf dem Parkett und liest seinen Ausweis vor, wie ein Todesurteil. Es ist still. Dann hebt der Seifenhändler die Hand: »Und tanzen wir jetzt, Hoheit?« Er sagt Hoheit. Alle sagen es. Aurèle Petit dreht sich zu den Spiegeln um und tut sehr lange so, als müsste er sie putzen.", "do": ["nimm:ausweis:1", "quest:ps_graf:9", "set:graf_petit", "set:graf_dreht", "xp:180", "ruf:5"], "a": [{"t": "(Mittanzen.)", "zu": ""}]},
	"wieder": {"t": "Hoheit! Aufrecht, aufrecht. Man sieht Sie neunmal.", "a": [
		{"t": "Reden wir über die Spiegel.", "wenn": ["!graf_dreht"], "zu": "spiegel"},
		{"t": "Ich habe Ihren Dienstausweis gefunden, Monsieur Petit.", "wenn": ["hat:ausweis:1"], "zu": "ausweis"},
		{"t": "Darf ich mich im Schloss hinlegen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "(Aufrecht weitergehen.)", "zu": ""}]},
	"ruhe": {"t": "Das Bett der Königin ist belegt, dort trocknen Zwiebeln. Aber in Saal neun steht eine Bank. Ich habe darauf nie gesessen. Nie. Bitte.", "do": ["ruhe"], "a": [{"t": "Sehr gütig.", "zu": ""}]},
	"petit": {"t": "Petit, Saal neun, Lichtdienst. Ich habe es auf ein Schild geschrieben. Darunter steht: »Bitte berühren.«", "a": [
		{"t": "Darf ich mich im Schloss hinlegen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Schönes Schild.", "zu": ""}]}},
"ps_vitrine": {
	"erst": {"t": "Eine Vitrine aus der Zeit, als hier Leute für Eintritt anstanden. Darin ein Fächer, ein Schuh, ein Gebiss und ganz hinten, mit dem Gesicht nach unten, eine Plastikkarte. Der Riegel ist neu.", "a": [
		{"t": "Den Riegel öffnen.", "probe": ["mechanik", 38], "zu": "auf", "nein": "nein"},
		{"t": "Vorsichtig die Scheibe herausheben.", "probe": ["schleichen", 34], "zu": "auf", "nein": "nein"},
		{"t": "Das Gebiss betrachten.", "zu": "gebiss"},
		{"t": "Weitergehen.", "zu": ""}]},
	"gebiss": {"t": "»Königliches Gebiss, Echtheit umstritten.« Es sieht dich an, als hättest du gerade etwas Dummes gesagt.", "a": [{"t": "Zurück zum Riegel.", "zu": "erst"}, {"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Es quietscht. In der Ferne ruft jemand, aus reiner Gewohnheit: »Bitte Abstand halten!«", "a": [{"t": "Verzeihung.", "zu": ""}]},
	"auf": {"t": "MUSÉE NATIONAL. PETIT, AURÈLE. AUFSICHT, SAAL 9. Auf dem Foto ist er jung, trägt einen Schnurrbart und schaut so streng, wie man nur schaut, wenn man sehr freundlich ist.", "do": ["gib:ausweis:1", "set:ausweis_da", "quest:ps_graf:1", "xp:60"], "a": [{"t": "Einstecken.", "zu": ""}]},
	"danach": {"t": "Fächer, Schuh, Gebiss. Neben dem Schuh ist ein heller Fleck, wo etwas lag.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ps_grammophon": {
	"erst": {"t": "Ein Trichter aus Messing, eine Kurbel, eine Platte mit Sprung. Er springt immer an derselben Stelle. Die Tänzer hier haben daraus einen Schritt gemacht.", "a": [
		{"t": "Die Nadel nachschleifen.", "probe": ["mechanik", 30], "zu": "heil", "nein": "kratz"}, {"t": "Den Schritt probieren.", "zu": "schritt"}, {"t": "Weitergehen.", "zu": ""}]},
	"heil": {"t": "Der Sprung ist weg. Drei Leute bleiben mitten im Walzer stehen und schauen dich vorwurfsvoll an. Du machst den Sprung wieder hinein.", "do": ["einmal:grammo:xp:40"], "a": [{"t": "Entschuldigung.", "zu": ""}]},
	"kratz": {"t": "Jetzt sind es zwei Sprünge. Jemand klatscht. Der Walzer ist jetzt ein Tango.", "a": [{"t": "Verbeugen.", "zu": ""}]},
	"schritt": {"t": "Vor, seit, Sprung. Vor, seit, Sprung. Beim vierten Mal weißt du nicht mehr, ob du tanzt oder stolperst, und das ist wohl der Trick.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ps_beete": {
	"erst": {"t": "Kleine Schilder, Hunderte. »Linse, grün, unbeirrbar.« »Rote Bete, vermutlich.« »Unbekannt, bitte abwarten.« Das letzte hat jemand mit einem Herz versehen.", "a": [{"t": "Abwarten.", "zu": ""}]},
	"leer": {"t": "Trockene Erde. Die Schilder stehen noch. »Unbekannt, bitte abwarten.«", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ps_spiegel_": {
	"schau": {"t": "Ein Spiegel, größer als du, auf einem goldenen Bein. Darin steht jemand mit Visier und Kabeln und sieht müder aus, als du dich fühlst.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"erst": {"t": "Neun Spiegel auf Drehgelenken, frisch geölt. Man könnte sie abschrauben. Man könnte sie auch in Ruhe lassen. Oder man richtet sie jeden Tag neu aus.", "a": [
		{"t": "Nachmittags auf den Eiffelturm richten.", "wenn": ["graf_dreht", "quest:ps_spiegel:2"], "zu": "strahl"},
		{"t": "Abschrauben und nach Paris bringen.", "wenn": ["odile_spiegel"], "zu": "paris"},
		{"t": "Sie gehören zu den Beeten. Alles bleibt, wie es ist.", "zu": "beete"},
		{"t": "Noch nichts tun.", "zu": ""}]},
	"strahl": {"t": "Siebzehn Kilometer. Auf der anderen Seite müsste etwas hängen, das den Strahl auffängt und verteilt. Oben im Turm, so hoch wie möglich.", "a": [
		{"t": "Zwei Rollen Spiegelfolie, oben im Aufzug aufgespannt.", "wenn": ["hat:folie:2", "paris_zugang"], "zu": "strahl2"},
		{"t": "Dafür fehlt mir noch etwas. (2 Rollen Spiegelfolie und der Aufzug im Turm)", "zu": ""}]},
	"strahl2": {"t": "Du hängst oben im Turm die Folie auf, zwischen drei Beinen und einer Lücke. Um drei Uhr dreht in Versailles jemand einen Spiegel, auf den Millimeter. Ein Strich aus Licht springt über das Wasser, trifft die Folie und zerplatzt über der Stadt. Neuntausend Leute bleiben stehen. Dann nimmt einer die Mütze ab, und dann alle.", "do": ["nimm:folie:2", "set:spiegel_strahl", "set:spiegel_fertig", "quest:ps_spiegel:9", "tat:ps_strahl", "ruf:14", "xp:340"], "a": [{"t": "(Auch die Mütze abnehmen.)", "zu": ""}]},
	"paris": {"t": "Es dauert einen Tag, neun Schrauben pro Stück. Solange steht in der Tür der Orangerie, auf der Schwelle. Sie sagt nichts, und sie geht auch nicht hinein. In Paris stellt Odile die Spiegel auf und streicht zum ersten Mal in ihrem Leben eine Zeile durch.", "do": ["set:spiegel_paris", "set:spiegel_fertig", "quest:ps_spiegel:9", "tat:ps_licht", "ruf:4", "xp:180"], "a": [{"t": "Es war für neuntausend.", "zu": ""}]},
	"beete": {"t": "Du ziehst nur eine lockere Schraube nach. In Paris ist Nummer 214 dran.", "do": ["set:spiegel_beete", "set:spiegel_fertig", "quest:ps_spiegel:9", "ruf:2", "xp:90"], "a": [{"t": "Weitergehen.", "zu": ""}]},
	"danach": {"t": "Im Spiegel steht jemand mit Visier und Kabeln. Heute steht er etwas gerader.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
