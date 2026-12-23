extends RefCounted
## New York: Himmel im Angebot
const STADT := {"nr": 1, "n": "New York", "u": "Freiheitsstatue, Oberkante Wasser", "lage": Vector2(-74.0, 40.7), "musik": "newyork", "sonne": Color(.98, 1.0, 1.05), "schatten": Color(.74, .80, .92), "leute": "New York"}
const KIRA := "Die verkaufen hier Luft nach Stockwerken. Ich halte seit zehn Minuten den Atem an, aus Protest."
const FIGUREN := {
	"sterling": {"n": "Sterling Vance", "u": "Obergeschoss AG, Vorstand", "wer": true, "bild": "sterling_4", "por": "sterling", "grp": "makler", "feind": ["makler_feind"], "mut": 60, "hp": 58, "ap": 8, "waffe": "pistole", "s": [9, 15], "wap": 4, "rw": 8, "fert": 68, "aus": 10, "rs": 2, "flink": 6, "xp": 160, "ton": "leucht", "beute": [["pistole2", 1, 1], ["leucht", 8, 1]]},
	"maeve": {"n": "Maeve Okoro", "u": "Sprecherin der Taucher", "wer": true, "bild": "maeve_2", "por": "maeve", "grp": "newyork", "mut": 80, "hp": 60, "ap": 8, "waffe": "haken", "s": [8, 14], "wap": 3, "rw": 2, "fert": 66, "aus": 8, "rs": 2, "flink": 5, "xp": 60, "ton": "blitz", "beute": [["haken", 1, 1], ["tran", 1, 1]]},
	"bieter": {"n": "Bieter", "u": "Sucht ein Stockwerk", "bild": "bieter_0", "por": "bieter", "grp": "newyork", "bummelt": true, "mut": 30, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 5, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 1, .5]]},
	"eintreiber": {"n": "Eintreiber", "u": "Obergeschoss AG", "bild": "eintreiber_5", "por": "eintreiber", "grp": "makler", "feind": ["makler_feind"], "mut": 70, "hp": 46, "ap": 7, "waffe": "axt", "s": [8, 14], "wap": 4, "rw": 1, "fert": 65, "aus": 6, "rs": 3, "flink": 4, "xp": 75, "ton": "blech", "beute": [["tang", 1, .6], ["schrott", 1, .5]]},
}
const BESETZUNG := {"p1": "sterling", "p4": "maeve", "p2": "bieter", "p3": "bieter", "p5": "bieter", "g1": "eintreiber", "g2": "eintreiber", "g3": "eintreiber"}
const DINGE := {"tafel": "Kurstafel", "fackel": "Die Fackel"}
const DIALOGDINGE := {"tafel": "ny_tafel"}
const WICHTIG := {"tafel": ["quest:newyork:1", "!newyork_zugang"]}
const HINWEISE := {"fackel": "In der Fackel sitzt der Sender von Station 1. Darunter hängt ein Schild: Eigentum der Obergeschoss AG. Anschauen kostenpflichtig."}
const SPRUECHE := {
	"bieter": ["»Ich biete auf einen Balkon. Ohne Haus dran, das kommt später.«", "»Der dritte Stock ist gestern gefallen. Im Preis, meine ich. Und dann auch so.«", "»Atmen ist die ersten zehn Minuten umsonst.«", "»Meine Oma hat hier in Queens gewohnt. Da drüben, wo die Möwe sitzt. Nur tiefer.«"],
	"eintreiber": ["»Quittung?«", "»Sie stehen auf vermietetem Boden. Ich zähle mit.«"]}
const KISTEN := {
	"newyork/kiste_a": {"n": "Taucherkoffer", "drin": [["tran", 1], ["naegel", 20]]},
	"newyork/kiste_b": {"n": "Aktenkoffer", "schloss": 55, "diebstahl": "makler", "drin": [["kassenbuch", 1]], "geld": 60},
	"newyork/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 6], ["wasser", 2]]}}
const LADEN := {"maeve": [["tang", 6], ["tran", 4], ["wasser", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["klinge2", 1], ["mantel", 1]]}
const STATION := {"zu": "Das Pult ist verplombt. Auf der Plombe steht: Obergeschoss AG. Darunter klein: Zuwiderhandlung wird verzinst.", "frei": [["newyork_zugang"], ["sterling_tot"]]}
const QUEST := ["Himmel im Angebot", {
	1: "In New York gehört alles über dem Wasser der Obergeschoss AG, auch Station 1 in der Fackel. Sterling Vance versteigert sie an der Kurstafel. Mitbieten, den Kurs hacken oder etwas finden, womit Taucherin Maeve Okoro ihn packen kann. Sein Aktenkoffer steht beim Maklercontainer.",
	2: "Die Plombe ist ab. Am Pult der Station entscheidest du über den Himmel von New York.",
	9: "Station 1 ist entschieden."}]
const SIEG := {"makler": ["set:newyork_zugang", "quest:newyork:2", "xp:120"]}
const START := {
	"maeve": [[["newyork_zugang", "!newyork_bereit"], "frei"], [["maeve_getroffen"], "wieder"]],
	"sterling": [[["newyork_zugang"], "danach"], [["sterling_getroffen"], "wieder"]],
	"ny_tafel": [[["newyork_zugang"], "leer"]]}
const D := {
"maeve": {
	"erst": {"t": "Halt mal das Kabel. Danke. Okoro, ich tauche nach Fundamenten, damit oben nichts umfällt. Du bist mit diesem Flugboot gekommen, also bist du entweder reich oder verrückt. Reiche stehen da drüben an der Tafel.", "do": ["set:maeve_getroffen"], "a": [
		{"t": "Verrückt. Ich suche Station 1.", "zu": "station"},
		{"t": "Was wird da versteigert?", "zu": "tafel"},
		{"t": "Ich sehe mich um.", "zu": ""}]},
	"tafel": {"t": "Alles, was trocken ist. Vance hat nach dem Einschlag die Grundbücher aus dem Rathaus gefischt. Seitdem gehören ihm die Obergeschosse. Und weil im Vertrag »nach oben unbegrenzt« steht, verkauft er jetzt auch den Himmel.", "a": [{"t": "Und Station 1?", "zu": "station"}]},
	"station": {"t": "In der Fackel. Das Ding summt, seit ich denken kann. Vance bietet es heute an, dreihundert Watt Startpreis. Wer es kauft, darf bestimmen, ob über uns je wieder Licht ist. Und ich darf dann Miete dafür zahlen.", "do": ["quest:newyork:1"], "a": [
		{"t": "Woher weiß er, dass ihm das alles gehört?", "zu": "buch"},
		{"t": "Dann biete ich eben mit.", "zu": ""}]},
	"buch": {"t": "Gute Frage. Er hat ein Kassenbuch, ein echtes, aus Papier. Er lässt es nie aus den Augen, höchstens aus der Hand. Liegt in einem Koffer beim Maklercontainer. Bring es mir, und morgen taucht in dieser Stadt keiner mehr für ihn.", "a": [{"t": "Ich halte die Augen offen.", "zu": ""}]},
	"wieder": {"t": "Na? Schon ein Stück Himmel im Sack?", "a": [
		{"t": "Ich suche Station 1.", "wenn": ["quest:newyork:0"], "zu": "station"},
		{"t": "Hier ist das Kassenbuch.", "wenn": ["hat:kassenbuch:1", "!newyork_zugang"], "zu": "streik"},
		{"t": "Hast du Ausrüstung für mich?", "zu": "", "do": ["laden:maeve"]},
		{"t": "Kannst du mich zusammenflicken?", "zu": "flick"},
		{"t": "Ich arbeite daran.", "zu": ""}]},
	"flick": {"t": "Ich flicke sonst Pfeiler. Aber gut, halt still.", "do": ["heile"], "a": [{"t": "Danke.", "zu": ""}]},
	"streik": {"t": "Lass sehen. Das ist … Moment. Er hat jedes Stockwerk dreimal verkauft. Dreimal! An Leute, die nebeneinander wohnen! Vierhundert Taucher, keiner geht mehr runter. In einer Stunde steht Vance allein in seinem Obergeschoss, und unten zieht niemand mehr eine Schraube fest.", "do": ["nimm:kassenbuch:1", "set:newyork_zugang", "set:newyork_bereit", "quest:newyork:2", "xp:260", "gib:nagler2:1", "ton:glocke"], "a": [
		{"t": "Wenn ich den Himmel öffne, kommt Sturm.", "zu": "sturm"},
		{"t": "Dann gehört die Fackel jetzt euch.", "zu": "euch"}]},
	"sturm": {"t": "Wir haben den Einschlag im Tresorraum einer Bank ausgesessen. Da passen alle rein. Ich sage es weiter, geh du an dein Pult.", "a": [{"t": "Bis später, Maeve.", "zu": ""}]},
	"euch": {"t": "Uns gehört gar nichts. Das ist ja das Schöne. Geh an dein Pult, die Plombe hängt nur noch zur Zierde dran.", "a": [{"t": "Bis später, Maeve.", "zu": ""}]},
	"frei": {"t": "Du hast die Fackel frei bekommen. Dann entscheidest du jetzt, was über uns hängt?", "a": [
		{"t": "Falls es aufreißt: Bring alle an einen festen Ort.", "zu": "warnung"},
		{"t": "Hast du Ausrüstung für mich?", "zu": "", "do": ["laden:maeve"]},
		{"t": "Ich denke noch nach.", "zu": ""}]},
	"warnung": {"t": "Der Tresorraum der alten Bank. Da saßen wir schon beim Einschlag. Gib mir eine Stunde, dann ist jeder drin, und die Makler stehen hinten an.", "do": ["set:newyork_bereit", "xp:80"], "a": [{"t": "Danke, Maeve.", "zu": ""}]}},
"sterling": {
	"erst": {"t": "Willkommen bei der Obergeschoss AG, wir haben noch Luft nach oben. Vance. Sie wirken wie jemand mit Weitblick, also: Station 1, Fackellage, unverbaubar. Dreihundert Watt, und Ihnen gehört der Himmel über Manhattan.", "do": ["set:sterling_getroffen", "quest:newyork:1"], "a": [
		{"t": "Niemandem gehört der Himmel.", "zu": "himmel"},
		{"t": "Dreihundert Watt? Hier. (300 Watt)", "wenn": ["geld:300"], "zu": "kauf"},
		{"t": "Ich überlege es mir.", "zu": ""}]},
	"himmel": {"t": "Das dachten die Leute beim Wasser auch. Sehen Sie sich um: überall Wasser, und trotzdem zahlen alle.", "a": [
		{"t": "Wenn ich die Station abschalte, ist Ihr Himmel morgen blau. Was glauben Sie, was dann ein Penthouse kostet?", "probe": ["reden", 62], "zu": "rede", "nein": "nichts"},
		{"t": "Geben Sie mir die Plombe, oder ich nehme sie mir. (Kampf)", "zu": "", "do": ["kampf:makler"]},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"nichts": {"t": "Hübsch. Aber blau kann ich nicht in den Prospekt schreiben, das glaubt mir niemand.", "a": [{"t": "Abwarten.", "zu": ""}]},
	"rede": {"t": "Sonnenseite. Mein Gott. Südbalkone. Ich müsste die ganzen Nordlagen vorher loswerden. Heute noch! Nehmen Sie die Plombe, nehmen Sie sie, ich muss telefonieren.", "do": ["set:newyork_zugang", "quest:newyork:2", "xp:240"], "a": [{"t": "Viel Erfolg damit.", "zu": ""}]},
	"kauf": {"t": "Verkauft! An die Person mit dem Visier. Hier ist die Urkunde, hier die Plombe, die Reinigungspauschale erlasse ich Ihnen.", "do": ["geld:-300", "set:newyork_zugang", "quest:newyork:2", "xp:180"], "a": [{"t": "Besten Dank.", "zu": ""}]},
	"wieder": {"t": "Sie sind noch da. Gut. Der Preis übrigens auch: dreihundert Watt.", "a": [
		{"t": "Hier. (300 Watt)", "wenn": ["geld:300"], "zu": "kauf"},
		{"t": "Reden wir noch einmal über Ihren Himmel.", "zu": "himmel"},
		{"t": "Später.", "zu": ""}]},
	"danach": {"t": "Ich bin gerade in einer Umstrukturierung. Fragen Sie bitte nicht nach dem Kassenbuch.", "a": [{"t": "Tue ich nicht.", "zu": ""}]}},
"ny_tafel": {
	"erst": {"t": "Zahlen laufen über die Tafel. DRITTER STOCK, LEICHT FEUCHT: 80. BALKON OHNE HAUS: 45. HIMMEL, STATION 1: 300. Unter dem Rahmen baumelt ein offener Wartungsstecker.", "do": ["quest:newyork:1"], "a": [
		{"t": "Den Kurs des Himmels ins Bodenlose fallen lassen.", "probe": ["hacken", 58], "zu": "crash", "nein": "nein"},
		{"t": "Die Plombe hinter dem Rahmen lösen.", "probe": ["mechanik", 60], "zu": "plombe", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Die Tafel zeigt kurz einen traurigen Smiley und dann wieder 300.", "a": [{"t": "Na gut.", "zu": ""}]},
	"crash": {"t": "HIMMEL, STATION 1: 300. 140. 12. 1. Irgendwo hinter dir schreit jemand. Eine Gestalt in Gold drückt dir die Plombe in die Hand und bittet dich, sie sofort wegzunehmen, bevor es unter null geht.", "do": ["set:newyork_zugang", "quest:newyork:2", "xp:240"], "a": [{"t": "Gern.", "zu": ""}]},
	"plombe": {"t": "Zwei Schrauben, ein Draht. Die Plombe war nur aufgeklebt. Wie alles hier.", "do": ["set:newyork_zugang", "quest:newyork:2", "xp:200"], "a": [{"t": "Einstecken.", "zu": ""}]},
	"leer": {"t": "HIMMEL, STATION 1: VERKAUFT. Darunter läuft jetzt Werbung für Sonnencreme. Niemand weiß, was das ist.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In New York geht die Tresortür auf, und vierhundert Taucher stehen im Licht. Maeve lässt die Obergeschosse neu verteilen. Wer am längsten unten war, wohnt ganz oben.",
	"offen": "In New York trifft der Sturm die Dächer, bevor jemand davon weiß. Danach ist wieder viel Platz an der Kurstafel, und keiner will ihn haben.",
	"zu": "Über New York bleibt es grau. An der Tafel steigt der Preis für Aussicht, obwohl es keine gibt."}
