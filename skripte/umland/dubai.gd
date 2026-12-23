extends RefCounted
## Der Eisberg: Wasser fuer zehn Jahre, und 180 Leute wohnen darauf
const FIGUREN := {
	"solberg": {"n": "Ingrid Solberg", "u": "Glaziologin und Schlepperkapitänin", "wer": true, "bild": "solberg_2", "por": "solberg", "grp": "dubai", "mut": 80, "hp": 54, "ap": 7, "waffe": "haken", "s": [8, 14], "wap": 3, "rw": 2, "fert": 62, "aus": 5, "rs": 3, "flink": 4, "xp": 45, "ton": "blitz", "beute": [["haken2", 1, .5]]},
	"faisal": {"n": "Faisal der Eismann", "u": "Hat den Berg gekauft, mit Quittung", "wer": true, "bild": "faisal_0", "por": "faisal", "grp": "dubai", "mut": 40, "hp": 40, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 6, "rs": 1, "flink": 5, "xp": 20, "beute": [["muenze", 2, 1]]},
	"eisleute": {"n": "Eisbewohnerin", "u": "Seit zwei Jahren unterwegs", "bild": "eisleute_0", "por": "eisleute", "grp": "dubai", "bummelt": true, "mut": 45, "hp": 38, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 52, "aus": 4, "rs": 1, "flink": 4, "xp": 15, "beute": [["fisch", 2, .6]]},
}
const DINGE := {"zum_eis": "Zum Eisberg vor der Küste"}
const VIERTEL := {"dubai_eis": {"n": "Eisberg Nummer sieben", "u": "Aus Grönland, zwei Jahre Anreise", "musik": "dubai", "sonne": Color(1.02, 1.03, 1.06), "schatten": Color(.80, .86, .96),
	"BESETZUNG": {"p1": "solberg", "p2": "faisal", "p3": "eisleute", "p4": "eisleute", "p5": "eisleute", "p6": "eisleute", "g2": "eisleute", "g3": "eisleute"},
	"DINGE": {"riss": "Messgerät am Riss", "bohrkern": "Eiskerne", "ladung": "Sprengladung", "kessel": "Schmelzkessel", "zum_haupt": "Zum Hotel"}}}
const DIALOGDINGE := {"riss": "du_riss", "bohrkern": "du_bohrkern", "ladung": "du_ladung", "kessel": "du_kessel"}
const WICHTIG := {"riss": ["quest:du_eis:1", "!eis_riss"], "ladung": ["quest:du_eis:2"], "bohrkern": ["solberg_getroffen", "!eiskern_da"]}
const HINWEISE := {}
const SPRUECHE := {
	"eisleute": [[["eis_hotel"], "»Zimmer 1104. Es gibt eine Klimaanlage! Ich habe sie auf minus vier gestellt, wegen des Heimwehs.«"], "»Wir sind schon an Portugal vorbeigekommen. Die haben gewunken und sind dann schnell weggefahren.«", "»Bitte nicht hüpfen. Er merkt sich alles.«", "»Mein Sohn hat gefragt, ob das Land auch schmilzt. Ich habe gesagt: langsamer.«", "»Nachts singt er. Tief unten. Ingrid sagt, das ist Druck. Ich sage, das ist ein Lied.«"],
	"durst": [[["!solberg_getroffen"], "»Vor der Küste liegt ein Eisberg. Ein ganzer! Durch das grüne Tor kommt man hin. Mitbringen darf man nichts, habe ich gehört.«"], [["eis_hotel"], "»Eiswürfel! Der Roboter hat mich gefragt, wie viele. Ich habe geweint und gesagt: drei.«"], [["eis_gesprengt"], "»Zehn Jahre Wasser. Und da draußen treiben die, die drauf gewohnt haben. Schmeckt nach gar nichts, das Wasser. Leider.«"]]}
const KISTEN := {
	"dubai_eis/kiste_a": {"n": "Expeditionsschlitten", "drin": [["buch_du", 1], ["tran", 1]]},
	"dubai_eis/kiste_b": {"n": "Materialkiste", "schloss": 52, "drin": [["panzer3", 1]], "geld": 30},
	"dubai_eis/kiste_c": {"n": "Eingefrorene Kiste", "drin": [["fisch", 5], ["schrott", 1]]}}
const NEBEN := {
	"du_eis": ["Nummer sieben", {
		1: "Vor Dubai liegt ein Eisberg aus Grönland, Trinkwasser für zehn Jahre. Händler Faisal hat ihn gekauft und will ihn morgen in vierzig Stücke sprengen. Auf dem Berg wohnen 180 Leute, die mit ihm gekommen sind. Glaziologin Solberg misst einen Riss, über den sie nicht gern spricht.",
		2: "Der Riss ist schlimmer, als Solberg zugibt. In neun Tagen zerbricht der Berg von allein, ob Faisal sprengt oder nicht. Die Leute müssen runter. Die Frage ist nur, wohin, und ob vom Eis etwas übrig bleibt. In Dubai gibt es ein Hotel mit zweihundert Betten.",
		9: "Eisberg Nummer sieben ist angekommen, so oder so."}],
	"du_kern": ["Der dunkle Streifen", {
		1: "In Solbergs Eiskernen gibt es einen dunklen Streifen, die Asche des Einschlags. Er hört vor zwölf Jahren auf. Wenn das stimmt, ist der Himmel längst sauber. Solberg will einen zweiten Zeugen: alte Wetterdaten, wie sie vielleicht noch in der Bibliothek von Alexandria stehen.",
		9: "Eis, Hafenbücher und Station 9 sagen dasselbe: Der Himmel ist seit zwölf Jahren sauber. Du hast es mit Stempel."}]}
const NEBEN_PERSON := {"du_eis": "solberg", "du_kern": "solberg"}
const TATEN := {
	"du_gletscher": {"t": "In Dubai ist ein ganzer Eisberg ins Hotel gezogen, mitsamt den Leuten.", "s": "»Der Roboter bucht jetzt Zimmer nach Temperatur. 180 Leute wollten ›sehr kalt‹. Er war glücklich.«", "w": 8},
	"du_spreng": {"t": "In Dubai gibt es Wasser für zehn Jahre. Der Eisberg, von dem es stammt, war bewohnt.", "s": "»180 Leute auf vierzig Schollen. Man hat sie eingesammelt. Fast alle. Ich habe ein Glas davon getrunken, bevor ich es wusste.«", "w": -9},
	"du_bruch": {"t": "Vor Dubai ist ein Eisberg zerbrochen. Alle waren unten. Das Wasser hat das Meer bekommen.", "s": "»Zehn Jahre Wasser, einfach weg! Aber alle leben. Mein Mann sagt, das eine ist mehr wert. Mein Mann hat keinen Durst.«", "w": 2}}
const MEINUNG := {
	"du_gletscher": {"kira": [2, "Ein Hotel voller Leute in Pelzmänteln, die die Klimaanlage umarmen. Reisen bildet."], "zehn": [2, "KARIM HAT GEFRAGT, OB EIS EIN HAUSTIER IST. ICH HABE JA GESAGT."], "pip": [2, "Eis im Drink! Ich war dreiundfünfzig Jahre alt und hatte noch nie Eis im Drink!"]},
	"du_spreng": {"kira": [-4, "Ich hab die Lichter auf den Schollen gezählt. Dann hat eins aufgehört."], "zehn": [-4, "SIE WOHNTEN DORT."], "pip": [-3, "Man wirft keinen raus und sprengt dann die Wohnung. In der Reihenfolge nicht und in keiner."]},
	"du_bruch": {"kira": [1, "Es hat gekracht wie das Ende der Welt. Und dann hat einer gelacht, weil alle da waren."], "zehn": [1, "ER HAT GESUNGEN, ALS ER ZERBRACH."]}}
const NACHKLANG := [
	[["eis_hotel"], "Im Keller des Hotels liegt ein Stück Grönland in der Größe eines Hauses und tropft in vierzig Leitungen. Karim-7 hat ihm eine Zimmernummer gegeben."],
	[["eis_gesprengt"], "In Dubai trinkt man Wasser, das älter ist als die Schrift. Ingrid Solberg ist nach Norden gefahren, allein, um nachzusehen, ob noch etwas da ist."],
	[["eis_gebrochen"], "Vor Dubai schwammen eine Woche lang kleine weiße Inseln. Kinder sind hinausgerudert und haben davon gegessen, bis ihnen die Zähne wehtaten."]]
const START := {
	"solberg": [[["eis_gesprengt"], "leer"], [["eis_fertig"], "danach"], [["solberg_getroffen"], "wieder"]],
	"faisal": [[["eis_fertig"], "danach"], [["faisal_getroffen"], "wieder"]],
	"du_riss": [[["eis_fertig"], "danach"], [["eis_riss"], "nochmal"]],
	"du_ladung": [[["eis_fertig"], "leer"], [["eis_entschaerft"], "aus"]],
	"du_bohrkern": [[["eiskern_da"], "danach"]],
	"du_kessel": [[["eis_hotel"], "danach"]]}
const FRAGEN := {
	"karim": {"an": {
		"wieder": [{"t": "Hätten Sie Platz für 180 Gäste, die sehr kalte Zimmer mögen?", "wenn": ["quest:du_eis:2", "!karim_eis"], "zu": "eis"}],
		"danach": [{"t": "Hätten Sie Platz für 180 Gäste, die sehr kalte Zimmer mögen?", "wenn": ["quest:du_eis:2", "!karim_eis"], "zu": "eis"}],
		"gaeste": [{"t": "Der Himmel ist seit zwölf Jahren sauber. Hier, mit Stempel.", "wenn": ["eis_beweis", "!dubai_zugang"], "zu": "beweis"}]},
		"neu": {
			"eis": {"t": "GÄSTE MIT TEMPERATURWUNSCH. DAS IST GEHOBENES SEGMENT. BRINGEN DIE HERRSCHAFTEN GEPÄCK?", "a": [
				{"t": "Einen Eisberg.", "zu": "eis2"}]},
			"eis2": {"t": "EINEN. EISBERG. … DAS HAUS VERFÜGT ÜBER EINEN KÜHLKELLER VON VIERTAUSEND QUADRATMETERN. ER WAR FÜR HUMMER VORGESEHEN. DER HUMMER IST NIE GEKOMMEN. SAGEN SIE DEN HERRSCHAFTEN, WIR FREUEN UNS. SAGEN SIE DEM EISBERG, WIR FREUEN UNS AUCH.", "do": ["set:karim_eis", "xp:120"], "a": [{"t": "Er wird gerührt sein.", "zu": ""}]},
			"beweis": {"t": "EIN STEMPEL. AUS ALEXANDRIA. DANN IST SEIT ZWÖLF JAHREN SCHÖNES WETTER BESTELLT, UND ICH HABE DEN WECKRUF VERPASST. DAS IST MIR SEHR PEINLICH. BITTE, DAS PULT. SOFORT. ENTSCHULDIGEN SIE.", "do": ["set:dubai_zugang", "quest:dubai:2", "xp:260", "ruf:6"], "a": [{"t": "Das kann jedem passieren.", "zu": ""}]}}},
	"noura": {"an": {
		"wieder": [{"t": "Draußen liegt ein Eisberg. Faisal will ihn sprengen.", "wenn": ["ab:du_eis:1", "!eis_fertig"], "zu": "eis"}],
		"danach": [{"t": "Draußen liegt ein Eisberg. Faisal will ihn sprengen.", "wenn": ["ab:du_eis:1", "!eis_fertig"], "zu": "eis"}]},
		"neu": {"eis": {"t": "Ich weiß. Ich träume seit einer Woche davon. Ich lecke daran, im Traum. … Dann wache ich auf und denke an die, die draufsitzen. Wir standen achtundvierzig Jahre vor einer Tür, hinter der Wasser war. Ich will nicht die sein, vor deren Tür jetzt die anderen stehen.", "a": [{"t": "Ich suche eine Lösung.", "zu": ""}]}}},
	"odile": {"an": {
		"turm": [{"t": "Der Himmel ist seit zwölf Jahren sauber. Eis, Hafenbücher, Station 9. Mit Stempel.", "wenn": ["eis_beweis", "!paris_zugang"], "zu": "beweis"}]},
		"neu": {"beweis": {"t": "Ein Stempel. Ein echter. Mit Datum. … Zwölf Jahre. Ich habe zwölf Jahre lang Licht verteilt, das einfach dagewesen wäre. Wissen Sie, wie viele Marken das sind? Ich schon. Ich weiß es auf die Marke genau. Fahren Sie hoch. Bitte.", "do": ["set:paris_zugang", "quest:paris:2", "xp:260", "ruf:6"], "a": [{"t": "Sie konnten es nicht wissen.", "zu": ""}]}}},
	"shen": {"an": {
		"station": [{"t": "Die Notlage ist seit zwölf Jahren vorbei. Hier ist der Beweis, mit Stempel.", "wenn": ["eis_beweis", "!shanghai_zugang"], "zu": "beweis"}]},
		"neu": {"beweis": {"t": "Zwölf Jahre? »Geht die Notlage vorüber …« So fängt ein Paragraf an, den ich nie zu Ende gelesen habe. Ich fürchte, Sie haben mich gerade zwölf Jahre Miete gekostet. Mal neunzigtausend. Setzen Sie sich an Ihr Pult. Ich brauche einen Taschenrechner und einen Schnaps.", "do": ["set:shanghai_zugang", "set:shanghai_bereit", "set:shanghai_frei", "quest:shanghai:2", "xp:300", "ruf:10"], "a": [{"t": "In dieser Reihenfolge?", "zu": ""}]}}}}
const D := {
"solberg": {
	"erst": {"t": "Geh langsam. Nicht wegen dir, wegen ihm. Solberg. Ich habe ihn von Grönland hergezogen, zwei Jahre, mit einem Schlepper, der eigentlich für Sandkähne gebaut war. Er heißt Nummer sieben. Die ersten sechs sind geschmolzen.", "do": ["set:solberg_getroffen", "quest:du_eis:1"], "a": [
		{"t": "Hier wohnen Leute?", "zu": "leute"},
		{"t": "Was messen Sie da?", "zu": "messen"},
		{"t": "(Sehr langsam gehen.)", "zu": ""}]},
	"leute": {"t": "Hundertachtzig. Erst waren es elf, meine Mannschaft. Dann kamen Schiffbrüchige, dann deren Vettern. Auf See ist ein Eisberg das Solideste, was man finden kann. Sie haben Häuser gebaut. Ich habe gesagt: Baut nichts Festes. Sie haben Vorhänge aufgehängt.", "a": [
		{"t": "Und jetzt?", "zu": "jetzt"}]},
	"jetzt": {"t": "Jetzt habe ich ihn verkauft. An Faisal. Das war immer der Plan: Wasser für eine Stadt ohne Wasser. Ich habe das den Leuten auch gesagt, damals, am Anfang. Ich habe es nur sehr lange nicht wiederholt. Morgen will er sprengen.", "a": [
		{"t": "Was messen Sie da?", "zu": "messen"}, {"t": "Das ist kein guter Plan.", "zu": "plan"}]},
	"plan": {"t": "Es war ein sehr guter Plan. Dann haben sie Vorhänge aufgehängt.", "a": [{"t": "Ich rede mit Faisal.", "zu": ""}]},
	"messen": {"t": "Eis redet. Man muss nur ein Ohr dafür haben, oder eine Sonde. Das meiste ist belanglos. Er knackt, er seufzt, er beschwert sich über die Temperatur. … Schau bitte nicht so genau auf die Anzeige.", "a": [
		{"t": "Warum nicht?", "zu": "warum"}, {"t": "Was sind das für Stangen auf dem Tisch?", "wenn": ["!eiskern_da"], "zu": "kern"}, {"t": "Gut.", "zu": ""}]},
	"warum": {"t": "Weil ich dann etwas sagen müsste.", "a": [{"t": "(Sich die Anzeige ansehen.)", "zu": ""}]},
	"kern": {"t": "Kerne. Jeder Zentimeter ein Jahr. Da, der dunkle Strich, das ist der Einschlag. Asche. Und hier oben … wird es wieder weiß. Seit zwölf Zentimetern. Ich habe dreimal gebohrt. Es wird immer wieder weiß. Weißt du, was das heißt?", "a": [
		{"t": "Dass der Himmel längst sauber ist.", "zu": "kern2"}]},
	"kern2": {"t": "Oder dass ich mich dreimal gleich geirrt habe. Einer allein mit einer guten Nachricht ist ein Spinner. Man braucht zwei. Ich bräuchte Hafenbücher, Sichtweiten, irgendetwas Altes auf Papier. Nimm ein Stück mit. Es hält sich, wenn du es nicht streichelst.", "do": ["gib:eiskern:1", "set:eiskern_da", "quest:du_kern:1", "xp:60"], "a": [{"t": "In Alexandria gibt es noch Bücher.", "zu": ""}]},
	"wieder": {"t": "Langsam. Hörst du? Er hat gerade etwas gesagt.", "a": [
		{"t": "Neun Tage. Dann bricht er. Sie wissen es.", "wenn": ["eis_riss", "!solberg_ehrlich"], "zu": "neun"},
		{"t": "Karim nimmt alle auf. Und den Berg dazu.", "wenn": ["karim_eis", "solberg_ehrlich"], "zu": "hotel"},
		{"t": "Bringen Sie die Leute runter. Auf Boote, egal wohin.", "wenn": ["solberg_ehrlich", "eis_entschaerft"], "zu": "boote"},
		{"t": "Was sind das für Stangen auf dem Tisch?", "wenn": ["!eiskern_da"], "zu": "kern"},
		{"t": "Kann ich mich aufwärmen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "(Zuhören.)", "zu": ""}]},
	"ruhe": {"t": "Im Iglu ist es wärmer, als man denkt. Es sind minus zwei. Nimm den Rentierpelz, der mit dem Loch ist der beste.", "do": ["ruhe"], "a": [{"t": "Danke.", "zu": ""}]},
	"neun": {"t": "Acht, seit heute früh. … Ja. Ich weiß es seit drei Wochen. Das Wasser hier ist zu warm für ihn. Ob Faisal sprengt oder nicht, er zerbricht. Ich habe es keinem gesagt, weil ich dann auch sagen müsste, dass ich nicht weiß, wohin mit ihnen.", "do": ["set:solberg_ehrlich", "quest:du_eis:2", "xp:70"], "a": [
		{"t": "In Dubai steht ein Hotel mit zweihundert Betten.", "zu": "hotelfrage"},
		{"t": "Sagen Sie es ihnen. Heute.", "zu": "sagen"}]},
	"hotelfrage": {"t": "Und das machen die? Einfach die Tür auf? … Wenn das stimmt. Wenn das wirklich stimmt, dann könnten wir ihn am Stück hineinziehen, in den Hafen, unter das Haus. Er würde langsam schmelzen, statt auf einmal zu sterben. Frag sie. Frag sie bitte sofort.", "a": [{"t": "Ich frage den Concierge.", "zu": ""}]},
	"sagen": {"t": "Sie ruft sie zusammen, ans Feuer. Sie sagt es in zwei Sätzen. Eine Weile ist nur der Berg zu hören. Dann sagt eine alte Frau: »Kind, wir wohnen auf ihm. Wir hören das seit drei Wochen. Wir wollten nur wissen, wann du es uns sagst.«", "do": ["einmal:solberg_sagt:xp:60"], "a": [{"t": "(Holz nachlegen.)", "zu": ""}]},
	"hotel": {"t": "Alle. Und ihn auch. … Gib mir die Hand. Nein, die andere, die ist noch warm. Eine letzte Fahrt noch, Nummer sieben. Vier Seemeilen. Das schaffst du. LEINEN AUF! VORHÄNGE ABNEHMEN!", "a": [
		{"t": "Und Faisals Ladung?", "wenn": ["!eis_entschaerft"], "zu": "hotel_ladung"},
		{"t": "Leinen auf!", "wenn": ["eis_entschaerft"], "zu": "hotel2"}]},
	"hotel_ladung": {"t": "Richtig. Es wäre dumm, wenn wir ankommen und dann explodieren. Sprich mit Faisal oder mach das Ding unschädlich. Ich schmiere inzwischen die Winde.", "a": [{"t": "Bin gleich zurück.", "zu": ""}]},
	"hotel2": {"t": "Es dauert eine Nacht. Der Schlepper raucht, der Berg singt, und vorn am Bug steht Karim-7 mit einem Schild: WILLKOMMEN, HERR EISBERG. Im Morgengrau gleitet Nummer sieben unter das Hotel, auf den Zentimeter. Er knackt einmal, sehr tief. Dann ist er still. »Er ist da«, sagt Solberg und setzt sich in den Schnee.", "do": ["set:eis_hotel", "set:eis_fertig", "quest:du_eis:9", "tat:du_gletscher", "ruf:15", "xp:360"], "a": [{"t": "(Sich danebensetzen.)", "zu": ""}]},
	"boote": {"t": "Egal wohin. Ja. Das ist besser als hierbleiben. Es ist nur nicht viel besser.", "a": [
		{"t": "Besser als in acht Tagen.", "zu": "boote2"}, {"t": "Warten Sie noch.", "zu": ""}]},
	"boote2": {"t": "Hundertachtzig Leute steigen in alles, was schwimmt. Am achten Tag, kurz nach Mittag, geht ein Ton über das Wasser, so tief, dass die Fische springen. Dann sind es zwei Berge, dann zwanzig, dann ist es nur noch Meer, das ein bisschen heller aussieht. Alle sind da. Alle sehen zu.", "do": ["set:eis_gebrochen", "set:eis_fertig", "quest:du_eis:9", "tat:du_bruch", "ruf:3", "xp:200", "zeit:40"], "a": [{"t": "(Zusehen.)", "zu": ""}]},
	"danach": {"t": "Ich habe eine Sonde ins Glas gehalten. Reine Gewohnheit. Es sagt, es geht ihm gut.", "a": [
		{"t": "Was waren das für Stangen auf dem Tisch?", "wenn": ["!eiskern_da"], "zu": "kern"},
		{"t": "Kann ich mich ausruhen? (heilt vollständig)", "zu": "ruhe"}, {"t": "Prost, Nummer sieben.", "zu": ""}]},
	"leer": {"t": "Ich habe ihn zwei Jahre gezogen. Ich habe mit ihm geredet. Es hat vierzig Mal geknallt, ich habe mitgezählt. Hast du auch mitgezählt?", "a": [
		{"t": "Was waren das für Stangen auf dem Tisch?", "wenn": ["!eiskern_da"], "zu": "kern"}, {"t": "Ja.", "zu": ""}]}},
"faisal": {
	"erst": {"t": "Ah, jemand ohne Pelz! Endlich ein vernünftiger Mensch. Faisal. Ich verkaufe Eis in der Wüste. Lachen Sie ruhig, mein Bankberater hat auch gelacht. Dann ist seine Bank untergegangen. Dieser Berg gehört mir, hier ist die Quittung, morgen um acht macht es bumm.", "do": ["set:faisal_getroffen", "quest:du_eis:1"], "a": [
		{"t": "Auf dem Berg wohnen Leute.", "zu": "leute"},
		{"t": "Für wen ist das Wasser?", "zu": "wasser"},
		{"t": "Herzlichen Glückwunsch.", "zu": ""}]},
	"wasser": {"t": "Für alle! Zehn Jahre! Ein Becher für einen Zehntel Watt. Ich könnte zwei nehmen. Ich nehme einen Zehntel, weil mein Großvater vor diesem Hotel verdurstet ist, mit dem Rücken an der Scheibe. Ich bin Händler, kein Schuft. Man verwechselt das oft.", "a": [
		{"t": "Auf dem Berg wohnen Leute.", "zu": "leute"}, {"t": "Verstehe.", "zu": ""}]},
	"leute": {"t": "Das stand nicht in der Quittung! Da steht: ein Berg, Süßwasser, weiß. Ich habe ihnen Boote angeboten. Sie haben mir Suppe angeboten. Es war gute Suppe, was soll ich machen? Es ist warm hier, er schmilzt, jeden Tag verliere ich einen Monat Wasser ans Meer!", "a": [
		{"t": "In neun Tagen zerbricht er von selbst.", "wenn": ["eis_riss"], "zu": "neun"},
		{"t": "Der Berg passt unter das Hotel. Am Stück.", "wenn": ["karim_eis", "eis_riss"], "zu": "hotel"},
		{"t": "Sprengen Sie. Zehn Jahre Wasser sind zehn Jahre Wasser.", "zu": "spreng"},
		{"t": "Geben Sie mir einen Tag.", "zu": ""}]},
	"neun": {"t": "Von selbst? Und dann? Vierzig Stücke im warmen Wasser, ohne Netze, ohne Planen? Dann ist es kein Wasser mehr, dann ist es Meer! Dann habe ich das Meer gekauft! Finden Sie mir etwas Besseres als Sprengen, und ich küsse Sie auf beide Wangen. Bis morgen, acht Uhr.", "do": ["quest:du_eis:2"], "a": [
		{"t": "Entschärfen Sie wenigstens so lange die Ladung.", "probe": ["handeln", 40], "zu": "aus", "nein": "neun_nein"},
		{"t": "Ich finde etwas.", "zu": ""}]},
	"neun_nein": {"t": "Wenigstens! Mit wenigstens fängt jede Pleite an.", "a": [{"t": "Bis morgen, acht Uhr.", "zu": ""}]},
	"aus": {"t": "Gut. Gut! Ich ziehe den Zünder. Sehen Sie? Hier. In meine Tasche. Wenn meine Tasche explodiert, sind Sie schuld.", "do": ["set:eis_entschaerft", "xp:80"], "a": [{"t": "Setzen Sie sich vorsichtig.", "zu": ""}]},
	"hotel": {"t": "Unter das … am Stück? In den Hummerkeller? Aber dann schmilzt er ja langsam! Dann tropft er, sauber, jahrelang, genau dahin, wo die Leute sind! Das ist nicht zehn Jahre, das ist FÜNFZEHN! Warum sagt mir das keiner? Kommen Sie her!", "do": ["set:eis_entschaerft", "xp:120", "geld:80"], "a": [{"t": "(Auf beide Wangen geküsst werden.)", "zu": ""}]},
	"spreng": {"t": "Sie sagen das so leicht. Ich habe nachts geübt, es leicht zu sagen. … Um acht. Ich lasse vorher läuten. Dreimal. Wer bis dahin nicht in einem Boot sitzt … Es sind genug Boote. Fast genug.", "a": [
		{"t": "Läuten Sie.", "zu": "spreng2"}, {"t": "Warten Sie. Einen Tag.", "zu": ""}]},
	"spreng2": {"t": "Vierzigmal. Zwischen dem elften und dem zwölften Mal hört man jemanden rufen, dann ist er still oder zu weit weg. Mittags fahren die Netze aus. Faisal steht am Ufer und verteilt die ersten Becher selbst. Seinen eigenen hält er die ganze Zeit in der Hand und trinkt nicht.", "do": ["set:eis_gesprengt", "set:eis_fertig", "quest:du_eis:9", "tat:du_spreng", "ruf:2", "xp:130", "geld:120"], "a": [{"t": "(Auch nicht trinken.)", "zu": ""}]},
	"wieder": {"t": "Hören Sie das? Tropf. Tropf. Das bin ich. Das ist mein Geld.", "a": [
		{"t": "Reden wir über die Leute auf dem Berg.", "zu": "leute"},
		{"t": "(Mitzählen.)", "zu": ""}]},
	"danach": {"t": "Einen Becher? Geht auf mich. Zehntel Watt, ich lege es aus.", "a": [{"t": "Auf Ihren Großvater.", "zu": ""}]}},
"du_riss": {
	"erst": {"t": "Ein gelber Kasten auf drei Beinen, daneben läuft ein blauer Spalt durch das Eis, so breit wie eine Hand. Auf dem Schirm wandert eine Linie nach unten. Jemand hat mit Filzstift Tage daneben geschrieben und wieder weggewischt.", "a": [
		{"t": "Die Messreihe auslesen.", "probe": ["hacken", 42], "zu": "neun", "nein": "nein"},
		{"t": "Den Riss abschreiten und selbst rechnen.", "probe": ["kopf", 7], "zu": "neun", "nein": "nein"},
		{"t": "Das Ohr aufs Eis legen.", "wenn": ["min:auge:7"], "zu": "ohr"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Zahlen, die kleiner werden. Du weißt nicht, wovon. Aber es gefällt dir nicht.", "a": [{"t": "Anders versuchen.", "zu": "erst"}, {"t": "Lassen.", "zu": ""}]},
	"ohr": {"t": "Kälte, dann nichts, dann ganz unten etwas wie eine Tür, die sehr langsam aufgeht. Alle elf Sekunden. Gestern, sagen die Kratzer auf dem Gerät, waren es noch dreizehn.", "a": [{"t": "Hochrechnen.", "zu": "neun"}]},
	"neun": {"t": "Der Riss wächst jeden Tag ein bisschen schneller. Neun Tage, vielleicht acht. Dann ist Nummer sieben zwei Berge, und eine Stunde später ist er keiner mehr. Solberg weiß das. Die weggewischten Zahlen sind von ihr.", "do": ["set:eis_riss", "quest:du_eis:2", "xp:100"], "a": [{"t": "Darüber muss sie reden.", "zu": ""}]},
	"nochmal": {"t": "Die Linie ist wieder etwas tiefer.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"danach": {"t": "Der Kasten zeigt eine gerade Linie. Er hat nichts mehr zu messen und macht trotzdem weiter.", "a": [{"t": "Ausschalten.", "zu": ""}]}},
"du_ladung": {
	"erst": {"t": "Vier rote Rohre in einer Holzkiste, vier kleine Lampen. Ein Zettel: BITTE NICHT VOR ACHT UHR. F.", "a": [
		{"t": "Den Zünder ausbauen.", "probe": ["mechanik", 48], "zu": "weg", "nein": "nein"},
		{"t": "Die Zeitschaltung umprogrammieren: acht Uhr, in tausend Jahren.", "probe": ["hacken", 46], "zu": "weg", "nein": "nein"},
		{"t": "Finger weg.", "zu": ""}]},
	"nein": {"t": "Eine der Lampen blinkt jetzt anders. Du bist dir ziemlich sicher, dass das vorher nicht so war. Du trittst sehr langsam einen Schritt zurück.", "a": [{"t": "Noch einen.", "zu": ""}]},
	"weg": {"t": "Klick. Vier Lampen gehen aus. Irgendwo hinter dir atmen zwanzig Leute aus, von denen du nicht wusstest, dass sie zuschauen.", "do": ["set:eis_entschaerft", "xp:110"], "a": [{"t": "Verbeugen.", "zu": ""}]},
	"aus": {"t": "Vier Rohre, keine Lampen. Jemand hat angefangen, die Kiste als Hocker zu benutzen.", "a": [{"t": "Weitergehen.", "zu": ""}]},
	"leer": {"t": "Eine leere Holzkiste. Auf dem Zettel steht immer noch: BITTE NICHT VOR ACHT UHR.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"du_bohrkern": {
	"erst": {"t": "Vier Stangen aus Eis auf einem Gestell. In jeder, an derselben Stelle, ein schwarzer Strich, so dünn wie ein Haar. Darüber sechsunddreißig graue Ringe. Darüber zwölf weiße.", "a": [{"t": "Danach sollte man die Frau mit der Sonde fragen.", "zu": ""}]},
	"danach": {"t": "Es sind nur noch dreieinhalb Stangen. Am Ende der letzten ist ein Abdruck, ungefähr so groß wie dein Daumen.", "a": [{"t": "Unschuldig weitergehen.", "zu": ""}]}},
"du_kessel": {
	"erst": {"t": "Ein Kupferkessel, in den jemand Eis schaufelt. Unten tropft Wasser heraus, das zuletzt flüssig war, als es noch Mammuts gab.", "a": [
		{"t": "Einen Schluck probieren.", "zu": "schluck"}, {"t": "Weitergehen.", "zu": ""}]},
	"schluck": {"t": "Es schmeckt nach nichts. So sehr nach nichts, dass du kurz vergisst, wonach sonst alles schmeckt.", "do": ["einmal:kessel_schluck:heile"], "a": [{"t": "Noch einen.", "zu": ""}]},
	"danach": {"t": "Der Kessel ist kalt. Jemand hat einen Zettel darangehängt: »Umgezogen. Keller.«", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
