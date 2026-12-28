class_name Akt2 extends RefCounted
## Akt 2: drei Pruefungen in beliebiger Reihenfolge. Grossmutter am Brandenburger Tor, Kiel auf der Oberbaumbruecke, Ida unter der Reichstagskuppel.
## Merker: gm_vorbei (gm_freund, gm_kalt, gm_tot), kiel_vorbei (kiel_tot, kiel_ab, kiel_bleibt, kiel_macht), ida_vorbei (ida_frei, ida_schlaeft, ida_tot, ernte_tot)

const NAMEN := {"tor": ["Die Quadriga", "Brandenburger Tor"], "nest": ["Im Warmen", "Unter Großmutter"], "meuterei": ["Kiel", "Vesnas Stellvertreter"], "unter": ["Unter dem hintersten Beet", "Reichstagskuppel"], "wurzeln": ["Zwischen den Wurzeln", "Reichstagskuppel"]}
const SPRECHER := {"kiel": ["Kiel", "Vesnas Stellvertreter"], "ida": ["Ida", "Kuppelgärtnerin, 23"], "vesna": ["Vesna Stahl", "Chefin der Spreehaie"], "edda": ["Edda Falk", "Kuppelgärtnerin"]}
const QUESTS := {
	"tor": ["Großmutter", {
		1: "Der Spiegelkern steckt in einem Satelliten, und der Satellit steckt auf einer Krabbe, die älter ist als die meisten Berliner. Unter ihr liegen Eier, und der Kern hält sie warm. Man kann sie bekämpfen, weglocken, austricksen oder ihr etwas anderes Warmes geben.",
		9: "Der Spiegelkern gehört dir. Was er gekostet hat, weiß nur das Brandenburger Tor."}],
	"meuterei": ["Die Brücke brennt", {
		1: "Kiel, Vesnas Stellvertreter, hat dich an Haus Stille verkauft: vierzehn Batterien gegen eine saubere Lunge. Er lässt die Brücke hinter dir anzünden.",
		2: "Kiel ist geschlagen, aber die Brücke ist Asche. Vierzehn Leute mit leeren Batterien sehen dich an. Rede mit Vesna.",
		9: "Die Oberbaumbrücke gibt es nicht mehr. Die Leute schon."}],
	"unterlicht": ["Was unter den Lampen wächst", {
		1: "Nachts summt jemand unter Eddas hinterstem Beet. Die jungen Gärtner hören es, und Edda wechselt das Thema. Unter dem Hochbeet ist eine Klappe.",
		9: "Unter dem hintersten Beet ist es still."}]}
const START := {
	"vesna": [[["quest:meuterei:2"], "asche"]],
	"unter": [[["ida_getroffen"], "wieder"]], "tor": [[["quest:tor:1"], "wieder"]]}

## [Bedingungen, Satz bei offenem Himmel, Satz bei geschlossenem]
const NACHKLANG := [
	[["gm_freund"], "Am Brandenburger Tor schlüpfen zweihundert Krabben auf einmal. Jede trägt ein Stück Satellit. Sie laufen alle in dieselbe Richtung, und das ist zum ersten Mal in der Geschichte dieser Stadt kein schlechtes Zeichen.", "Am Brandenburger Tor schlüpfen zweihundert Krabben auf einmal. Jede trägt ein Stück Satellit. Sie laufen alle in dieselbe Richtung, und das ist zum ersten Mal in der Geschichte dieser Stadt kein schlechtes Zeichen."],
	[["gm_kalt", "!gm_tot"], "Unter der Quadriga sitzt eine alte Krabbe auf kalten Eiern. Sie sitzt da noch im nächsten Jahr. Niemand sagt es ihr.", "Unter der Quadriga sitzt eine alte Krabbe auf kalten Eiern. Sie sitzt da noch im nächsten Jahr. Niemand sagt es ihr."],
	[["gm_tot"], "Der Panzer am Brandenburger Tor ist leer. Kinder spielen Weltraum darin. Sie fragen nie, wem er gehört hat.", "Der Panzer am Brandenburger Tor ist leer. Kinder spielen Weltraum darin. Sie fragen nie, wem er gehört hat."],
	[["vierzehn_alex"], "Am Alex gibt es jetzt vierzehn Kojen mehr. Der Generator schafft es gerade so. Wenn nachts das Licht flackert, legt jeder kurz die Hand auf die eigene Brust, auch die ohne Batterie.", "Am Alex gibt es jetzt vierzehn Kojen mehr. Der Generator schafft es gerade so. Wenn nachts das Licht flackert, legt jeder kurz die Hand auf die eigene Brust, auch die ohne Batterie."],
	[["vierzehn_neu"], "Aus der Oberbaumbrücke ist ein Floß geworden. Vesna steht am Ruder und behauptet, das sei immer der Plan gewesen.", "Aus der Oberbaumbrücke ist ein Floß geworden. Vesna steht am Ruder und behauptet, das sei immer der Plan gewesen."],
	[["kiel_macht"], "Auf der Spree fährt jetzt eine Flotte mit einem einzigen Kapitän. Er hat ein rotes Auge und sehr viele Batterien. Von den vierzehn sind noch sechs dabei.", "Auf der Spree fährt jetzt eine Flotte mit einem einzigen Kapitän. Er hat ein rotes Auge und sehr viele Batterien. Von den vierzehn sind noch sechs dabei."],
	[["ida_frei"], "Ida sitzt jeden Abend auf dem Rand des hintersten Beets und hört zu. Manchmal lacht sie, ohne dass jemand etwas gesagt hat. Edda fragt nicht mehr, worüber. Sie setzt sich dazu.", "Ida sitzt jeden Abend auf dem Rand des hintersten Beets und hört zu. Manchmal lacht sie, ohne dass jemand etwas gesagt hat. Edda fragt nicht mehr, worüber. Sie setzt sich dazu."],
	[["ida_schlaeft"], "Unter dem hintersten Beet schläft jemand, und die Lampen darüber gehen jeden Abend eine Minute später aus. Edda nennt es Eingewöhnung.", "Unter dem hintersten Beet schläft jemand, und die Lampen darüber gehen jeden Abend eine Minute später aus. Edda nennt es Eingewöhnung."],
	[["ida_tot"], "Edda hat das hinterste Beet umgegraben und nichts gepflanzt. Wer fragt, bekommt ein Radieschen und keine Antwort.", "Edda hat das hinterste Beet umgegraben und nichts gepflanzt. Wer fragt, bekommt ein Radieschen und keine Antwort."],
	[["ernte_tot", "quest:mehl:9"], "Die Ernte der Kuppel ist verloren. Der Alex isst den ganzen Winter Wandas Brot, trocken, und zählt die Scheiben. Es reicht. Knapp.", "Die Ernte der Kuppel ist verloren. Der Alex isst den ganzen Winter Wandas Brot, trocken, und zählt die Scheiben. Es reicht. Knapp."],
	[["ernte_tot", "!quest:mehl:9"], "Die Ernte der Kuppel ist verloren, und Mehl hat auch keiner. Im Februar stehen vor der Nudelbar elf Namen auf einem Brett.", "Die Ernte der Kuppel ist verloren, und Mehl hat auch keiner. Im Februar stehen vor der Nudelbar elf Namen auf einem Brett."]]

const FRAGEN := {
"milo": {"an": {"danach": [{"t": "Was wohnt eigentlich am Brandenburger Tor?", "wenn": ["!gm_vorbei", "!gm_milo"], "zu": "oma"}], "erst": [{"t": "Was wohnt eigentlich am Brandenburger Tor?", "wenn": ["!gm_vorbei", "!gm_milo"], "zu": "oma"}]},
	"neu": {"oma": {"t": "Großmutter! Die ist so groß wie der Bus. Die hat einen Satelliten auf. Wenn man auf den schießt, schießt er zurück. Aber sie ist nicht böse, die friert bloß. Die sitzt da, weil es da warm ist. Und sie mag Fisch.", "do": ["set:gm_milo", "xp:20"], "a": [{"t": "Und wenn man ihr etwas anderes Warmes gibt?", "zu": "oma2"}, {"t": "Danke, Milo.", "zu": ""}]},
		"oma2": {"t": "Zum Beispiel vier Energiezellen, in eine Decke gewickelt? Das macht meine Tante mit meinem Bett. Dann denkt man die ganze Nacht, da ist jemand.", "do": ["set:gm_waerme"], "a": [{"t": "Du bist ziemlich klug.", "zu": ""}]}}},
"gaertner": {"an": {"erst": [{"t": "Du siehst müde aus.", "wenn": ["quest:kuppel:9", "!ida_vorbei", "!ida_gehoert"], "zu": "summen"}]},
	"neu": {"summen": {"t": "Hier schläft keiner von uns. Nachts summt es. Unter dem hintersten Beet. Edda sagt, das sind die Rohre. Aber Rohre summen nicht meinen Namen.", "do": ["set:ida_gehoert", "quest:unterlicht:1", "xp:20"], "a": [{"t": "Ich sehe nach.", "zu": ""}]}}},
"edda": {"an": {
	"danach": [{"t": "Unter deinem hintersten Beet summt jemand.", "wenn": ["ida_gehoert", "!ida_vorbei", "!ida_edda"], "zu": "ida"}, {"t": "Ida lebt. Sie sitzt oben an der Klappe.", "wenn": ["ida_frei", "!edda_ida"], "zu": "ida_gut"}, {"t": "Ida schläft jetzt. Richtig, meine ich.", "wenn": ["ida_schlaeft", "!edda_ida"], "zu": "ida_schlaf"}, {"t": "Edda. Ida ist tot.", "wenn": ["ida_tot", "!edda_ida"], "zu": "ida_weg"}, {"t": "Dr. Voss könnte mit deinen Lampen die Schwerkranken an Licht gewöhnen.", "wenn": ["ida_vorbei", "!ernte_tot", "!lampen_voss"], "zu": "lampen"}],
	"fertig": [{"t": "Und was summt da unter deinem hintersten Beet?", "wenn": ["!ida_vorbei", "!ida_edda"], "zu": "ida"}]},
	"neu": {
	"ida": {"t": "Die Rohre. … Nein. (Sie zieht die Handschuhe aus, Finger für Finger.) Meine Nichte. Ida hat im Winter drei Drohnen hereingelassen, weil sie ihr leidtaten. Seitdem bauen sie an ihr. Ich habe eine Klappe daraufgesetzt und oben Bohnen gesät. Und die Bohnen, Strippe. Die wachsen dreimal so schnell wie alle anderen.", "do": ["set:ida_edda", "set:ida_gehoert", "quest:unterlicht:1", "xp:60"], "a": [
		{"t": "Du hast sie da unten gelassen, weil die Bohnen wachsen?", "zu": "ida2"}, {"t": "Ich gehe hinunter.", "zu": ""}]},
	"ida2": {"t": "Ich habe sie da unten gelassen, weil sie mich gebeten hat. Dass die Bohnen wachsen, habe ich erst danach gemerkt. Und danach habe ich nicht mehr gefragt, ob sie wieder heraufwill. So. Jetzt weißt du, womit wir hier düngen.", "a": [{"t": "Was hält sie dort fest?", "zu": "ida3"}, {"t": "Ich gehe hinunter.", "zu": ""}]},
	"ida3": {"t": "Drei Lampen speisen das Nest. Schalt sie aus, und das Nest stirbt, und mit ihm die ganze Ernte. Man könnte sie auch umstimmen, auf Tageslicht, am Regler vorn. Ich traue mich nicht. Ich habe noch nie Tageslicht gesehen, das nicht geschätzt war.", "do": ["set:ida_lampen"], "a": [{"t": "Dann schätze ich mit.", "zu": ""}]},
	"ida_gut": {"t": "(Sie sagt nichts. Sie geht zur Klappe, setzt sich daneben auf den Boden, mitten in die Radieschen, und nach einer Weile legt sich von unten eine Hand auf ihre.) … Heute gieße ich nicht. Heute gießt mal jemand anderes.", "do": ["set:edda_ida", "xp:120", "gib:gewebe:4"], "a": [{"t": "(Die Gießkanne nehmen.)", "zu": ""}]},
	"ida_schlaf": {"t": "Sie schnarcht. Hast du das gehört? Sie hat schon als Kind geschnarcht. Ein Nest schnarcht nicht. … Danke. Ich bleibe heute Nacht hier unten bei ihr und lerne, wie Tageslicht aussieht.", "do": ["set:edda_ida", "xp:120", "gib:gewebe:4"], "a": [{"t": "Gute Nacht, Edda.", "zu": ""}]},
	"ida_weg": {"t": "Ich weiß. Die Bohnen haben aufgehört zu wachsen, alle im selben Moment. Ich stand davor. … Lass mich hier bitte weitermachen. Wenn ich jetzt die Schere hinlege, hebe ich sie nicht mehr auf.", "do": ["set:edda_ida", "xp:40"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"lampen": {"t": "An Licht gewöhnen. Wie Setzlinge. Jeden Tag eine Minute mehr, und wer die Blätter hängen lässt, kommt zurück in den Schatten. … Nimm die mittlere Reihe. Sag Linh, sie soll die Leute nicht gießen, wenn sie in der Sonne stehen.", "do": ["set:lampen_voss", "xp:120"], "a": [{"t": "Ich richte es aus.", "zu": ""}]}}},
"linh": {"an": {"wieder": [{"t": "Edda gibt dir ihre Lampen. Für die, die am schwersten husten.", "wenn": ["lampen_voss", "!lampen_da"], "zu": "lampen"}]},
	"neu": {"lampen": {"t": "Elf Betten, elf Lampen. Weißt du, was die da oben immer übersehen? Dass ein Himmel, der aufgeht, zuerst die umbringt, die am tiefsten liegen. Jetzt habe ich wenigstens einen Anfang. Eine Minute am Tag. Dann zwei.", "do": ["set:lampen_da", "xp:120"], "a": [{"t": "Und irgendwann ein ganzer Nachmittag.", "zu": ""}]}}},
"vesna": {"an": {"wieder": [{"t": "Wer ist der mit dem roten Auge, der mir dauernd nachsieht?", "wenn": ["!vesna_kiel", "!kiel_vorbei"], "zu": "kiel"}], "danach": [{"t": "Wer ist der mit dem roten Auge, der mir dauernd nachsieht?", "wenn": ["!vesna_kiel", "!kiel_vorbei"], "zu": "kiel"}], "freund": [{"t": "Wer ist der mit dem roten Auge, der mir dauernd nachsieht?", "wenn": ["!vesna_kiel", "!kiel_vorbei"], "zu": "kiel"}]}, "neu": {
	"kiel": {"t": "Kiel. Mein Zweiter. Kam mit einem Loch in der Brust und ohne Schuhe, und jetzt kann er alles, was ich kann, und rechnen kann er auch. Seit ein paar Tagen rechnet er zu viel. Wenn du die Brücke verlässt, geh nicht langsam.", "do": ["set:vesna_kiel", "xp:20"], "a": [{"t": "Danke für die Warnung.", "zu": ""}]},
	"asche": {"t": "Achtunddreißig Jahre hat meine Mutter an dieser Brücke gebaut. Aus Waggons, Türen und schlechter Laune. Jetzt schwimmt sie nach Spandau. … Ich habe vierzehn Leute auf einem Ponton und Strom bis Donnerstag. Sag was Kluges, Strippe. Oder sag gar nichts und bleib kurz stehen.", "a": [
		{"t": "Kommt an den Alex. Ich rede mit Hatice.", "wenn": ["!hatice_tot", "!zorn:alex"], "zu": "asche_alex"},
		{"t": "Kommt an den Alex. Da ist jetzt Platz.", "wenn": ["hatice_tot"], "zu": "asche_alex"},
		{"t": "Aus Pontons kann man auch ein Schiff bauen. (8 Draht)", "wenn": ["hat:draht:8"], "zu": "asche_floss", "do": ["nimm:draht:8"]},
		{"t": "Hast du mich auch verkauft, Vesna?", "wenn": ["!vesna_verkauft"], "zu": "asche_wahr"},
		{"t": "Ihr schafft das schon.", "zu": "asche_allein"}]},
	"asche_wahr": {"t": "Ja. Am ersten Tag, für vierzehn Batterien, neu, in Folie. Dann hast du hier gestanden und Watt gezählt wie jemand, der noch nie bezahlt hat, und ich habe dem Weißen gesagt, das Geschäft ist geplatzt. Kiel fand, ein Geschäft platzt nicht. Er wusste von mir, wie man es macht. Das ist das Dumme an guten Schülern.", "do": ["set:vesna_verkauft", "xp:60"], "a": [{"t": "Reden wir über Donnerstag.", "zu": "asche"}]},
	"asche_alex": {"t": "An den Alex. Zu Bolle und seiner Stange. Vor drei Wochen haben wir denen noch die Kabel vom Generator geschnitten. … Gut. Ich gehe vorneweg. Wenn einer wirft, dann auf mich.", "do": ["set:vierzehn_alex", "set:vesna_freund", "quest:meuterei:9", "xp:180"], "a": [{"t": "Bolle wirft nicht. Bolle verfehlt.", "zu": ""}]},
	"asche_floss": {"t": "Ein Schiff. Mit Kunstherzen als Batterien, falls der Motor schlappmacht. (Sie lacht, zum ersten Mal, und es klingt wie ein kaputter Anlasser.) Gib den Draht her. Wenn wir je irgendwo ankommen, benennen wir die Toilette nach dir.", "do": ["set:vierzehn_neu", "set:vesna_freund", "quest:meuterei:9", "xp:180"], "a": [{"t": "Es ist mir eine Ehre.", "zu": ""}]},
	"asche_allein": {"t": "Klar. Schaffen wir. Schafft man ja immer, bis zu dem Tag, an dem nicht. Mach's gut, Strippe.", "do": ["quest:meuterei:9", "xp:40"], "a": [{"t": "(Ablegen.)", "zu": ""}]}}}}

const D := {
"tor": {
	"erst": {"t": "Vier Pferde, eine Frau und kein Wagen mehr. Zwischen den Hufen glänzt etwas, das nicht aus Kupfer ist: ein Spiegelkern, faustgroß, in einem abgestürzten Satelliten. Du streckst die Hand aus. Der Satellit atmet aus.", "do": ["set:gm_gesehen"], "a": [
		{"t": "Sehr langsam die Hand zurückziehen und genauer hinsehen.", "zu": "schau"}, {"t": "Zugreifen!", "zu": "wach"}, {"t": "Rückwärts gehen.", "zu": ""}]},
	"wieder": {"t": "Sie sitzt noch da, die Beine untergeschlagen, groß wie ein Bus. Der Spiegel auf ihrem Rücken dreht sich ganz langsam mit dir mit.", "a": [
		{"t": "Sie angreifen.", "zu": "warnung"},
		{"t": "Die Bolzen der Quadriga lösen.", "probe": ["mechanik", 42], "zu": "sturz", "nein": "bolzen"},
		{"t": "Die Halteseile der Quadriga kappen.", "wenn": ["hat:kabelschere:1"], "zu": "sturz"},
		{"t": "Von hinten herankriechen und den Kern herausdrehen.", "probe": ["schleichen", 42], "zu": "klau", "nein": "wach"},
		{"t": "Eine Spur aus Fisch legen. (3 Stück)", "wenn": ["hat:fisch:3"], "zu": "fisch", "do": ["nimm:fisch:3"]},
		{"t": "Vier Energiezellen in eine Decke wickeln und tauschen.", "wenn": ["hat:zelle:4"], "zu": "tausch", "do": ["nimm:zelle:4"]},
		{"t": "Warten, bis sie zum Fressen geht. (10 Stunden)", "zu": "warten"},
		{"t": "Später.", "zu": ""}]},
	"schau": {"t": "Es ist ein Panzer. Darunter sitzt eine Krabbe, so alt, dass auf ihr andere Krabben wohnen. Und unter ihrem Bauch glimmt es warm und orange. Eier, zweihundert vielleicht. Der Kern hält sie warm. Er ist die letzte Heizung der Stadt, die nie jemand abgestellt hat.", "do": ["set:gm_eier", "quest:tor:1", "xp:40"], "a": [{"t": "(Einen Schritt zurücktreten.)", "zu": "wieder"}]},
	"bolzen": {"t": "Die Bolzen sind festgerostet, seit bevor es dich gab. Einer quietscht. Der Spiegel bleibt stehen. Dann dreht er sich weiter.", "a": [{"t": "Etwas anderes versuchen.", "zu": "wieder"}]},
	"warnung": {"t": "Sie hat dir nichts getan. Sie sitzt nur. Und was auf ihren Spiegel trifft, kommt zurück. An den Beinen ist sie verwundbar, wie jeder, der lange gesessen hat.", "do": ["set:gm_eier", "quest:tor:1"], "a": [{"t": "Trotzdem.", "zu": "", "do": ["kampf:grossmutter"]}, {"t": "Nein. Anders.", "zu": "wieder"}]},
	"wach": {"t": "Acht Beine strecken sich, eins nach dem anderen, und du bist auf einmal sehr klein. Sie macht kein Geräusch. Das übernimmt das Brandenburger Tor.", "do": ["set:gm_eier", "quest:tor:1"], "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:grossmutter"]}, {"t": "Rennen!", "probe": ["flink", 6], "zu": "weg", "nein": "wach2"}]},
	"wach2": {"t": "Du bist schnell. Sie hat mehr Beine.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:grossmutter"]}]},
	"weg": {"t": "Du liegst hinter einem kupfernen Pferd und hältst den Atem an. Sie tastet über den Stein, findet deinen Fußabdruck und deckt ihn zu, als könnte er sich erkälten. Dann setzt sie sich wieder.", "a": [{"t": "(Ausatmen.)", "zu": ""}]},
	"sturz": {"t": "Zweihundert Jahre hat sie da oben gestanden. Jetzt fällt sie: vier Pferde, eine Göttin und sechs Tonnen Kupfer. Als der Staub sich legt, bewegt sich unter den Pferden noch ein Bein. Es schiebt die Eier zusammen. Dann bewegt es sich nicht mehr.", "do": ["set:gm_tot", "set:gm_kalt", "set:gm_vorbei", "set:quadriga_liegt", "gib:spiegelkern:1", "quest:tor:9", "xp:180", "wunde:bein"], "a": [{"t": "(Den Kern nehmen.)", "zu": "eier"}]},
	"klau": {"t": "Drei Umdrehungen, vier, fünf. Der Kern liegt warm in deiner Hand. Sie hat nichts gemerkt. Erst als du am Boot bist, hörst du sie. Es ist kein Schrei. Es klingt, als würde jemand in einer leeren Wohnung Schubladen aufziehen.", "do": ["set:gm_kalt", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:160"], "a": [{"t": "(Nicht umdrehen.)", "zu": ""}, {"t": "Umkehren und die Energiezellen hinlegen. (4 Zellen)", "wenn": ["hat:zelle:4"], "zu": "reue", "do": ["nimm:zelle:4"]}]},
	"fisch": {"t": "Sie riecht ihn, bevor du fertig bist. Ein Bein, noch eins, und dann geht sie an dir vorbei, so vorsichtig, wie nur sehr große Tiere gehen. Du hast ungefähr so lange, wie drei Fische reichen.", "a": [
		{"t": "Den Kern nehmen und verschwinden.", "zu": "klau"}, {"t": "Den Kern nehmen und Energiezellen dalassen. (4 Zellen)", "wenn": ["hat:zelle:4"], "zu": "tausch", "do": ["nimm:zelle:4"]}, {"t": "Alles lassen, wie es ist.", "zu": ""}]},
	"warten": {"t": "Es wird dunkel, dann dunkler. Kurz vor Morgen steht sie auf, legt drei Beine über die Eier, als wollte sie sagen: Ich bin gleich wieder da. Dann lässt sie sich ins Wasser.", "do": ["zeit:10"], "a": [
		{"t": "Den Kern nehmen und verschwinden.", "zu": "klau"}, {"t": "Den Kern nehmen und Energiezellen dalassen. (4 Zellen)", "wenn": ["hat:zelle:4"], "zu": "tausch", "do": ["nimm:zelle:4"]}, {"t": "Alles lassen, wie es ist.", "zu": ""}]},
	"tausch": {"t": "Du legst das warme Bündel zwischen die Eier und drehst den Kern heraus. Ein Fühler kommt aus dem Dunkeln, tastet das Bündel ab, dann deine Hand, dann wieder das Bündel. Sie zieht die Decke zurecht. Du hast den Eindruck, dass dir gerade verziehen wurde, und zwar für alles.", "do": ["set:gm_freund", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:260"], "a": [{"t": "(Sehr leise gehen.)", "zu": ""}]},
	"reue": {"t": "Sie steht über den Eiern und zittert. Du legst das Bündel hin und gehst rückwärts, die Hände offen. Sie sieht dich an, mit allen Augen, die sie noch hat. Dann setzt sie sich. Manchmal bekommt man eine zweite Gelegenheit, und sie riecht nach Fisch.", "do": ["los:gm_kalt", "set:gm_freund", "xp:160"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"knie": {"t": "Die Beine geben nach. Der Spiegel kippt zur Seite, und darunter liegt sie, sehr alt und erstaunlich weich. Mit dem letzten gesunden Bein schiebt sie die Eier hinter sich. Der Kern liegt frei.", "a": [
		{"t": "Den Kern nehmen. Den Rest überlässt du der Kälte.", "zu": "knie_kalt"}, {"t": "Den Kern nehmen und Energiezellen dalassen. (4 Zellen)", "wenn": ["hat:zelle:4"], "zu": "tausch", "do": ["nimm:zelle:4"]}, {"t": "Es zu Ende bringen.", "zu": "knie_tot"}]},
	"knie_kalt": {"t": "Du drehst ihn heraus. Das Orange unter ihr wird rot, dann braun, dann ist es nur noch dunkel. Sie rückt näher an die Eier heran, als könnte das reichen.", "do": ["set:gm_kalt", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:240", "gib:keramik:4"], "a": [{"t": "(Gehen.)", "zu": ""}]},
	"knie_tot": {"t": "Es geht schnell. Danach ist das Brandenburger Tor nur noch ein Tor.", "do": ["set:gm_tot", "set:gm_kalt", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:300", "gib:keramik:6", "gib:schaltung:4"], "a": [{"t": "(Den Kern nehmen.)", "zu": "eier"}]},
	"eier": {"t": "Zweihundert Eier. Sie glimmen noch, aber jedes ein bisschen weniger als eben.", "a": [{"t": "Vier Energiezellen dazwischenlegen.", "wenn": ["hat:zelle:4"], "zu": "waisen", "do": ["nimm:zelle:4"]}, {"t": "(Weggehen.)", "zu": ""}]},
	"waisen": {"t": "Das Glimmen kommt zurück. Irgendwann werden sie schlüpfen und fragen, wo sie ist. Zum Glück fragen Krabben auf Krabbenart, und die versteht keiner.", "do": ["los:gm_kalt", "set:gm_waisen", "xp:100"], "a": [{"t": "(Weggehen.)", "zu": ""}]}},
"nest": {
	"erst": {"t": "Es ist dunkel und warm, und es riecht nach Fisch und Kupfer. Etwas Schweres hat sich über dich gelegt, ganz vorsichtig. Neben deinem Gesicht glimmt ein Ei. Dann noch eins. Du begreifst es erst nach einer Weile: Sie hat dich nicht verschont. Sie hat dich dazugezählt.", "do": ["set:gm_nest", "set:gm_eier", "xp:120", "heile"], "a": [
		{"t": "Liegen bleiben. Nur einen Moment. (6 Stunden)", "zu": "liegen"}, {"t": "Der Kern ist in Reichweite. Ihn nehmen.", "zu": "kern"}, {"t": "Hinauskriechen.", "zu": "raus"}]},
	"liegen": {"t": "Seit dem Absturz hast du nicht so geschlafen. Du träumst von Tiefhall, aber die Wolken an der Decke bewegen sich. Als du aufwachst, ist eins ihrer Beine um dich gelegt, so wie man einen Arm um jemanden legt.", "do": ["zeit:6", "einmal:gm_traum:xp:80"], "a": [{"t": "Den Kern nehmen.", "zu": "kern"}, {"t": "Hinauskriechen, ohne etwas mitzunehmen.", "zu": "raus"}]},
	"kern": {"t": "Du drehst ihn heraus, während sie über dir atmet. Sie hält ganz still. Mütter halten still, wenn Kinder an etwas ziehen.", "a": [
		{"t": "Energiezellen in die Decke wickeln und dalassen. (4 Zellen)", "wenn": ["hat:zelle:4"], "zu": "gut", "do": ["nimm:zelle:4"]}, {"t": "Den Kern behalten und gehen.", "zu": "kalt"}, {"t": "Ihn wieder einsetzen.", "zu": "raus"}]},
	"gut": {"t": "Es wird warm, eine andere Wärme, aber sie nimmt sie an. Als du unter ihr hervorkriechst, tastet sie kurz nach dir und lässt dich dann los. Große Kinder gehen eben irgendwann.", "do": ["set:gm_freund", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:200"], "a": [{"t": "(Hinausgehen.)", "zu": ""}]},
	"kalt": {"t": "Sie lässt dich gehen. Hinter dir wird es dunkel. Du hörst, wie sie zählt, auf ihre Art, ein Klopfen für jedes Ei. Beim letzten klopft sie zweimal.", "do": ["set:gm_kalt", "set:gm_vorbei", "gib:spiegelkern:1", "quest:tor:9", "xp:120"], "a": [{"t": "(Hinausgehen.)", "zu": ""}]},
	"raus": {"t": "Draußen ist es kälter als vorher. Das liegt nicht am Wetter.", "do": ["quest:tor:1"], "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
"meuterei": {
	"erst": {"wer": "kiel", "bild": "kiel", "t": "Die Strippe geht nirgendwohin. Leute! Haus Stille zahlt vierzehn Batterien, neu, in Folie, für eine einzige saubere Lunge. Vesna hat das Geschäft gemacht. Dann hat sie es sich anders überlegt. Aus Gefühl. Ich habe vierzehn Kameraden und kein Gefühl. Macht die Brücke hinter ihr zu.", "do": ["quest:meuterei:1", "set:weiss_hausstille"], "a": [{"t": "(Es riecht nach Benzin.)", "zu": "brand"}]},
	"brand": {"wer": "erz", "bild": "-", "t": "Jemand wirft eine Laterne. Die Waggons brennen, als hätten sie seit achtundvierzig Jahren darauf gewartet. Auf der einen Seite steht Kiel mit vier Leuten, auf der anderen das Feuer, und dazwischen du.", "a": [{"t": "(Sich umsehen.)", "zu": "lage"}]},
	"lage": {"wer": "kiel", "bild": "kiel", "t": "Hände her, wo ich sie sehe. Der Weiße mag seine Ware unbeschädigt.", "a": [
		{"t": "Vesna! Wir zwei gegen ihn!", "wenn": ["!vesna_tot"], "zu": "vesna"},
		{"t": "(Allein kämpfen.)", "zu": "", "do": ["kampf:kiel"]},
		{"t": "Vierzehn Batterien. Und welche davon ist deine, Kiel?", "probe": ["reden", 46], "zu": "herz", "nein": "lacht"},
		{"t": "Das Kabel vom Alex liegt morgen hier. Strom für alle. Vesna hat mein Wort, und ihr habt es auch.", "wenn": ["vesna_freund", "!zorn:alex", "!hatice_tot"], "zu": "kabel"},
		{"t": "(Sein Herz läuft über Funk. Es anhalten.)", "probe": ["hacken", 46], "zu": "stopp", "nein": "piept"},
		{"t": "Ich komme mit. (Und im richtigen Moment ins Boot.)", "probe": ["schleichen", 42], "zu": "boot", "nein": "gefasst"},
		{"t": "Liefere mich aus. Aber lass die anderen in Ruhe.", "zu": "liefern"},
		{"t": "(Ins Wasser springen.)", "zu": "sprung"}]},
	"vesna": {"wer": "vesna", "bild": "vesna", "t": "Zwei? Du kannst nicht zählen, Strippe. Ich zähle für drei. Kiel! Als du zu mir kamst, hattest du ein Loch in der Brust und keine Schuhe. Die Schuhe will ich zurück.", "do": ["set:kiel_vesna"], "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:kiel"]}]},
	"lacht": {"wer": "kiel", "bild": "kiel", "t": "Meine? Meine ist die, die noch schlägt. Genug geredet.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:kiel"]}, {"t": "Warte.", "zu": "lage"}]},
	"piept": {"wer": "erz", "bild": "-", "t": "Verschlüsselt. Er hört das Piepen in der eigenen Brust und legt langsam den Kopf schief.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:kiel"]}]},
	"gefasst": {"wer": "kiel", "bild": "kiel", "t": "Das Boot ist da drüben, ja. Ich habe auch Augen. Eins davon ist sogar neu.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:kiel"]}, {"t": "(Ins Wasser springen.)", "zu": "sprung"}]},
	"herz": {"wer": "kiel", "bild": "kiel", "t": "… Woher weißt du das? Zwei Tage noch. Meins hält noch zwei Tage. Ich habe es keinem gesagt. Die anderen haben elf, zwölf, manche einen Monat. Wenn ich es sage, geben sie mir ihren Strom, die Idioten. Jeder ein bisschen. Und dann sterben wir alle an einem Dienstag.", "a": [
		{"t": "Dann sagst du es ihnen jetzt.", "zu": "herz2"}, {"t": "Du wolltest nicht herrschen. Du hattest Angst.", "zu": "herz2"}]},
	"herz2": {"wer": "erz", "bild": "-", "t": "Er sagt es. Leise, gegen das Feuer. Einen Augenblick lang ist nur das Brennen zu hören. Dann kommt eine Frau mit einer Flosse auf dem Helm, zieht ein Kabel aus ihrer eigenen Brust und hält es ihm hin. Dann der Nächste. Sie löschen die Brücke nicht. Aber sie gehen alle gemeinsam herunter.", "do": ["set:kiel_bleibt", "set:kiel_vorbei", "set:vesna_freund", "quest:meuterei:2", "xp:300"], "a": [{"t": "(Mit hinuntergehen.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"kabel": {"wer": "kiel", "bild": "kiel", "t": "Strom vom Alex. Für uns. Und das glaubst du ihr, Vesna? … (Er sieht sie an, dann die Leute, dann das Feuer.) Ihr glaubt das alle. Dann bin ich hier der Dumme. Schön. Dann bin ich eben der Dumme mit einem Kabel. Sagt nachher keiner, ich hätte nicht gefragt.", "do": ["set:kiel_bleibt", "set:kiel_vorbei", "quest:meuterei:2", "xp:260"], "a": [{"t": "(Von der Brücke gehen, bevor sie fällt.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"stopp": {"wer": "erz", "bild": "-", "t": "Ein Klick, den nur ihr zwei hört. Kiel fasst sich an die Brust, erstaunt, wie jemand, der seinen Schlüssel nicht findet. Er geht auf die Knie. Die anderen treten zurück. Du hast den Finger noch auf dem Knopf.", "a": [
		{"t": "Loslassen. »Beim nächsten Mal nicht mehr.«", "zu": "stopp_an"}, {"t": "Den Finger liegen lassen.", "zu": "stopp_aus"}]},
	"stopp_an": {"wer": "erz", "bild": "-", "t": "Klick. Er atmet ein, als wäre es das erste Mal. Dann sieht er dich an, und du verstehst, dass er sich diesen Blick merken wird. Er springt über das Geländer, und zwei gehen mit. Die anderen bleiben bei Vesna.", "do": ["set:kiel_ab", "set:kiel_vorbei", "quest:meuterei:2", "xp:260"], "a": [{"t": "(Von der Brücke gehen, bevor sie fällt.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"stopp_aus": {"wer": "erz", "bild": "-", "t": "Es dauert vierzig Sekunden. Niemand sagt etwas. Vesna nimmt die Mütze ab. Du bist vom Himmel gefallen und kannst Herzen ausschalten. Ab heute wird man dir überall sehr höflich antworten.", "do": ["set:kiel_tot", "set:kiel_herzlos", "set:kiel_vorbei", "quest:meuterei:2", "xp:260"], "a": [{"t": "(Den Finger vom Knopf nehmen.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"boot": {"wer": "erz", "bild": "-", "t": "Du gehst zwischen ihnen her, brav, die Hände offen. Am dritten Pfeiler ist ein Geländer zu wenig. Als sie es merken, bist du schon auf dem Wasser, und hinter dir fällt die Brücke in sich zusammen. Du hörst Vesna schreien. Es klingt nicht nach Angst. Es klingt nach Kiels Namen.", "do": ["set:kiel_macht", "set:kiel_vorbei", "quest:meuterei:9", "xp:180"], "a": [{"t": "(Nicht umdrehen.)", "zu": "", "do": ["akt:2:kiel_flucht"]}]},
	"sprung": {"wer": "erz", "bild": "-", "t": "Das Wasser ist kalt und voller Funken. Unten ist es still. Als du auftauchst, brennt über dir alles, und eine Kiste mit deinen Sachen treibt davon. Kiel steht am Rand und sieht dir nach. Jetzt gehört ihm alles, was noch brennt.", "do": ["schaden:12", "set:kiel_macht", "set:kiel_vorbei", "quest:meuterei:9", "xp:60"], "a": [{"t": "(Schwimmen.)", "zu": "", "do": ["akt:2:kiel_sprung"]}]},
	"liefern": {"wer": "kiel", "bild": "kiel", "t": "Einfach so? Keine Rede, kein Trick? … Ihr da oben seid komisch. Gut. Die Brücke ist hin, aber die Leute bleiben ganz. Darauf hast du mein Wort, und das ist mehr, als der Weiße von mir hat.", "do": ["set:kiel_geliefert", "set:kiel_vorbei", "quest:meuterei:2", "xp:120"], "a": [{"t": "(Mitgehen.)", "zu": "", "do": ["akt:2:kiel_geliefert"]}]},
	"knie": {"wer": "kiel", "bild": "kiel", "t": "Na los. Zwei Tage hatte ich noch. Du nimmst mir nicht viel weg.", "a": [
		{"t": "Zwei Tage?", "zu": "herz"}, {"t": "Verschwinde. Und nimm keinen mit.", "zu": "knie_weg"}, {"t": "Vesna, er gehört dir.", "wenn": ["!vesna_tot"], "zu": "knie_vesna"}, {"t": "(Zustechen.)", "zu": "knie_tot"}]},
	"knie_weg": {"wer": "erz", "bild": "-", "t": "Er geht. Ohne Jacke, ohne Axt, eine Hand auf der Brust, als trüge er dort etwas Zerbrechliches. Niemand geht mit.", "do": ["set:kiel_ab", "set:kiel_vorbei", "quest:meuterei:2", "xp:220"], "a": [{"t": "(Von der Brücke gehen, bevor sie fällt.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"knie_vesna": {"wer": "vesna", "bild": "vesna", "t": "Mir. … (Sie hebt die Axt, und dann schlägt sie sie neben ihm in die Planke.) Zieh die Schuhe aus. Die Schuhe, habe ich gesagt. Und dann hilfst du mir, Alma vom zweiten Waggon zu holen, die kann nicht schwimmen. Los! Danach bringe ich dich um. Oder am Sonntag.", "do": ["set:kiel_bleibt", "set:vesna_freund", "set:kiel_vorbei", "quest:meuterei:2", "xp:260"], "a": [{"t": "(Mit anpacken.)", "zu": "", "do": ["akt:2:kiel_ende"]}]},
	"knie_tot": {"wer": "erz", "bild": "-", "t": "Er sieht dabei nicht dich an, sondern seine Leute. Einen nach dem anderen, als würde er durchzählen.", "do": ["set:kiel_tot", "set:kiel_vorbei", "quest:meuterei:2", "xp:260"], "a": [{"t": "(Von der Brücke gehen, bevor sie fällt.)", "zu": "", "do": ["akt:2:kiel_ende"]}]}},
"unter": {
	"erst": {"t": "Unter dem hintersten Hochbeet ist eine Klappe, und auf der Klappe wachsen Bohnen. Als du sie aufziehst, kommt warme Luft heraus und violettes Licht. Jemand summt, mit geschlossenem Mund. Drei Drohnen hocken auf der Treppe wie Katzen. Sie sehen nicht dich an. Sie sehen sie an.", "do": ["set:ida_gehoert", "quest:unterlicht:1"], "a": [
		{"t": "Hinuntersteigen.", "zu": "ida1"}, {"t": "Die Klappe leise wieder schließen.", "zu": ""}]},
	"wieder": {"wer": "ida", "bild": "ida", "t": "Du bist wieder da. Ich habe es im Boden gehört. Du trittst mit dem linken Fuß lauter auf als mit dem rechten.", "a": [
		{"t": "Was wird aus dir, wenn du aufblühst?", "wenn": ["!ida_bluete"], "zu": "bluete"},
		{"t": "Darf ich mich neben dich setzen? (8 Stunden)", "zu": "sitzen"},
		{"t": "Du bist nicht das Nest, Ida. Du bist die, die ihnen die Tür aufgemacht hat.", "probe": ["reden", 46], "zu": "tuer", "nein": "tuer_nein"},
		{"t": "(Vorn am Regler die Lampen auf Tageslicht umstimmen.)", "wenn": ["ida_lampen"], "probe": ["hacken", 40], "zu": "stimmen", "nein": "stimmen_nein"},
		{"t": "(Warten, bis sie schläft, und die Hauptwurzel durchschneiden.)", "probe": ["schleichen", 42], "zu": "schnitt", "nein": "schnitt_nein"},
		{"t": "(Die Lampen zerschlagen. Mit Gewalt.)", "zu": "warnung"},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"ida1": {"wer": "ida", "bild": "ida", "t": "Nicht so laut treten, bitte. Ich höre dich im Boden. Ich höre alle. Den Alten auf dem Berg. Die Acht, die neben ihm singen. Die Leute im Krankenhaus, die nicht mehr aufstehen. Nur dich höre ich nicht. Du bist der erste stille Mensch, seit das hier angefangen hat. Das ist … schön.", "do": ["set:ida_getroffen", "set:weiss_acht", "xp:60"], "a": [
		{"t": "Was ist mit dir passiert?", "zu": "ida2"}, {"t": "Acht? Was für acht?", "zu": "acht"}]},
	"acht": {"wer": "ida", "bild": "ida", "t": "Hinter dem Turm. Er sagt allen, sie sind begraben. Sie sind nicht begraben. Sie sagen den ganzen Tag denselben Satz. Wir halten. Wir halten. Wir halten. Ich glaube, sie wissen nicht mehr, was.", "a": [{"t": "Und was ist mit dir passiert?", "zu": "ida2"}]},
	"ida2": {"wer": "ida", "bild": "ida", "t": "Im Winter saßen drei Drohnen vor der Scheibe. Die hatten Hunger, das sieht man, wenn man mit Pflanzen aufgewachsen ist. Ich habe sie ans Licht gelassen. Und sie haben sich bedankt. Sie haben mir einen Stuhl gebaut, dann eine Lehne, dann Blätter. Irgendwann war ich nicht mehr auf dem Stuhl. Ich war der Stuhl.", "a": [{"t": "Willst du hier heraus?", "zu": "bluete"}]},
	"bluete": {"wer": "ida", "bild": "ida", "t": "In zwei Nächten gehe ich auf. Dann kommen sie alle, der ganze Schwarm, weil es hier so warm ist, und die Kuppel ist aus Glas. Ich habe Tante Edda nichts davon gesagt. Sie freut sich doch so über die Bohnen.", "do": ["set:ida_bluete", "set:ida_lampen", "xp:60"], "a": [{"t": "(Überlegen.)", "zu": "wieder"}]},
	"sitzen": {"wer": "erz", "bild": "-", "t": "Ihr sitzt nebeneinander, und keiner sagt etwas. Silberne Fäden treiben durch das Licht. Du könntest die Maske aufsetzen. Du tust es nicht. Nach vielen Stunden legt sie den Kopf an deine Schulter, und eine Drohne steigt von der Treppe herunter und geht. Dann die zweite.", "do": ["zeit:8", "rausch:15"], "a": [{"t": "(Sitzen bleiben, bis auch die dritte geht.)", "zu": "frei"}]},
	"tuer": {"wer": "ida", "bild": "ida", "t": "Die, die … ja. Das war ich. Ich habe die Tür aufgemacht. Dann kann ich sie auch wieder … (Sie macht mit der Hand eine kleine Bewegung, so wie man Tauben verscheucht.) Geht nach Hause. Geht schon. Ich bin nicht böse.", "a": [{"t": "(Ihr aufhelfen.)", "zu": "frei"}]},
	"tuer_nein": {"wer": "ida", "bild": "ida", "t": "Das hast du nett gesagt. Aber du glaubst es selber nicht ganz. Ich höre so etwas.", "a": [{"t": "Dann versuche ich es anders.", "zu": "wieder"}]},
	"frei": {"wer": "erz", "bild": "-", "t": "Die Blätter fallen von ihr ab, eins nach dem anderen, und jedes klingt wie Blech. Darunter ist sie dünn und friert. Sie geht drei Stufen hinauf, bleibt stehen und hält das Gesicht in das Licht der gewöhnlichen Lampe über der Klappe. »Ach«, sagt sie. »Gelb.«", "do": ["set:ida_frei", "set:ida_vorbei", "quest:unterlicht:9", "xp:280"], "a": [{"t": "Edda sollte das sehen.", "zu": ""}]},
	"stimmen": {"wer": "erz", "bild": "-", "t": "Violett wird Blau, Blau wird Weiß, und Weiß wird zu etwas, das man in Büchern Nachmittag nennt. Die Drohnen klappen die Ringe ein. Die Blätter senken sich. Ida gähnt, so wie Kinder gähnen, mit dem ganzen Gesicht, und schläft ein. Oben klettern die Bohnen weiter, nur langsamer, wie Bohnen eben.", "do": ["set:ida_schlaeft", "set:ida_vorbei", "quest:unterlicht:9", "xp:280"], "a": [{"t": "(Die Klappe offen lassen.)", "zu": ""}]},
	"stimmen_nein": {"wer": "erz", "bild": "-", "t": "Die Lampen flackern grün, und unten schreit jemand, kurz und erschrocken. Du stellst alles zurück. Tageslicht ist komplizierter, als du dachtest.", "a": [{"t": "Dann anders.", "zu": "wieder"}]},
	"schnitt": {"wer": "erz", "bild": "-", "t": "Ein Schnitt, daumendick, silberner Saft. Das Summen hört mitten im Ton auf. Die Drohnen fallen von der Treppe, alle drei zugleich. Das Nest ist tot, die Ernte ist gerettet, die Kuppel steht. Ida sitzt auf ihrem Stuhl und sieht aus, als wäre ihr nur gerade ein Wort nicht eingefallen.", "do": ["set:ida_tot", "set:ida_vorbei", "quest:unterlicht:9", "xp:160"], "a": [{"t": "(Ihr die Augen schließen.)", "zu": ""}]},
	"schnitt_nein": {"wer": "ida", "bild": "ida", "t": "Du atmest anders, wenn du etwas Schlimmes vorhast. Hast du das gewusst?", "a": [{"t": "(Das Messer wegstecken.)", "zu": "wieder"}, {"t": "(Die Lampen zerschlagen.)", "zu": "warnung"}]},
	"warnung": {"wer": "ida", "bild": "ida", "t": "Drei Lampen, ja. Wenn du sie ausmachst, geht das Nest ein, und alles, was darüber wächst, auch. Der ganze Winter. Und sie werden dich nicht lassen, die drei. Ich kann ihnen nicht sagen, dass sie dich lassen sollen. Ich kann nur mich.", "a": [
		{"t": "(Anfangen.)", "zu": "", "do": ["kampf:orchidee"]}, {"t": "Nein. Es muss anders gehen.", "zu": "wieder"}]},
	"dunkel": {"wer": "erz", "bild": "-", "t": "Die letzte Lampe geht aus. Es wird schwarz und dann, langsam, grau. Oben fallen die Blätter von den Bohnen, ein Geräusch wie leiser Regen. Ida liegt zwischen den Scherben und atmet.", "do": ["set:ernte_tot"], "a": [
		{"t": "(Sie hinauftragen.)", "zu": "tragen"}, {"t": "(Liegen lassen und gehen.)", "zu": "liegen"}]},
	"tragen": {"wer": "ida", "bild": "ida", "t": "Es ist so leise. Ist das bei dir immer so? … Wie hältst du das aus?", "do": ["set:ida_frei", "set:ida_vorbei", "quest:unterlicht:9", "xp:200"], "a": [{"t": "Man gewöhnt sich. Dann merkt man, dass man sich nicht hätte gewöhnen sollen.", "zu": ""}]},
	"liegen": {"wer": "erz", "bild": "-", "t": "Am Morgen findet Edda sie. Du bist da schon wieder auf dem Wasser und kannst nicht sehen, ob sie noch rechtzeitig kam. Du könntest nachsehen. Du siehst nicht nach.", "do": ["set:ida_tot", "set:ida_vorbei", "quest:unterlicht:9", "xp:120"], "a": [{"t": "(Weiterfahren.)", "zu": ""}]}},
"wurzeln": {
	"erst": {"wer": "erz", "bild": "-", "t": "Du wachst auf und kannst dich nicht bewegen. Es tut nicht weh. Feine Wurzeln liegen auf deiner Hand, auf deinem Hals, in deinem Haar, und durch sie hörst du alles: zweihundert Leute, die schlafen, einen Topf, der leise kocht, und acht Stimmen, sehr weit weg, die immer denselben Satz sagen.", "do": ["rausch:25", "set:weiss_acht", "xp:120", "zeit:7"], "a": [{"t": "Ida?", "zu": "ida"}]},
	"ida": {"wer": "ida", "bild": "ida", "t": "Entschuldige. Sie wollten dich behalten. Ich habe gesagt, man behält Leute nicht. Man lässt die Tür offen, und dann bleiben sie, oder sie bleiben nicht. … Sie überlegen noch. Geh lieber, solange sie überlegen.", "a": [
		{"t": "Komm mit. Das mit der Tür gilt auch für dich.", "zu": "mit"}, {"t": "(Allein hinauf.)", "zu": ""}]},
	"mit": {"wer": "erz", "bild": "-", "t": "Sie denkt so lange darüber nach, dass du glaubst, sie sei eingeschlafen. Dann knackt es, und ein Blatt aus Blech fällt auf die Treppe. »Hilf mir mal«, sagt sie. »Ich habe vergessen, wie man aufsteht.«", "do": ["set:ida_getroffen", "set:ida_frei", "set:ida_vorbei", "quest:unterlicht:9", "xp:240"], "a": [{"t": "(Ihr aufhelfen.)", "zu": ""}]}}}

# --- Ablauf --------------------------------------------------------------------------------
## Wie viele der drei Pruefungen sind geschafft?
static func zahl() -> int: return ["gm_vorbei", "kiel_vorbei", "ida_vorbei"].filter(func(x): return Spiel.f(x)).size()

## Wer die Bruecke mit einer freien Juno verlaesst, trifft auf Kiel
static func kiel_steht_im_weg(ort: String) -> bool:
	return ort == "oberbaum" and Spiel.kapitel == 1 and Spiel.f("juno_frei") and not Spiel.f("kiel_vorbei") and not Spiel.f("haie_tot") and not Spiel.f("bruecke_feind")

static func tu(h: Node, was: String) -> void:
	match was:
		"kiel_ende": h.karte.entferne("kiel"); h.hud.melde("Hinter euch fällt die Brücke in die Spree, Bogen für Bogen.", Stil.KORALLE); Ton.fx("knall", -6)
		"kiel_flucht": await h._zu(.6); Spiel.wirke(["set:haie_tot"]); h.fahre(); h._auf(.6)
		"kiel_sprung":
			await h._zu(.6); Spiel.geld = Spiel.geld / 2; Spiel.wirke(["set:haie_tot"])
			for d in Spiel.inv.keys(): if Daten.GEGENSTAENDE[d].get("art", "") in ["kram", "material"] and Spiel.hat(d): Spiel.nimm(d, ceili(int(Spiel.inv[d]) / 2.0))
			h.fahre(); h._auf(.6)
		"kiel_geliefert": await h._zu(1.0); h.fahre(); h._auf(.6); h.karten_ereignis("f_glocke")

static func beginne_kiel(h: Node) -> void:
	var k: Karte = h.karte; Bosse.stelle(k, "kiel", k.strippe.zelle + Vector2i(-3, -2)); h.rede("meuterei", null)

## Nach einem der drei grossen Kaempfe geht es im Gespraech weiter, auch nach einer Niederlage
static func nach_kampf(h: Node, g: String, sieg: bool) -> void:
	match g:
		"grossmutter":
			if not sieg: await _woanders(h, "nest", "erst"); h.karte.entferne("grossmutter"); return
			Spiel.wirke(["xp:120"]); await _knoten(h, "tor", "knie"); h.karte.entferne("grossmutter")
		"kiel":
			if not sieg: Spiel.wirke(["set:kiel_macht", "set:kiel_vorbei", "quest:meuterei:9", "set:kiel_geliefert"]); await tu(h, "kiel_geliefert"); return
			await _knoten(h, "meuterei", "knie"); h.reise_an("oberbaum", h.karte.strippe.zelle)
		"orchidee":
			if not sieg: await _woanders(h, "wurzeln", "erst"); Bosse.raeume(h.karte, "orchidee"); return
			await _knoten(h, "unter", "dunkel"); Bosse.raeume(h.karte, "orchidee")

static func _knoten(h: Node, id: String, k: String) -> void:
	h.karte.gesperrt = true; await h.get_tree().create_timer(.9).timeout
	if h.karte == null: return # inzwischen einen alten Stand geladen
	h.karte.gesperrt = false
	var d := Dialogfenster.new(); d.haupt = h; d.anfang = k; d.setup(id, null); h.oeffne(d); await d.vorbei; h.schliesse(); h._erledige()

static func _woanders(h: Node, id: String, k: String) -> void:
	await h.get_tree().create_timer(1.6).timeout; await h._zu(1.0); Spiel.hp = maxi(Spiel.hp, Spiel.max_hp() / 2); var L: Figur = h.karte.strippe
	L.hp = Spiel.hp; L.steh_auf(); h.karte.setze_ab("start"); await h._auf(1.2); await _knoten(h, id, k)
