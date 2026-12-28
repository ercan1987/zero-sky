class_name Haus extends RefCounted
## Haus Stille: der letzte Ort. Eine weisse Halle im Pazifik, elf rote Stuehle, eine Orgel aus Antennen, und in ihrer Mitte schlaeft seit sechsundvierzig Jahren ein Maedchen.
## Deine Entscheidungen an den zehn Pulten gelten nur, wenn das Haus sie gelten laesst. Deshalb endet das Spiel hier und nicht am letzten Hebel.
## Merker: haus_ruf1, haus_ruf2, haus_einladung, haus_gast, haus_leise, haus_luft, haus_sturm, haus_gefasst, haus_frei (das Pult ist zugaenglich), int_steht, intendantin_tot, tochter_frei, tochter_tot
## Ausgang: haus_auf, haus_langsam, haus_zu, haus_leitung. Danach funk_wahr, funk_luege, funk_still. flug_du, flug_anselm, flug_ragna, flug_wen, flug_leer, flug_keiner. ich_berlin, ich_stuhl, ich_weiter

const ORT := {"n": "Haus Stille", "u": "Weit draußen im Pazifik, sonst nichts", "musik": "wildnis", "nr": 0, "lage": Vector2(-135, 22), "sonne": Color(.96, .99, 1.03), "schatten": Color(.70, .76, .86)}
const NAMEN := {"h_tor": ["Eine weiße Tür", "Haus Stille"], "h_pult": ["Die Orgel", "Haus Stille, Mitte"], "h_tochter": ["Im Glas", "Haus Stille"], "h_tisch": ["Küchentisch", "Haus Stille"], "h_haken": ["Elf Haken", "Haus Stille"], "h_lueftung": ["Die Lüftung", "Haus Stille"], "h_stuehle": ["Elf rote Stühle", "Haus Stille"], "h_filter": ["Filterregal", "Haus Stille"], "h_koje": ["Schlafsaal", "Haus Stille"], "h_ruf": ["Kanal 1", "Jemand spricht sehr deutlich"], "h_einladung": ["Kanal 1", "Eine Einladung"], "h_leer": ["Kanal 1", "Nach dem letzten Hebel"], "h_gefasst": ["Stuhl Nummer zwölf", "Haus Stille"], "h_sieg": ["Stille", "Haus Stille"]}
const DINGE := {"filter": "Filterregal", "stuehle": "Elf rote Stühle", "pult": "Die Orgel", "tochter": "Das Glas", "lueftung": "Lüftung", "haken": "Elf Haken", "tisch": "Küchentisch", "koje": "Schlafsaal", "exit": "Der Kormoran"}
const DIALOGDINGE := {"stuehle": "h_stuehle", "pult": "h_pult", "tochter": "h_tochter", "filter": "h_filter", "lueftung": "h_lueftung", "haken": "h_haken", "tisch": "h_tisch", "koje": "h_koje"}
const KISTEN := {
	"hausstille/kiste_a": {"n": "Koffer mit rotem Kreuz", "drin": [["tran", 4], ["tang", 4]]},
	"hausstille/kiste_b": {"n": "Ersatzteile für Anzüge", "schloss": 55, "drin": [["zelle", 6], ["keramik", 5]]},
	"hausstille/kiste_c": {"n": "Fundsachen, nach Jahren sortiert", "drin": [["muenze", 3], ["leucht", 10], ["bolzen", 10]], "geld": 60}}
const QUESTS := {"haus": ["Haus Stille", {
	1: "Zehn Hebel, und über jedem sitzt noch einer. Haus Stille kann jede Station überstimmen. Es liegt weit draußen im Pazifik und antwortet auf Kanal 1. Je mehr von deiner Crew mitkommt, desto besser. Und jede Stadt, in der jemand freiwillig am Pult sitzt, zählt.",
	2: "Du bist in Haus Stille. In der Mitte steht eine Orgel aus Antennen, davor sitzt die Intendantin, und in der Orgel schläft jemand.",
	3: "Das Pult ist frei. Was jetzt mit dem Himmel geschieht, entscheidest du.",
	9: "Entschieden."}]}
const FIGUREN := {"intendantin": {"n": "Die Intendantin", "u": "Haus Stille, seit 2051", "wer": true, "bild": "intendantin_0", "por": "intendantin_da", "grp": "hausleute", "mut": 10, "hp": 24, "ap": 5, "s": [1, 2], "wap": 4, "rw": 1, "fert": 20, "aus": 0, "rs": 0, "flink": 2, "xp": 0, "beute": []}}
const LEUTE := {"intendantin": "intendantin", "wache1": "anzug", "wache2": "anzug"}
## Dazu, wer geholt wurde: sechs Plaetze an den Stuehlen
const GAST := {"kalle": ["kalle", ["kalle_weg", "!kalle_tot"]], "lore": ["abholer", ["!lore_frei", "!lore_tot", "!krause_lore"]],
	"p1": ["cass", ["cass_geholt"]], "p2": ["sanne", ["sanne_geholt"]], "p3": ["nuri", ["nuri_geholt"]], "p4": ["mika", ["mika_geholt"]], "p5": ["elim", ["elim_geholt"]], "p6": ["ragna", ["ragna_geholt"]], "g1": ["wen", ["wen_geholt"]], "g2": ["ivo", ["ivo_geholt"]], "g3": ["anselm", ["anselm_gegangen"]]}
const FORT := {"hausstille/anzug": ["haus_sturm"], "hausstille/intendantin": ["intendantin_fort"]}
const START := {
	"h_tor": [[["haus_drin"], "wieder"]],
	"intendantin": [[["tochter_tot"], "leer"], [["tochter_frei"], "mutter"], [["int_steht"], "danach"], [["int_getroffen"], "kern"], [["wort_gegeben"], "wort"], [["angebot_ja"], "handel"], [["angebot_luege"], "lima"]],
	"h_tochter": [[["tochter_frei"], "wach"], [["tochter_tot"], "leer"]],
	"h_pult": [[["!haus_frei"], "zu"]],
	"h_lueftung": [[["anzuege_aus"], "aus"]],
	"h_haken": [[["haken_gesehen"], "wieder"]],
	"kalle": [[["kalle_weg", "kalle_haus"], "haus2"], [["kalle_weg"], "haus"]],
	"abholer": [[["war_hausstille"], "haus"]], "anselm": [[["anselm_gegangen", "anselm_haus"], "haus2"], [["anselm_gegangen"], "haus"]]}

static func _stuhl(t: String, dank: String, i: String) -> Dictionary: return {
	"haus": {"t": t, "a": [
		{"t": "(Den Schlauch aus dem Stuhl schrauben.)", "probe": ["mechanik", 46], "zu": "haus_frei", "nein": "haus_nein"},
		{"t": "(Den Stuhl abmelden.)", "probe": ["hacken", 46], "zu": "haus_frei", "nein": "haus_nein"},
		{"t": "(Den Gurt lösen.)", "wenn": ["haus_frei"], "zu": "haus_frei"}, {"t": "(Den Gurt lösen.)", "wenn": ["anzuege_aus", "!haus_frei"], "zu": "haus_frei"},
		{"t": "Ich hole dich hier raus. Gleich.", "zu": ""}]},
	"haus_nein": {"t": "(Der Stuhl zieht den Gurt eine Spur fester, ganz sanft, wie eine Mutter im Bus.)", "a": [{"t": "(Anders versuchen.)", "zu": "haus"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"haus_frei": {"t": dank, "do": ["set:%s_da" % i, "set:%s_mit" % i, "set:%s_vomstuhl" % i, "xp:140"], "a": [{"t": "Bleib hinter mir.", "zu": ""}]},
	"haus2": {"t": "(Sitzt auf dem Boden, neben dem Stuhl, nicht darauf.) Geht schon. Mach du deins.", "a": [{"t": "(Nicken.)", "zu": ""}]}}
## Was sie sagen, wenn Haus Stille schneller war als du
static var STUEHLE := {
	"cass": _stuhl("Ich habe versucht, ihn zu reparieren. Den Stuhl. Er quietscht. Sie sagen, das ist mein Atem.", "Oh. Oh, ist das gut. Weißt du, was hier alles schief ist? Nichts. Hier ist überhaupt nichts schief. Ich wäre in einer Woche verrückt geworden.", "cass"),
	"sanne": _stuhl("Lagebericht. Elf Stühle, davon besetzt: einige. Ich zähle immer wieder und komme immer auf mich.", "Danke. Und jetzt sag mir nicht, dass es meine Schuld war. Sag mir, wo die anderen sind. Das ist dasselbe, aber in brauchbar.", "sanne"),
	"nuri": _stuhl("Hörst du das? … Nein. Eben. Hier rauscht nicht einmal das Rauschen. Ich habe heute früh meinen eigenen Namen gesagt, nur um etwas zu hören.", "Sag etwas. Irgendetwas! Red einfach! Ich war noch nie so glücklich über eine schlecht gelaunte Stimme.", "nuri"),
	"ragna": _stuhl("Wenn du den Gurt aufmachst, bleib seitlich stehen. Ich schlage gleich zu. Es geht nicht gegen dich. Es muss nur raus.", "(Sie schlägt den Stuhl. Der Stuhl entschuldigt sich.) So. Besser. Wen noch?", "ragna"),
	"elim": _stuhl("Puls sechzig, Druck normal, Appetit gut. Ich bin kerngesund. Es ist das Schlimmste, was mir je passiert ist.", "Langsam. Erst die Füße, dann der Rest. … Nebenan liegen elf Leute in Betten, die seit Jahren keiner gefragt hat, wo es wehtut. Ich gehe da jetzt hin.", "elim"),
	"wen": _stuhl("Kind. Setz dich nicht. Hier wächst nichts, nicht einmal Staub.", "Ferse zuerst, wie immer. Man hat dich schon in der Halle gehört. Ich habe noch nie etwas so gern gehört.", "wen"),
	"mika": _stuhl("Ich blinzle nicht. Ich mache das seit zwei Tagen. Sie haben gesagt, ich darf gehen, wenn ich gewinne. Aber sie haben nicht gesagt, gegen wen.", "(Er blinzelt. Und dann hört er lange nicht auf damit.) … Zählt das als Niederlage?", "mika"),
	"ivo": _stuhl("Sie haben mich auf den Stuhl neben ihr gesetzt. Neben der Kleinen im Glas. Sie heißt Klara. Sie träumt von einem Hund. Weck sie nicht mit Lärm, ja?", "Danke. Setz mich zu ihr, wenn du kannst. Einer sollte da sein, wenn sie aufwacht.", "ivo")}

const D := {
"h_ruf": {
	"erst": {"wer": "intendantin", "bild": "intendantin", "t": "Guten Abend. Drei Hebel in so kurzer Zeit. Ich möchte Ihnen gratulieren, und zugleich müssen Sie etwas wissen: Es sind nicht Ihre. Jede dieser Stationen hat eine zweite Leitung, und die endet auf meinem Tisch. Ich habe nichts verstellt. Noch nicht. Ich wollte erst sehen, wie Sie das machen.", "do": ["set:haus_ruf1", "set:weiss_intendantin", "set:weiss_hausstille", "quest:haus:1"], "a": [
		{"t": "Warum erzählen Sie mir das?", "zu": "warum"}, {"t": "Dann komme ich und schneide sie durch.", "zu": "komm"},
		{"t": "Wo ist meine Crew?", "wenn": ["viele_geholt"], "zu": "crew"}]},
	"warum": {"wer": "intendantin", "bild": "intendantin", "t": "Weil Sie die Erste sind … oder der Erste, verzeihen Sie, ich sehe Sie ja nicht … der Erste seit sechsundvierzig Jahren, der an diese Pulte geht, ohne dass ich ihn hingeschickt habe. Man wird hier draußen ein wenig neugierig. Fliegen Sie vorsichtig.", "a": [{"t": "(Ausschalten.)", "zu": ""}]},
	"komm": {"wer": "intendantin", "bild": "intendantin", "t": "Das würde mich freuen. Bringen Sie eine Jacke mit. Und bringen Sie mir, wenn es Ihnen möglich ist, eine Zahl mit. Alle, die bisher kamen, hatten nur eine Meinung.", "a": [{"t": "(Ausschalten.)", "zu": ""}]},
	"crew": {"wer": "intendantin", "bild": "intendantin", "t": "Hier, soweit sie hier sind. Es fehlt ihnen an nichts. Das meine ich leider wörtlich: Sie sitzen und haben nichts, woran es ihnen fehlen könnte.", "a": [{"t": "Ich hole sie.", "zu": "komm"}]}},
"h_einladung": {
	"erst": {"wer": "intendantin", "bild": "intendantin", "t": "Sechs. Sie hören wirklich nicht auf. … Ich schicke Ihnen niemanden mehr. Die Anzüge haben Sie nicht aufgehalten, und ich schäme mich ein wenig für sie. Ich schicke Ihnen stattdessen die Koordinaten. Kommen Sie zum Tee. Wenn wir uns danach noch bekämpfen müssen, dann wenigstens ausgeruht.", "do": ["set:haus_einladung", "set:haus_ruf1", "set:haus_ruf2", "set:weiss_intendantin", "quest:haus:1", "xp:120"], "a": [
		{"t": "Ist das eine Falle?", "zu": "falle"}, {"t": "Ich nehme Milch, falls es welche gibt.", "zu": "milch"}, {"t": "(Ausschalten.)", "zu": ""}]},
	"falle": {"wer": "intendantin", "bild": "intendantin", "t": "Das habe ich mich auch gefragt. Ich glaube, nicht. Aber ich würde an Ihrer Stelle jemanden mitbringen.", "a": [{"t": "(Die Koordinaten notieren.)", "zu": ""}]},
	"milch": {"wer": "intendantin", "bild": "intendantin", "t": "Milch. … Meine Tochter nahm immer Milch. Verzeihen Sie. Nein. Milch gibt es seit 2050 nicht mehr. Aber ich stelle das Kännchen hin.", "do": ["set:weiss_tochter"], "a": [{"t": "(Die Koordinaten notieren.)", "zu": ""}]}},
"h_leer": {
	"erst": {"wer": "erz", "bild": "-", "t": "Der letzte Hebel rastet ein. Du siehst nach oben und wartest. Kira sieht nach oben und wartet. Eine halbe Stunde lang geschieht nichts. Dann rücken die Drohnen an ihre Plätze zurück, eine nach der anderen, ohne Eile. Und im Funk sagt jemand sehr deutlich: »Verzeihen Sie. Ich konnte nicht. Kommen Sie bitte her.«", "do": ["set:haus_einladung", "set:haus_ruf1", "set:haus_ruf2", "set:haus_leer", "set:weiss_intendantin", "set:weiss_hausstille", "quest:haus:1"], "a": [{"t": "(Den Kurs setzen: Haus Stille.)", "zu": ""}]}},
"h_tor": {
	"erst": {"t": "Kein Zaun, keine Waffe. Ein weißes Haus auf einer weißen Plattform, und weil auch das Licht weiß ist, wirft nichts einen Schatten. Neben der Tür ist eine Klingel. Darunter klebt ein Zettel, vergilbt, in Druckbuchstaben: BITTE LEISE, KLARA SCHLÄFT.", "do": ["quest:haus:2", "set:weiss_tochter"], "a": [
		{"t": "(Klingeln.)", "zu": "klingel"},
		{"t": "(Aufs Dach steigen und die Lüftung abstellen.)", "probe": ["mechanik", 56], "zu": "luft", "nein": "luft_nein"},
		{"t": "(Die Schuhe ausziehen und durch die Wäscherei hinein.)", "probe": ["schleichen", 56], "zu": "leise", "nein": "leise_nein"},
		{"t": "(Mit einem Anzug vom Haken hineingehen, als hätte man dich geschickt.)", "wenn": ["ab2_besiegt"], "zu": "anzug"},
		{"t": "(Die Tür eintreten. Alle zusammen.)", "zu": "sturm"},
		{"t": "(Noch einmal zurück zum Boot.)", "zu": ""}]},
	"wieder": {"t": "Die Tür steht offen. Jemand hat eine Fußmatte hingelegt.", "a": [{"t": "(Die Tür eintreten. Alle zusammen.)", "wenn": ["!haus_frei", "!anzuege_aus"], "zu": "sturm"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"klingel": {"t": "Es klingelt sehr leise. Nach einer Weile summt das Schloss. Drinnen stehen zwei Weiße an der Wand, die Hände an der Naht, und sehen durch dich hindurch. »Schuhe bitte aus«, sagt eine Stimme von weit her. »Ich bin gleich bei Ihnen. Oder nein: Sie sind gleich bei mir.«", "do": ["set:haus_gast", "set:haus_drin", "xp:100"], "a": [{"t": "(Die Schuhe ausziehen.)", "zu": ""}]},
	"luft": {"t": "Der Ventilator ist so groß wie ein Karussell. Du nimmst einen einzigen Bolzen heraus, und er wird langsamer, langsamer, und bleibt stehen. Unten im Haus setzen sich zwei Anzüge auf den Boden, wie Kinder, denen man den Strom abgestellt hat. Und zum ersten Mal seit sechsundvierzig Jahren hört man drinnen jemanden husten.", "do": ["set:haus_luft", "set:anzuege_aus", "set:haus_drin", "xp:220"], "a": [{"t": "(Hinuntersteigen.)", "zu": ""}]},
	"luft_nein": {"t": "Der Bolzen dreht sich nicht. Dafür dreht sich unten ein Helm und sieht zu dir hoch.", "a": [{"t": "(Hinunterspringen und kämpfen.)", "zu": "sturm"}, {"t": "(Winken. Und dann eben klingeln.)", "zu": "klingel"}]},
	"leise": {"t": "Zwischen den Laken riecht es nach nichts. Elf Garnituren, gebügelt, mit Nummern. Du gehst auf Socken an zwei Weißen vorbei, so nah, dass du ihre Pumpen hörst. Einer dreht den Kopf. Du bist ein Laken. Er dreht ihn zurück.", "do": ["set:haus_leise", "set:haus_drin", "xp:200"], "a": [{"t": "(Weiter.)", "zu": ""}]},
	"leise_nein": {"t": "Dein Magen knurrt. In jedem anderen Haus der Welt hätte das niemand gehört.", "a": [{"t": "(Kämpfen.)", "zu": "sturm"}, {"t": "Verzeihung. Ich habe die Klingel nicht gefunden.", "zu": "klingel"}]},
	"anzug": {"t": "Er passt. Das ist das Schlimmste daran: Er passt sofort, als hätte er auf dich gewartet. Die Tür geht auf, zwei andere nicken dir zu, und einen Atemzug lang verstehst du, wie Lore das sechsundvierzig Jahre aushalten konnte. Man muss nichts entscheiden. Dann ziehst du ihn aus.", "do": ["set:haus_leise", "set:haus_drin", "xp:220"], "a": [{"t": "(Ihn ordentlich zusammenlegen.)", "zu": ""}]},
	"sturm": {"t": "Die Tür ist nicht einmal abgeschlossen. Dahinter gehen Lichter an, und aus den Wänden treten Anzüge, leere, einer nach dem anderen. Sie sehen dich nicht. Sie legen den Kopf schief und hören.", "do": ["set:haus_drin", "set:haus_alarm"], "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:haus"]}]}},
"h_sieg": {
	"erst": {"wer": "erz", "bild": "-", "t": "Der letzte Anzug kniet sich hin, sehr ordentlich, und bleibt so. In der Mitte der Halle sitzt eine alte Frau in einem weißen Kittel. Sie hat die ganze Zeit dort gesessen. Sie hat zugesehen, wie jemand in einem Zug sitzt und die Landschaft ansieht. Vor ihr stehen zwei Tassen.", "do": ["set:haus_sturm", "set:anzuege_aus", "set:haus_frei", "quest:haus:3", "xp:400"], "a": [{"t": "(Hingehen.)", "zu": ""}]}},
"h_gefasst": {
	"erst": {"wer": "erz", "bild": "-", "t": "Rot. Weich. Ein Gurt über der Brust, nicht fest. Der zwölfte Stuhl steht ein wenig abseits, und er quietscht nicht. Dir fällt auf, dass dir nichts wehtut. Dir fällt auf, dass du seit einer Stunde keinen Gedanken gehabt hast und dass es schön war.", "do": ["heile", "zeit:12", "set:haus_gefasst", "set:haus_drin", "los:haus_alarm"], "a": [{"t": "(Aufstehen. Jetzt.)", "zu": "zwei"}, {"t": "(Noch einen Augenblick.)", "zu": "bleib"}]},
	"bleib": {"wer": "erz", "bild": "-", "t": "Der Augenblick dauert zwei Tage. Dann klopft jemand von innen gegen deine Rippen, zweimal, wie an eine Kojenwand. Du weißt, wer das ist. Oder du weißt es nicht. Es klopft jedenfalls.", "do": ["zeit:48", "rausch:10"], "a": [{"t": "(Aufstehen.)", "zu": "zwei"}]},
	"zwei": {"wer": "intendantin", "bild": "intendantin_da", "t": "Sie sind der Erste, der von selbst aufsteht. Der Gurt ist nie verriegelt, wissen Sie. Kein einziger. Ich habe das nie jemandem verschwiegen, es hat nur nie jemand gefragt. … Kommen Sie an den Tisch, wenn Ihnen nicht mehr schwindlig ist.", "do": ["set:haus_gast", "xp:160"], "a": [{"t": "(Sich am Stuhl festhalten. Dann loslassen.)", "zu": ""}]}},
"h_stuehle": {
	"erst": {"t": "Elf Stühle aus rotem Leder, im Kreis. An jedem ein Messingschild mit dem Namen einer Stadt und darunter, eingeritzt mit einem Fingernagel, andere Namen. Auf dem von Berlin sind es neun. Der letzte lautet: LORE. Dahinter hat jemand ein Ausrufezeichen gemacht.", "a": [
		{"t": "(Die Namen zählen.)", "zu": "zahl"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"zahl": {"t": "Vierundneunzig. In sechsundvierzig Jahren vierundneunzig Leute, damit achtzig Millionen weiterhusten konnten. Man kann es ausrechnen. Das ist das Furchtbare daran: Es geht auf.", "do": ["set:haus_zahl", "xp:60"], "a": [{"t": "(Die Hand auf das Leder legen. Es ist warm.)", "zu": ""}]}},
"h_tisch": {
	"erst": {"t": "Zwei Tassen, zwei Teller, zwei Löffel. Eins davon klein, mit einem Bären am Griff. Neben dem kleinen Teller liegt eine Serviette, frisch gefaltet, und darunter liegen sechzehntausend andere, genau so gefaltet, bis zum Boden des Schranks. Jemand deckt hier jeden Morgen für zwei.", "do": ["set:haus_tisch", "set:weiss_tochter", "xp:80"], "a": [{"t": "(Den Bären ansehen.)", "zu": "baer"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"baer": {"t": "Unter dem Bären steht: Klara, 9. Das ist kein Datum. Das ist ein Alter.", "a": [{"t": "(Den Löffel zurücklegen, genau so, wie er lag.)", "zu": ""}]}},
"h_haken": {
	"erst": {"t": "Elf Haken, elf Anzüge, manche sind unterwegs. In den Kragen Namen, durchgestrichen und neu geschrieben. Es waren einmal Leute darin. Der Reihe nach sind sie einfach nicht mehr aufgewacht, und die Anzüge haben die Arbeit fortgesetzt. Man hat es erst Jahre später bemerkt.", "do": ["set:haken_gesehen", "xp:60"], "a": [
		{"t": "(Ihnen die Batterien herausnehmen.)", "wenn": ["!anzuege_aus"], "probe": ["mechanik", 50], "zu": "aus", "nein": "nein"},
		{"t": "(Weitergehen.)", "zu": ""}]},
	"wieder": {"t": "Elf Haken. Einer schwingt noch.", "a": [{"t": "(Ihnen die Batterien herausnehmen.)", "wenn": ["!anzuege_aus"], "probe": ["mechanik", 50], "zu": "aus", "nein": "nein"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"aus": {"t": "Klick, klick, klick. Bei jedem sinken die Schultern ein bisschen nach vorn, wie nach einer sehr langen Schicht. Die zwei an der Wand setzen sich auch.", "do": ["set:anzuege_aus", "gib:zelle:4", "xp:160"], "a": [{"t": "Feierabend.", "zu": ""}]},
	"nein": {"t": "Die Klappe klemmt. Der leere Ärmel legt sich dir auf die Hand, tröstend, und du lässt es bleiben.", "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
"h_lueftung": {
	"erst": {"t": "Die Filter, durch die jeder Atemzug in diesem Haus geht. Der dicke Hebel daneben trägt ein Schild: NIEMALS. Jemand hat mit Bleistift darunter geschrieben: Wirklich?", "a": [
		{"t": "(Den Hebel umlegen.)", "wenn": ["!anzuege_aus"], "zu": "sicher"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"sicher": {"t": "Ohne Filter bleiben die Anzüge stehen, das weißt du. Und alle, die hier seit Jahren nichts als saubere Luft kennen, werden husten. Manche sind nicht mehr jung.", "a": [
		{"t": "(Umlegen.)", "zu": "um"}, {"t": "(Erst die Betten ans Fenster schieben. Es dauert.)", "zu": "bett"}, {"t": "(Es lassen.)", "zu": ""}]},
	"um": {"t": "Es wird still, und in die Stille hinein hustet jemand. Dann noch jemand. Es klingt wie ein Konzertsaal, kurz bevor es losgeht. Einer hört nicht mehr auf zu husten, und dann hört er doch auf.", "do": ["set:anzuege_aus", "set:haus_luft", "set:haus_husten", "xp:140"], "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"bett": {"t": "Elf Betten auf elf quietschenden Rollen. Du schiebst sie einzeln ans offene Fenster, und jedes Mal macht jemand die Augen auf und sagt danke, ohne zu wissen, wofür. Dann legst du den Hebel um. Es husten alle. Es hören auch alle wieder auf.", "do": ["zeit:6", "set:anzuege_aus", "set:haus_luft", "xp:220"], "a": [{"t": "(Weitergehen.)", "zu": ""}]},
	"aus": {"t": "Die Filter stehen. Durch das Fenster kommt Seeluft, und sie riecht nach allem Möglichen.", "a": [{"t": "(Einmal tief einatmen.)", "zu": ""}]}},
"h_filter": {
	"erst": {"t": "Dosen, dicht an dicht, jede mit einem Etikett: Berlin, Bezirk Mitte, 2051. Berlin 2052. Und so weiter, bis letztes Jahr. Der Jahresbedarf an sauberer Luft für eine Stadt, abgefüllt gegen einen Menschen. Die für dieses Jahr steht schon bereit. Daneben liegt eine Quittung ohne Unterschrift.", "do": ["set:haus_filter", "xp:60"], "a": [
		{"t": "(Die Dose für dieses Jahr mitnehmen. Ohne Quittung.)", "wenn": ["!haus_dose"], "zu": "dose"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"dose": {"t": "Sie ist erstaunlich leicht. Du denkst an ein Foyer mit einem Filterkasten und an eine Frau, die sechsundvierzig Jahre lang den Preis dafür kannte.", "do": ["set:haus_dose", "gib:tran:3"], "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
"h_koje": {
	"erst": {"t": "Elf Betten mit Nummern. In einigen liegen Leute, sehr alt, sehr sauber. Sie haben auf den Stühlen gesessen, bis die Lunge müde wurde, und jetzt liegen sie hier und sehen an die Decke. Niemand hat sie je gefragt, ob sie nach Hause wollen. Alle haben angenommen, sie wüssten es.", "a": [
		{"t": "Wollt ihr nach Hause?", "zu": "frage"}, {"t": "(Leise gehen.)", "zu": ""}]},
	"frage": {"t": "Es dauert, bis einer antwortet. »Istanbul«, sagt er. »Da war ein Balkon.« Dann reden sie alle, durcheinander, mit Stimmen wie altes Papier. Zehn Städte. Ein Balkon, ein Hund, eine Marie. Du schreibst mit.", "do": ["set:haus_balkon", "xp:160"], "a": [{"t": "(Den Zettel einstecken.)", "zu": ""}]}},
"h_tochter": {
	"erst": {"t": "Die Pfeifen der Orgel laufen in einem Glas zusammen, und in dem Glas liegt ein Mädchen. Silberne Fäden wie Haar, meterlang, hinauf bis unter das Dach. Sie ist neun. Sie ist seit sechsundvierzig Jahren neun. Alle hunderttausend Drohnen hängen an ihrem Atem.", "do": ["set:weiss_tochter", "set:tochter_gesehen", "xp:100"], "a": [
		{"t": "(Den Ton summen, den dir der Chor beigebracht hat.)", "wenn": ["frequenz"], "zu": "ton"},
		{"t": "(Ivo setzt sich neben sie auf den Boden.)", "wenn": ["ivo_mit"], "zu": "ivo"},
		{"t": "(Die Augen schließen und ihr zuhören.)", "wenn": ["min:rauschen:40"], "zu": "traum"},
		{"t": "(Das Glas langsam belüften, eine Umdrehung pro Atemzug.)", "probe": ["heilen", 62], "zu": "sanft", "nein": "sanft_nein"},
		{"t": "(Die Schläuche herausziehen.)", "zu": "sicher"},
		{"t": "(Weggehen.)", "zu": ""}]},
	"ton": {"t": "Ein einziger Ton, ruhig und tief. Zuerst antwortet die Orgel. Dann die Fensterscheiben. Dann löst sich ein Faden vom Dach, segelt herunter und legt sich über deine Schulter. Dann noch einer. Es schneit eine halbe Stunde lang silbernes Haar.", "a": [{"t": "(Weitersummen.)", "zu": "auf"}]},
	"ivo": {"wer": "ivo", "bild": "ivo", "t": "Hallo Klara. Ja. Ich weiß, wie der Hund heißt, du hast es mir ja erzählt. … Nein, er wartet. Hunde warten. Willst du nachsehen, ob er noch da ist? Dann musst du kurz loslassen. Nur kurz. Ich halte so lange für dich fest.", "a": [{"t": "(Warten.)", "zu": "auf"}]},
	"traum": {"t": "Eine Wiese, die es nicht mehr gibt. Ein Mädchen, das einen Stock wirft, und ein Hund, der ihn seit sechsundvierzig Jahren zurückbringt. »Mama sagt, ich darf nicht aufhören«, sagt sie. »Sonst fällt der Himmel runter.« Sie sieht müde aus, wie nur Kinder müde aussehen, die zu lange tapfer waren.", "a": [
		{"t": "Der Himmel kann das allein. Du darfst aufhören.", "zu": "auf"}, {"t": "Wirf noch einmal. Dann gehen wir nach Hause.", "zu": "auf"}]},
	"sanft": {"t": "Eine Umdrehung. Ein Atemzug. Eine Umdrehung. Nach der hundertsten hörst du auf zu zählen, nach der dreihundertsten merkst du, dass sie jetzt ohne dich atmet.", "a": [{"t": "(Das Glas öffnen.)", "zu": "auf"}]},
	"sanft_nein": {"t": "Zu schnell. Alle Pfeifen heulen auf, und über der halben Welt geraten die Drohnen ins Taumeln. Du drehst zurück, so schnell du kannst. Es beruhigt sich. Deine Hände nicht.", "a": [{"t": "(Weggehen.)", "zu": ""}]},
	"auf": {"t": "Sie macht die Augen auf. Sie sind braun. Sie sieht das Dach an, dann dich, dann die alte Frau in dem weißen Kittel, die am anderen Ende der Halle aufgestanden ist und sich an der Tischkante festhält. »Mama?«, sagt sie. »Wieso bist du so alt?«", "do": ["set:tochter_frei", "set:haus_frei", "set:int_steht", "quest:haus:3", "xp:500"], "a": [{"t": "(Zur Seite treten.)", "zu": "arm"}]},
	"arm": {"t": "Du siehst nicht hin. Man sieht bei so etwas nicht hin. Du hörst nur zwei Schritte, dann ganz viele, und dann eine Stimme, die sehr deutlich sprechen kann und es gerade überhaupt nicht kann.", "a": [{"t": "(Zum Pult gehen. Die Drohnen halten sich noch ein paar Stunden von selbst.)", "zu": ""}]},
	"sicher": {"t": "Dann hört die Orgel auf, sofort, und der Schwarm hängt an nichts mehr als an dem, was du als Nächstes am Pult tust. Und sie hört auch auf. Das weißt du. Man sieht es an den Schläuchen.", "a": [{"t": "(Ziehen.)", "zu": "tot"}, {"t": "(Die Hände wegnehmen.)", "zu": "erst"}]},
	"tot": {"t": "Es ist ein leises Geräusch, wie wenn jemand im Nebenzimmer das Radio ausmacht. Am anderen Ende der Halle fällt eine Tasse. Die alte Frau hebt sie nicht auf.", "do": ["set:tochter_tot", "set:haus_frei", "set:anzuege_aus", "quest:haus:3", "xp:100"], "a": [{"t": "(Zum Pult gehen.)", "zu": ""}]},
	"wach": {"t": "Das Glas steht offen. Drinnen liegt nur noch ein Kopfkissen mit einem Abdruck.", "a": [{"t": "(Es ausschütteln.)", "zu": ""}]},
	"leer": {"t": "Du siehst kurz hinein. Dann nicht mehr.", "a": [{"t": "(Weggehen.)", "zu": ""}]}},
"intendantin": {
	"erst": {"t": "Da sind Sie. Setzen Sie sich, bitte, der Tee ist echt. Ich habe mir viele Sätze zurechtgelegt, und jetzt sehen Sie so jung aus, dass keiner mehr passt. Ich bin die Intendantin. So hieß man früher, wenn man ein Haus leitete, in dem jeden Abend alle so tun, als ob.", "do": ["set:int_getroffen", "set:weiss_intendantin"], "a": [{"t": "(Sich setzen.)", "zu": "kern"}, {"t": "Ich bleibe stehen.", "zu": "kern"}]},
	"wort": {"t": "Sie sind zurückgekommen. (Sie stellt die Tasse ab, sehr vorsichtig, als könnte sonst etwas zerbrechen, das nicht die Tasse ist.) Sie haben mir Ihr Wort gegeben, in der Glocke, und ich habe es vermerkt, wie man ein Kompliment vermerkt. Es ist noch nie jemand darauf zurückgekommen. In sechsundvierzig Jahren kein Einziger.", "do": ["set:int_getroffen", "set:int_wort", "xp:200"], "a": [{"t": "Ich habe gesagt, ich komme.", "zu": "kern"}]},
	"handel": {"t": "Setzen Sie sich zu mir. Sie haben mir zehn Orte genannt, und ich habe Ihnen ein Schiff versprochen, und wir haben beide Wort gehalten. Ich sehe Ihnen an, wie gut Sie schlafen. Ich könnte Ihnen sagen, dass man sich daran gewöhnt. Man gewöhnt sich nicht. Man bekommt nur Routine.", "do": ["set:int_getroffen"], "a": [{"t": "Ich will sie zurück.", "zu": "kern"}, {"t": "(Sich setzen.)", "zu": "kern"}]},
	"lima": {"t": "Reykjavík. Lima. Perth. Meine Leute standen drei Tage lang in Perth im Regen und haben den Regen gegrüßt. Ich habe gelacht. Wissen Sie, wann ich das zuletzt … Setzen Sie sich. Sie haben mich angelogen, weil Sie jemanden mögen. Das ist hier ein sehr seltener Grund.", "do": ["set:int_getroffen", "xp:120"], "a": [{"t": "(Sich setzen.)", "zu": "kern"}]},
	"kern": {"t": "Also. Achtzig Millionen Menschen unter diesem Himmel, jeder dritte mit einer Lunge, die kein Sonnenlicht mehr verträgt. Geht er auf einmal auf, sterben sechsundzwanzig Millionen, zuerst die, die am tiefsten liegen. Dagegen elf Stühle. Bringen Sie mir eine andere Zahl. Ich stehe sofort auf.", "do": ["quest:haus:2"], "a": [
		{"t": "Langsam. Eine Minute am Tag, dann zwei. In Berlin leben elf Leute, die es vorgemacht haben.", "wenn": ["lampen_da"], "zu": "zahl"},
		{"t": "Langsames Licht löst die Fäden. Mein Arzt in Mumbai kann es Ihnen vorrechnen.", "wenn": ["elim_mit"], "zu": "zahl"},
		{"t": "Langsames Licht. Tausend Drohnen am Tag statt hunderttausend auf einmal.", "wenn": ["!lampen_da", "!elim_mit"], "probe": ["reden", 60], "zu": "zahl", "nein": "meinung"},
		{"t": "Vierundneunzig Namen auf elf Stühlen. Haben Sie die mitgerechnet?", "wenn": ["haus_zahl"], "zu": "vierneun"},
		{"t": "Für wen ist der kleine Löffel?", "wenn": ["haus_tisch"], "zu": "loeffel"},
		{"t": "Sie haben recht. Es geht auf.", "zu": "recht"},
		{"t": "Stehen Sie auf. Ich setze mich dorthin.", "zu": "platz"},
		{"t": "Genug geredet.", "wenn": ["!anzuege_aus"], "zu": "kampf"},
		{"t": "Stehen Sie auf. Ihre Anzüge sitzen schon.", "wenn": ["anzuege_aus"], "zu": "allein"},
		{"t": "(Sich umsehen.)", "zu": ""}]},
	"meinung": {"t": "Das ist eine Hoffnung, keine Zahl. Ich habe einen ganzen Schrank voller Hoffnungen, sie sind alphabetisch sortiert. Haben Sie jemanden, der es gemacht hat? Einen einzigen Menschen, der hustete und jetzt in der Sonne sitzt?", "a": [{"t": "Noch nicht.", "zu": "kern"}, {"t": "(Aufstehen.)", "zu": ""}]},
	"zahl": {"t": "Ja. … Ja, das stimmt. Ich weiß es seit zwölf Jahren. Ich rechne es jeden Morgen aus, und jeden Morgen baue ich einen Fehler ein. Denn wenn es langsam geht, dann geht es seit zwölf Jahren langsam, und dann habe ich zwölf Jahre lang Leute auf Stühle gesetzt, für nichts. Sie sind die erste Person, die den Fehler nicht höflich übersehen hat.", "do": ["set:int_steht", "set:haus_frei", "quest:haus:3", "xp:450"], "a": [
		{"t": "Dann stehen Sie jetzt auf.", "zu": "steht"}, {"t": "Für wen ist der kleine Löffel?", "wenn": ["weiss_tochter"], "zu": "loeffel"}]},
	"steht": {"t": "(Sie steht auf. Sie ist kleiner, als ihre Stimme klang.) Das Pult ist nicht verschlossen. Nichts hier ist verschlossen, das ist das Geheimnis dieses Hauses. Aber für langsam brauchen Sie auf jedem Stuhl jemanden, der dort sitzen will. Nicht muss. Will. Ich habe es nie geschafft, auch nur einen zu finden. Ich habe allerdings auch nie gefragt.", "a": [{"t": "Ich habe gefragt.", "wenn": ["min:freiwillige:8"], "zu": "gefragt"}, {"t": "Dann frage ich jetzt.", "zu": ""}]},
	"gefragt": {"t": "Und? … (Du nennst sie ihr, einen nach dem anderen. Bei jedem Namen berührt sie einen anderen Knopf an ihrem Kittel, und am Ende reichen die Knöpfe nicht.) So viele. Und keiner hat gefragt, was er dafür bekommt?", "a": [{"t": "Eine hat ein Kissen verlangt.", "wenn": ["sanne_bleibt"], "zu": ""}, {"t": "Keiner.", "zu": ""}]},
	"vierneun": {"t": "Jede Nacht. Ich kann sie Ihnen aufsagen, vorwärts und nach Städten. Ich habe jedem die Hand gehalten, am ersten Tag und am letzten. Glauben Sie nicht, dass Zahlen jemanden kalt machen. Es ist umgekehrt. Man friert, und dann greift man nach einer Zahl.", "do": ["xp:60"], "a": [{"t": "(Nicken.)", "zu": "kern"}]},
	"loeffel": {"t": "Für Klara. Sie war neun. Die Fäden brauchten jemanden, mit dem sie anfangen konnten, jemanden, der sehr ruhig atmet, und ich war die Leiterin, und ich konnte von keiner anderen Mutter verlangen, was ich nicht … Es sollte eine Woche dauern. Ich decke jeden Morgen für sie. Man weiß ja nie.", "do": ["set:weiss_tochter", "set:int_klara", "xp:120"], "a": [
		{"t": "Sie halten den Himmel nicht für achtzig Millionen fest. Sie halten ihn für eine fest.", "zu": "eine"},
		{"t": "Lassen Sie mich versuchen, sie zu wecken.", "zu": "wecken"}]},
	"eine": {"t": "(Lange nichts. Dann, sehr deutlich:) Wenn der Schirm abgeschaltet wird, hört sie auf zu atmen. So steht es in meinen Unterlagen. Ich habe die Unterlagen selbst geschrieben. Seit zwölf Jahren traue ich mich nicht nachzusehen, ob es stimmt.", "do": ["xp:100"], "a": [{"t": "Dann sehe ich nach.", "zu": "wecken"}, {"t": "(Aufstehen.)", "zu": ""}]},
	"wecken": {"t": "Sie haben zwei Hände und beide zittern. Das spricht für Sie. Meine zittern schon lange nicht mehr. … Gehen Sie. Ich drehe mich um. Nein. Ich drehe mich nicht um.", "do": ["set:int_erlaubt"], "a": [{"t": "(Zum Glas gehen.)", "zu": ""}]},
	"recht": {"t": "Das sagen Sie so leicht. Ich habe zwanzig Jahre dafür gebraucht. Dann lassen Sie alles, wie es ist, und fliegen Sie nach Hause. Oder setzen Sie sich zu mir. Ich bin zweiundachtzig. Es wäre gut, wenn jemand da wäre, der die Namen auswendig lernt.", "do": ["set:haus_frei", "set:int_einig", "quest:haus:3"], "a": [{"t": "(Zum Pult sehen.)", "zu": ""}, {"t": "Nein. Es muss anders gehen.", "zu": "kern"}]},
	"platz": {"t": "Hierher? (Sie sieht dich an wie jemand, dem man nach sechsundvierzig Jahren den Mantel abnimmt.) Sie würden es besser machen. Mildere Stühle. Kürzere Schichten. Vielleicht fünfzig Namen statt vierundneunzig. So habe ich auch angefangen. Bitte. Das Pult gehört Ihnen, wenn Sie es wirklich wollen.", "do": ["set:haus_frei", "set:int_platz", "quest:haus:3", "xp:100"], "a": [{"t": "(Zum Pult gehen.)", "zu": ""}]},
	"kampf": {"t": "Ach. Ich hatte so gehofft, wir überspringen das. (Sie drückt keinen Knopf. Sie legt nur den Löffel auf die Untertasse, und auf das kleine Geräusch hin wenden sich alle Helme im Raum.)", "do": ["set:haus_alarm"], "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:haus"]}, {"t": "Halt. Verzeihung. Noch einmal von vorn.", "zu": "kern", "do": ["los:haus_alarm"]}]},
	"allein": {"t": "Das sehe ich. Sie könnten mich vom Stuhl heben, ich wiege dreiundvierzig Kilo. Oder Sie warten, bis ich fertig getrunken habe. … Nein? Gut. Dann hebe ich mich selbst. Drücken Sie, was Sie drücken müssen. Ich sage Ihnen nicht, dass Sie es bereuen werden. Ich weiß es ja nicht. Ich bereue auch, und ich habe nichts gedrückt.", "do": ["set:haus_frei", "quest:haus:3", "xp:160"], "a": [{"t": "(Zum Pult gehen.)", "zu": ""}]},
	"danach": {"t": "Ich sitze hier nur noch. Das Pult steht dort. Ich habe zweimal hingesehen, aus Gewohnheit, und beide Male war es nicht mehr meins.", "a": [{"t": "Für wen ist der kleine Löffel?", "wenn": ["weiss_tochter", "!int_klara"], "zu": "loeffel"}, {"t": "Trinken Sie Ihren Tee.", "zu": ""}]},
	"mutter": {"t": "Sie schläft. Richtig schläft sie, sie schnarcht sogar, sie hat … (Sie kann nicht weitersprechen. Auf ihrem Schoß liegt ein Kopf mit sehr kurzem silbernem Haar.) Machen Sie mit dem Himmel, was Sie wollen. Nur bitte nicht so laut.", "a": [{"t": "(Auf Zehenspitzen gehen.)", "zu": ""}]},
	"leer": {"t": "(Sie hat die Scherben aufgehoben und versucht, die Tasse zusammenzusetzen. Es fehlt ein Stück. Sie sucht es auf dem Boden, in einem Kreis, der immer kleiner wird.)", "a": [{"t": "(Ihr das fehlende Stück geben.)", "zu": ""}, {"t": "(Gehen.)", "zu": ""}]}},
"abholer": {
	"haus": {"t": "Der Weiße sitzt auf einem der Stühle, die Hände auf den Knien, der Helm offen. Hier drinnen muss er nicht suchen. Aus dem Kragen sieht eine sehr alte Frau zur Decke und bewegt die Lippen. Es ist ein Lied. Es geht um einen Bus.", "do": ["set:lore_gesehen", "set:lore_erkannt"], "a": [
		{"t": "Lore? Heinz hat Frühschicht. Er lässt fragen, ob du noch vorn sitzen willst.", "wenn": ["!krause_tot"], "zu": "haus_frei"},
		{"t": "Morgen fährt der Hunderter ans Meer.", "zu": "haus_frei"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"haus_frei": {"t": "»Vorn rechts«, sagt sie, ohne den Kopf zu drehen. »Da zieht es nicht so.« Du findest die zwei Hebel am Rücken, und der Anzug geht auf wie ein Schrank. Sie wiegt fast nichts. Du setzt sie in den Kormoran, vorn rechts, und legst ihr eine Decke um. Als du gehst, summt sie den dritten Vers.", "do": ["set:lore_frei", "set:lore_erkannt", "xp:320", "weg:lore"], "a": [{"t": "(Leise die Tür zumachen.)", "zu": ""}]}},
"anselm": {
	"haus": {"t": "Elf von elf. Ich sitze gut, danke. Sie waren überrascht, dass ich selbst gekommen bin. Ich habe ihnen gesagt, ich hätte die Formulare entworfen. … Du solltest nicht hier sein. Wobei. Das habe ich beim letzten Mal auch gesagt, und da war ich hinterher ganz froh.", "a": [
		{"t": "Steh auf, Anselm. Der Gurt ist nicht verriegelt.", "zu": "haus_frei"}, {"t": "(Weitergehen.)", "zu": ""}]},
	"haus_frei": {"t": "Nicht … (Er sieht auf den Gurt. Er hebt ihn an, mit zwei Fingern, wie einen Topfdeckel.) Oh. Oh, das ist gemein. Das ist wirklich gemein. Ich habe wochenlang sehr würdevoll gelitten.", "do": ["set:anselm_haus", "set:anselm_mit", "xp:160"], "a": [{"t": "Komm. Es gibt Arbeit.", "zu": ""}]},
	"haus2": {"t": "Ich stehe hier nur. Ich übe.", "a": [{"t": "(Nicken.)", "zu": ""}]}},
"kalle": {
	"haus": {"t": "Dit globst du nich. Drei warme Mahlzeiten und 'n Bett, und jeden Morjen frisch jebügelt. Und ick hab die janze Zeit nur an Stulles verkokelte Nudeln jedacht. Bist du … biste meinetwegen hier? Nee. Oder?", "do": ["set:kalle_haus", "xp:100"], "a": [
		{"t": "Auch deinetwegen.", "zu": "haus_ja"}, {"t": "Ich hatte es versprochen.", "wenn": ["kalle_versprochen"], "zu": "haus_ja"}, {"t": "Nein. Aber jetzt bin ich hier.", "zu": "haus_ja"}]},
	"haus_ja": {"t": "(Er wischt sich mit dem gebügelten Ärmel über die Nase und sieht den Ärmel dann erschrocken an.) Also. Ick kenn mich hier aus. Der Koffer mit dem roten Kreuz is offen. Und die Weißen können nüscht sehn, die horchen nur. Wennde rennst, ham se dich. Ick komm mit. Ick kann zwar nüscht, aber ick kann laut sein.", "do": ["set:kalle_mit", "set:kalle_haus"], "a": [{"t": "Laut ist genau, was wir brauchen.", "zu": ""}]},
	"haus2": {"t": "Sach, wenn ick schreien soll. Ick hab mir schon wat überlegt.", "a": [{"t": "Gleich, Kalle.", "zu": ""}]}},
"h_pult": {
	"zu": {"t": "Hunderte Tasten, elf Register, jedes trägt den Namen einer Stadt. Davor sitzt jemand. Sie sieht dich nicht an, aber sie rückt auch nicht zur Seite.", "a": [{"t": "(Erst mit ihr reden.)", "zu": ""}]},
	"erst": {"t": "Elf Register. An jedem hängt ein Pult, an dem du gestanden hast, und eine zweite Leitung, die deinen Hebel aufheben kann. Ein breiter Griff liegt quer über allen. @stationen @freiwillige", "a": [
		{"t": "Alle Leitungen kappen. Was die Städte entschieden haben, gilt. Heute noch.", "zu": "auf"},
		{"t": "Langsam. Tausend Drohnen am Tag, und auf jedem Stuhl jemand, der dort sitzen will.", "wenn": ["min:freiwillige:8"], "zu": "langsam"},
		{"t": "Alles so lassen. Der Himmel bleibt zu.", "zu": "zu_"},
		{"t": "Die Stühle bleiben. Aber ab heute sitze ich an diesem Pult.", "zu": "leitung"},
		{"t": "(Noch einmal durch die Halle gehen.)", "zu": ""}]},
	"auf": {"t": "Heute Nacht noch. Überall, wo ein Hebel auf FREI steht. Die einen werden zum ersten Mal Sterne sehen, und andere werden sie zum letzten Mal sehen, und du wirst nie erfahren, wie viele es waren.", "a": [{"t": "(Den Griff ziehen.)", "zu": "funk", "do": ["set:haus_auf", "quest:haus:9"]}, {"t": "(Die Hand wegnehmen.)", "zu": "erst"}]},
	"langsam": {"t": "Du liest die Namen vor, von Berlin bis Rio, und nach jedem knackt es in der Leitung, und jemand sagt: Hier. Manche sagen es müde, einer singt es. Es wird Jahre dauern. Es wird jeden Tag eine Minute heller.", "a": [{"t": "(Den Griff um eine einzige Raste verschieben.)", "zu": "funk", "do": ["set:haus_langsam", "quest:haus:9", "xp:500"]}, {"t": "(Die Hand wegnehmen.)", "zu": "erst"}]},
	"zu_": {"t": "Dann war es das. Zehn Hebel, zehn Städte, ein langer Flug, und am Ende eine Frau, die besser rechnen konnte. Es ist nicht feige. Es fühlt sich nur so an.", "a": [{"t": "(Den Griff liegen lassen.)", "zu": "funk", "do": ["set:haus_zu", "quest:haus:9"]}, {"t": "Nein.", "zu": "erst"}]},
	"leitung": {"t": "Der Stuhl vor dem Pult ist der einzige im Haus, der nicht rot ist. Er ist grau, und die Armlehnen sind an zwei Stellen blank. Deine Hände passen genau dorthin. Du wirst es besser machen. Das hat sie auch gesagt.", "a": [{"t": "(Dich setzen.)", "zu": "funk", "do": ["set:haus_leitung", "set:ich_stuhl", "quest:haus:9"]}, {"t": "(Stehen bleiben.)", "zu": "erst"}]},
	"funk": {"t": "Als alles getan ist, geht an der Orgel eine kleine grüne Lampe an, die niemand beschriftet hat. Es ist die Leitung nach Tiefhall. Vierzehn Lichtminuten entfernt sitzen zweitausendvierhundert Leute um einen Empfänger und hören, dass jemand atmet.", "a": [
		{"t": "Hier lebt noch jemand. Achtzig Millionen. Man hat es euch verschwiegen. Und mir auch.", "zu": "funk_wahr"},
		{"t": "Hier ist nichts. Bleibt, wo ihr seid.", "zu": "funk_luege"},
		{"t": "Tove? Regen ist laut. Und er riecht.", "zu": "funk_tove"},
		{"t": "(Nichts sagen. Nur atmen.)", "zu": "funk_still"}]},
	"funk_wahr": {"t": "Du sagst alles. Den Rat, die Liste, den Mann auf Kanal 9, zwölf Jahre lang. Es dauert achtundzwanzig Minuten, bis eine Antwort kommen kann. Sie kommt nach neunundzwanzig. Es ist kein Satz. Es ist ein ganzer Saal, der gleichzeitig redet.", "do": ["set:funk_wahr", "xp:200"], "a": [{"t": "(Zuhören.)", "zu": "storch"}]},
	"funk_luege": {"t": "Es ist erstaunlich, wie leicht es geht. Du kennst den Text ja. Du hast ihn dein Leben lang gehört. Achtundzwanzig Minuten später sagt jemand: »Verstanden. Danke, dass ihr es versucht habt.« Dann geht die grüne Lampe aus.", "do": ["set:funk_luege"], "a": [{"t": "(Die Lampe ansehen.)", "zu": "storch"}]},
	"funk_tove": {"t": "Achtundzwanzig Minuten. Dann, ganz nah, eine Kinderstimme: »WUSST ICH'S DOCH! Wie laut? Lauter als die Pumpe? Bringst du mir welchen mit? In einem Glas? Oma Ada weint, aber sie sagt, das ist gut. Wann kommst du?« Und dahinter ein ganzer Saal, der auf einmal gleichzeitig redet.", "do": ["set:funk_wahr", "set:funk_tove", "xp:240"], "a": [{"t": "(Lachen. Und dann nicht mehr nur lachen.)", "zu": "storch"}]},
	"funk_still": {"t": "Sie hören dich atmen, vierzehn Minuten hin, und du hörst sie atmen, vierzehn Minuten her. Dann sagt eine alte Frau: »Du musst nichts sagen. Ich habe es auch nie geschafft.«", "do": ["set:funk_still", "xp:80"], "a": [{"t": "(Weiteratmen.)", "zu": "storch"}]},
	"storch": {"t": "In einem Hangar bei Kourou steht der Storch. Ein Platz, höchstens zwei, und eine Halterung, in die genau ein Erdkasten passt. Er kann einmal fliegen. Wer nimmt ihn?", "do": ["set:weiss_storch"], "a": [
		{"t": "Ich. Mit der Erde.", "wenn": ["hat:erde:1", "!haus_leitung", "!angesteckt"], "zu": "", "do": ["set:flug_du", "ende:welt"]},
		{"t": "Ich. Mit der Erde. Und dann bleibe ich in der Schleuse, bis es vorbei ist.", "wenn": ["hat:erde:1", "!haus_leitung", "angesteckt"], "zu": "", "do": ["set:flug_du", "set:flug_schleuse", "ende:welt"]},
		{"t": "Wen. Sie weiß, was man mit einer Handvoll Erde macht.", "wenn": ["wen_da", "hat:erde:1"], "zu": "bleiben", "do": ["set:flug_wen"]},
		{"t": "Ragna. An ihr kommt keiner vorbei.", "wenn": ["ragna_da", "hat:erde:1"], "zu": "bleiben", "do": ["set:flug_ragna"]},
		{"t": "Anselm. Er soll ihnen ins Gesicht sehen.", "wenn": ["anselm_mit"], "zu": "bleiben", "do": ["set:flug_anselm"]},
		{"t": "Niemand. Nur die Erde, festgeschnallt auf dem Pilotensitz.", "wenn": ["hat:erde:1"], "zu": "bleiben", "do": ["set:flug_leer"]},
		{"t": "Ich. Mit leeren Händen.", "wenn": ["!hat:erde:1", "!haus_leitung"], "zu": "", "do": ["set:flug_du", "set:flug_hungrig", "ende:welt"]},
		{"t": "Niemand. Er bleibt stehen, bis wir alle fliegen können.", "zu": "bleiben", "do": ["set:flug_keiner"]}]},
	"bleiben": {"t": "Und du?", "a": [
		{"t": "Ich bleibe hier. An diesem Pult.", "wenn": ["haus_leitung"], "zu": "", "do": ["ende:welt"]},
		{"t": "Nach Berlin. Da schuldet mir jemand eine Koje mit Fenster.", "wenn": ["!haus_leitung"], "zu": "", "do": ["set:ich_berlin", "ende:welt"]},
		{"t": "Ich setze mich auf einen der Stühle. Auf den, für den sich keiner gemeldet hat.", "wenn": ["haus_langsam"], "zu": "", "do": ["set:ich_stuhl", "ende:welt"]},
		{"t": "Weiter. Der Kormoran hat noch halb voll getankt.", "wenn": ["!haus_leitung"], "zu": "", "do": ["set:ich_weiter", "ende:welt"]}]}}}

## Wenn es langsam hell wird, sieht es in jeder Stadt anders aus
const LANGSAM := {
	"newyork": "In New York wird die Aussicht jeden Tag einen Block weiter. An der Börse handelt man eine Zeit lang mit Sonnenstunden. Dann merken alle, dass sie umsonst sind.",
	"london": "In London stehen die Leute Schlange, um der Reihe nach eine Minute lang in ein helles Fenster zu sehen. Nach zwei Jahren gibt es die Schlange noch, das Fenster braucht keiner mehr.",
	"paris": "In Paris gibt es erst eine Marke für eine Minute, dann eine für zwei. Eines Morgens vergisst Odile, sie auszugeben, und niemand kommt, um sich zu beschweren.",
	"istanbul": "In Istanbul zieht das Licht jeden Tag eine Handbreit weiter über den Bosporus. Beide Linien behaupten, es fahre bei ihnen mit.",
	"kairo": "In Kairo bringt Farouk seine Gruppe jeden Tag um 14 Uhr an dieselbe Stelle und zeigt auf den Boden. Am zweihundertsten Tag liegt dort ein Schatten. Es gibt Trinkgeld.",
	"dubai": "In Dubai meldet Karim-7 jeden Morgen den Wetterbericht: eine Spur schöner. Er hat achtundvierzig Jahre auf diesen Satz gewartet und sagt ihn sehr langsam.",
	"mumbai": "In Mumbai fährt in jeder Dose ein kleiner Spiegel mit. Um halb eins halten ihn alle in den Himmel, jeden Tag ein paar Atemzüge länger. Die Dosen kommen trotzdem pünktlich.",
	"shanghai": "In Shanghai macht Schicht vier jeden Tag eine Minute früher das Licht aus. Nach drei Jahren arbeitet sie am Fenster. Die Nudeln sind besser geworden, sagen alle.",
	"tokio": "In Tokio passen sich die Automaten an. »BITTE SCHAUEN SIE EINE MINUTE NACH OBEN. DANKE.« Im dritten Jahr sagen sie nur noch: »DANKE.«",
	"rio": "In Rio wird die Party jeden Tag eine Minute kürzer, weil am Ende alle still dastehen und nach Osten sehen. Dann geht sie weiter. Es sieht niemand ein, warum nicht."}

# --- Wann es erreichbar ist -----------------------------------------------------------------
static func erreichbar() -> bool: return Spiel.kapitel == 2 and (Spiel.f("haus_einladung") or Spiel.entschieden() >= 6 or Crew.dabei().size() >= 4)

## In wie vielen der elf Staedte sitzt jemand am Pult, der dort sitzen will?
static func freiwillige() -> int:
	var n := 0
	for o: String in Daten.REIHE: if Spiel.f(o + "_bereit") or (Crew.PLATZ.has(o) and Spiel.f(Crew.PLATZ[o][0] + "_bleibt")): n += 1
	if Spiel.flaggen.keys().any(func(k): return (k as String).begins_with("stuhl_") and Spiel.f(k)) or Spiel.f("anselm_mit") or Spiel.f("vierzehn_alex") or Spiel.f("ida_frei"): n += 1
	return n

static func text(t: String) -> String:
	if not t.contains("@"): return t
	var fehlt: int = 10 - Spiel.entschieden(); var n := freiwillige()
	t = t.replace("@stationen", "" if fehlt == 0 else ("Eins der Register ist stumm. Dort warst du nie, und es wird halten." if fehlt == 1 else "%d Register sind stumm. Dort warst du nie, und sie werden halten." % fehlt))
	return t.replace("@freiwillige", "In %d von elf Städten sitzt jemand am Pult, der dort sitzen will. Für einen langsamen Himmel sind acht nötig." % n if n != 1 else "In einer von elf Städten sitzt jemand am Pult, der dort sitzen will. Für einen langsamen Himmel sind acht nötig.")

## Beim Ankommen in einer Stadt: Meldet sich das Haus?
static func ruft() -> String:
	if Spiel.kapitel != 2: return ""
	var n: int = Spiel.entschieden()
	if n >= Daten.REIHE.size() and not Spiel.f("haus_leer"): return "h_leer"
	if n >= 6 and not Spiel.f("haus_ruf2"): return "h_einladung"
	if n >= 3 and not Spiel.f("haus_ruf1"): Spiel.flaggen["viele_geholt"] = Crew.REIHE.any(func(i): return Spiel.f(i + "_geholt")); return "h_ruf"
	return ""

static func beginne(h: Node) -> void: # man ist gerade gelandet
	var k: Karte = h.karte; var n := 0
	for i: String in Crew.dabei(): # wer mitgeflogen ist, steht am Anleger
		if not k.figuren.any(func(f): return f.id == i and not f.tot): var f := k._neu(i, k.freie_zelle(k.marken["start"] + Vector2i(-3 + n % 4 * 2, -2 - n / 4 * 2), k.strippe.zelle), "mit_" + i); f.richtung = randi() % 8; n += 1
	if not Spiel.f("haus_drin"): await h.get_tree().create_timer(1.4).timeout; if is_instance_valid(h.karte) and h.karte.ort == "hausstille" and not h.offen(): h.rede("h_tor", null)

static func helfer() -> Array:
	var r: Array = Crew.dabei().filter(func(i): return Spiel.f(i + "_mit")).slice(0, 4)
	if Spiel.f("kalle_mit"): r.append("kalle")
	if Spiel.f("vierzehn_neu") and not Spiel.f("vesna_tot"): r.append("vesna")
	if Spiel.f("kiel_bleibt") and not Spiel.f("kiel_tot"): r.append("kiel")
	return r

static func nach_kampf(h: Node, sieg: bool) -> void:
	Bosse.raeume(h.karte, "haus"); Spiel.flaggen.erase("haus_alarm")
	if sieg: await Akt2._knoten(h, "h_sieg", "erst"); return
	await h.get_tree().create_timer(2.6).timeout; await h._zu(1.2)
	Spiel.hp = Spiel.max_hp(); var l := Crew.dabei() # einer bleibt zurueck, damit ihr anderen hineinkommt
	if not l.is_empty(): Spiel.flaggen[l[-1] + "_geholt"] = true; Spiel.flaggen.erase(l[-1] + "_mit")
	h.reise_an("hausstille"); h.rede("h_gefasst", null)

# --- Das Ende ----------------------------------------------------------------------------------
static func wirksam() -> bool: return Spiel.f("haus_auf") or Spiel.f("haus_langsam")

## Die ersten Bilder: was mit dem Himmel geschah
static func anfang(n: int, hell: float) -> Array:
	var r: Array = []; var S := Spiel
	if S.f("haus_langsam"): r.append(["hausstille", hell * .5, "Am ersten Tag gehen tausend Drohnen schlafen. Man sieht keinen Unterschied. Am hundertsten Tag wirft in Berlin jemand einen Schatten, erschrickt und lacht dann. Im dritten Jahr trägt niemand mehr eine Maske. An jedem dieser Tage sitzt in elf Städten jemand auf einem Stuhl und steht abends wieder auf."])
	elif S.f("haus_auf") and n >= 4: r.append(["hausstille", hell, "Du ziehst den Griff, und in elf Leitungen wird es still. In derselben Nacht fallen die ersten Drohnen ins Meer, eine nach der anderen, wie Lampen nach einem Fest. Am Morgen kommt etwas über den Horizont, für das die meisten Leute auf der Erde kein Wort haben. Sie halten die Hände davor. Nicht alle überleben diesen Tag."])
	elif S.f("haus_auf"): r.append(["hausstille", 0.0, "Du ziehst den Griff, und in elf Leitungen wird es still. Aber nur %s hatte losgelassen, und die anderen halten so fest, wie du es ihnen gesagt hast. Der Himmel bleibt, wie er ist. Nur gehört er jetzt niemandem mehr." % ("eine Station" if n == 1 else ("keine Station" if n == 0 else "eine Handvoll Stationen"))])
	elif S.f("haus_leitung"): r.append(["hausstille", 0.0, "Der graue Stuhl passt. Du kürzt die Schichten, du lässt Fenster einbauen, du lernst alle Namen. Im zweiten Jahr rechnest du zum ersten Mal nach und findest, dass es aufgeht. Im fünften kommt jemand Junges zur Tür herein, die Schuhe voller Sand, und sagt, du sollst aufstehen. Du stellst eine zweite Tasse hin."])
	elif S.f("haus_zu"): r.append(["hausstille", 0.0, "Du lässt den Griff liegen. Die elf Leitungen bleiben, und die zehn Hebel, die du umgelegt hast, legt nachts jemand leise zurück. Es stirbt niemand an der Sonne. Alles bleibt, wie es ist, und die Leute sagen, das sei doch schon mehr, als man erwarten konnte."])
	var t := ""
	if S.f("tochter_frei"): t = "Klara ist neun und fünfundfünfzig. Sie muss das Laufen neu lernen und findet, dass ihre Mutter zu viel weint. An einem Morgen im Frühling deckt sie selbst den Tisch. Für vier. »Falls jemand kommt«, sagt sie."
	elif S.f("tochter_tot") and S.f("intendantin_tot"): t = "In Haus Stille steht eine Tasse mit einem Sprung auf einem Tisch, der für zwei gedeckt ist. Es kommt niemand mehr, um sie zu spülen."
	elif S.f("tochter_tot"): t = "Die Intendantin bleibt im Haus, als alle anderen gehen. Sie deckt jeden Morgen für zwei. Man kann ihr nicht einmal sagen, dass es falsch ist."
	elif S.f("intendantin_tot"): t = "Man findet in ihrem Kittel ein Heft mit vierundneunzig Namen. Neben jedem steht etwas Kleines: mochte Regen. Pfiff beim Rasieren. Hat nie gefragt."
	elif S.f("int_steht"): t = "Die Intendantin schreibt vierundneunzig Briefe an Leute, die auf die meisten davon nicht mehr antworten können. Den fünfundneunzigsten schreibt sie an ein Glas."
	if S.f("haus_balkon"): t += " Elf alte Leute werden nach Hause geflogen. Einer sitzt in Istanbul auf einem Balkon und sagt drei Tage lang nichts als: Na also."
	if S.f("haus_husten"): t += " Ein Bett in Haus Stille ist leer geblieben. Am Fußende steht eine Nummer, und niemand hat mehr gewusst, zu wem sie gehörte."
	if t != "": r.append(["hausstille", hell * .7, t.strip_edges()])
	return r

## Was aus den Geholten wird, die noch auf den Stuehlen sassen
static func crew(hell: float) -> Array:
	var S := Spiel; var r: Array = []; var sitzt := Crew.REIHE.filter(func(i): return S.f(i + "_geholt") and not S.f(i + "_vomstuhl")).map(func(i): return Crew.NAMEN[i])
	var satz := ""
	if not sitzt.is_empty():
		var wer: String = sitzt[0] if sitzt.size() == 1 else ", ".join(sitzt.slice(0, -1)) + " und " + sitzt[-1]
		satz = "%s %s aus Haus Stille zurück, dünn und sehr leise. Es dauert ein Jahr, bis wieder jemand laut wird. Dann aber richtig." % [wer, "kommt" if sitzt.size() == 1 else "kommen"] if wirksam() or S.f("tochter_frei") else "%s %s in Haus Stille. Die Stühle sind bequem. Der Gurt ist nie verriegelt." % [wer, "sitzt weiter" if sitzt.size() == 1 else "sitzen weiter"]
	var n: int = Crew.REIHE.filter(func(i): return S.f(i + "_da") and not S.f(i + "_tot")).size(); var tisch := ""
	if n >= 8 and S.f("jaro_da"): tisch = "Einmal im Jahr treffen sie sich, alle, die mit der Kranich, der Schwalbe und dem Storch gekommen sind. Sanne zählt durch. Bei elf hört sie auf, auch wenn nur neun am Tisch sitzen. Jaros Stuhl steht am offenen Fenster."
	elif n >= 5: tisch = "Von elf Vögeln sind genug übrig für einen langen Tisch. Man redet viel über die, die fehlen, und Mika schuldet noch immer jemandem einen Pudding." if S.f("mika_da") else "Von elf Vögeln sind genug übrig für einen langen Tisch. Man redet viel über die, die fehlen."
	elif n > 0: tisch = "Elf Vögel sind geflogen. Du hast nicht alle gefunden. An manchen Abenden rufst du auf Kanal 9 die Namen, die fehlen, und wartest eine Minute. Nicht länger."
	else: tisch = "Elf Vögel sind geflogen. Du hast keinen von ihnen gesucht. Man hört sie manchmal noch auf Kanal 9, und dann drehst du leiser."
	r.append(["oberbaum", hell * .6, (satz + " " + tisch).strip_edges()])
	return r

## Das letzte Bild: Tiefhall und du
static func schluss(hell: float) -> Array:
	var S := Spiel; var r: Array = []; var gruen := S.f("flug_du") and not S.f("flug_hungrig") or S.f("flug_wen") or S.f("flug_ragna") or S.f("flug_leer"); var t := ""
	if S.f("flug_schleuse"): t = "Sieben Monate später dockt der Storch in Tiefhall an. Du schiebst den Erdkasten durch die erste Tür und bleibst hinter der zweiten. Tove presst die Hand gegen das Glas, und du presst deine dagegen. »Ist Regen laut?« Du erzählst es ihr, jeden Abend, durch die Scheibe. Im zweiten Jahr misst jemand deinen Atem und findet nichts mehr, was glänzt. Dann geht die Tür auf."
	elif S.f("flug_hungrig"): t = "Sieben Monate später dockt der Storch in Tiefhall an. Du hast alles gesehen und nichts mitgebracht. Niemand macht dir einen Vorwurf. Sie fragen dich jeden Abend, wie es war, und du erzählst es, und die Kojen werden jeden Winter weniger."
	elif S.f("flug_du"): t = "Sieben Monate später dockt der Storch in Tiefhall an. Du trägst den Kasten selbst hinein. Es ist sehr still, als du den Deckel öffnest. Dann beugt sich die Erste vor und riecht daran, und dann der Nächste, eine Schlange von zweitausendvierhundert Leuten, die ganze Nacht. »Das ist Norbert«, sagst du jedes Mal."
	elif S.f("flug_wen"): t = "Wen fliegt allein. Sie redet unterwegs mit dem Kasten. In Tiefhall teilt sie die Handvoll in vier, die vier in sechzehn und schimpft mit jedem, der mit der Ferse zuerst auftritt. Im dritten Jahr gibt es Bohnen. Im vierten beschwert sich jemand darüber, dass es immer Bohnen gibt. Da weint sie ein bisschen."
	elif S.f("flug_ragna"): t = "Ragna fliegt, den Kasten zwischen den Knien, den Pickel griffbereit. Der Rat von Tiefhall empfängt sie an der Schleuse. Man weiß nicht genau, was sie gesagt hat. Der Rat tagt seitdem bei offener Tür. Der Kasten steht in der Mitte, und wer ihn anfasst, wäscht sich vorher die Hände."
	elif S.f("flug_anselm"): t = "Anselm fliegt zurück. Er steht in Tiefhall vor zweitausendvierhundert Leuten und liest ihnen die Liste vor, alle elf Namen, und was er dahinter geschrieben hat. Dann setzt er sich zu den anderen auf den Boden. " + ("In der Halterung ist lebende Erde. Er rührt sie nicht an, er sieht nur zu, wie andere es tun." if S.hat("erde") else "Seine Enkelin setzt sich neben ihn. Das hatte er nicht aufgeschrieben: wovor er selbst Angst hatte.")
	elif S.f("flug_leer"): t = "Der Storch landet in Tiefhall ohne Piloten. Auf dem Sitz ist ein Kasten festgeschnallt, und daran hängt ein Zettel: Der dicke heißt Norbert. Bitte nicht zählen, nur füttern."
	else: t = "Der Storch bleibt in seinem Hangar. " + ("In Tiefhall bauen sie jetzt selbst eins. Es wird hässlich, und es wird Jahre dauern, und jeden Abend um neun fragt jemand auf Kanal 9, wie weit sie sind." if S.f("funk_wahr") else "In Tiefhall wartet man noch eine Weile. Dann hört man auf zu warten, und das Licht in den Hallen wird abends ein wenig früher gelöscht.")
	if S.f("funk_luege") and not S.f("flug_du"): t += " Von den achtzig Millionen steht dort nichts in den Büchern. Du hast es so gesagt, und sie haben dir geglaubt."
	r.append(["tiefhall", hell * .5 if gruen else 0.0, t])
	if S.f("flug_du"): r.append(["alex", hell, "In Berlin hängt ein Anzug an der Garderobe der Nudelbar, geflickt, mit einem Namen auf der Brust, den dort keiner mehr benutzt. Milo passt auf, dass ihn niemand anfasst. »Die Strippe kommt wieder«, sagt er. »Die hat hier noch was hängen.«"])
	elif S.f("haus_leitung"): pass
	elif S.f("ich_stuhl"): r.append(["teufelsberg", hell * .8, "Du sitzt auf dem Stuhl, für den sich keiner gemeldet hat, und schickst jeden Morgen tausend Drohnen nach Hause. Es ist kein schlechter Stuhl. Abends stehst du auf. Das ist der ganze Unterschied: Du stehst auf."])
	elif S.f("ich_weiter"): r.append(["see", hell, "Der Kormoran hebt ab, ohne Ziel, zum ersten Mal. " + ("Kira fragt, wohin. Du sagst: Keine Ahnung. Sie sagt: Endlich. " if not S.f("kira_tot") and not S.f("kira_feind") else "") + "Es gibt noch so viele Leute, die auf Kanal 16 fragen, ob jemand da ist. Einer sollte hinfliegen und Ja sagen."])
	else: r.append(["alex", hell, "Die Koje in der Kugel hat wirklich ein Fenster. " + ("Eines Nachts weckt dich Milo, weil da oben etwas ist. Es sind Punkte, tausende, und einer davon ist rötlich. »Kommst du von da?«, fragt er. Du überlegst lange. »Ich war mal da«, sagst du." if hell > 0.0 else "Man sieht nichts, aber man sieht es von oben. Unten streitet Bolle mit einer Möwe, jemand lacht, jemand hustet. Du hörst sie alle. Du machst das Fenster nicht zu.")])
	return r
