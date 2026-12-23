extends RefCounted
## Mumbai: Die dritte Dose
const STADT := {"nr": 7, "n": "Mumbai", "u": "Bootsstadt unter der zerbrochenen Brücke", "lage": Vector2(72.8, 19.0), "musik": "mumbai", "sonne": Color(1.02, .98, 1.0), "schatten": Color(.80, .77, .90), "leute": "Mumbai"}
const KIRA := "Fünftausend Boten, keine Adressen, keine Fehler. Und ich finde meinen zweiten Handschuh nicht."
const FIGUREN := {
	"anaya": {"n": "Anaya Deshpande", "u": "Vorarbeiterin der Dosenboten", "wer": true, "bild": "anaya_1", "por": "anaya", "grp": "mumbai", "mut": 65, "hp": 46, "ap": 9, "waffe": "messer", "s": [6, 11], "wap": 3, "rw": 1, "fert": 66, "aus": 12, "rs": 0, "flink": 8, "xp": 50, "ton": "treffer", "beute": [["messer", 1, 1], ["tee", 2, 1]]},
	"rao": {"n": "Vikram Rao", "u": "Strombaron", "wer": true, "bild": "rao_4", "por": "rao", "grp": "kabelwoelfe", "feind": ["kabelwoelfe_feind"], "mut": 70, "hp": 72, "ap": 7, "waffe": "pistole", "s": [10, 16], "wap": 4, "rw": 8, "fert": 66, "aus": 4, "rs": 3, "flink": 3, "xp": 170, "ton": "leucht", "beute": [["dose_c", 1, 1], ["leucht", 10, 1], ["tran", 2, 1]]},
	"meera": {"n": "Meera", "u": "Netzflickerin", "wer": true, "bild": "bootsfrau_0", "por": "bootsfrau", "grp": "mumbai", "mut": 35, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 2, 1]]},
	"ismail": {"n": "Ismail", "u": "Brückenwärter", "wer": true, "bild": "ismail_0", "por": "ismail", "grp": "mumbai", "mut": 40, "hp": 38, "ap": 7, "s": [4, 8], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 3, "xp": 15, "beute": [["schrott", 1, 1]]},
	"bootsfrau": {"n": "Bootsfrau", "u": "Mumbai", "bild": "bootsfrau_0", "por": "bootsfrau", "grp": "mumbai", "bummelt": true, "mut": 30, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 1, .6]]},
	"kabelwolf": {"n": "Kabelwolf", "u": "Raos Leute", "bild": "kabelwolf_2", "por": "kabelwolf", "grp": "kabelwoelfe", "feind": ["kabelwoelfe_feind"], "mut": 66, "hp": 44, "ap": 7, "waffe": "haken", "s": [8, 14], "wap": 3, "rw": 2, "fert": 65, "aus": 8, "rs": 2, "flink": 5, "xp": 75, "ton": "blitz", "beute": [["schrott", 1, .6], ["tang", 1, .4]]},
}
const BESETZUNG := {"p1": "anaya", "p2": "rao", "p3": "meera", "p7": "ismail", "p5": "bootsfrau", "p6": "bootsfrau", "g1": "kabelwolf", "g3": "kabelwolf", "g2": "kabelwolf"}
const DINGE := {"dabba": "Verteilertisch", "kasten": "Raos Stromkasten"}
const DIALOGDINGE := {"dabba": "mu_dabba", "kasten": "mu_kasten"}
const WICHTIG := {"dabba": ["quest:mumbai:1", "!dosen_genommen"], "kasten": ["quest:mumbai:1", "!mumbai_zugang"]}
const HINWEISE := {}
const SPRUECHE := {
	"bootsfrau": ["»Mein Boot heißt Haus. Dann finden die Kinder es leichter.«", "»Wenn die Dose um halb eins nicht da ist, ist etwas Schlimmes passiert. Sie war immer da.«", "»Unter uns liegt der Strand. Mein Vater hat da Mais verkauft.«"],
	"kabelwolf": ["»Der Strom gehört Rao. Der Schatten auch.«", "»Fass das Kabel an und du weißt, wie viel Volt es hat.«"]}
const KISTEN := {
	"mumbai/kiste_a": {"n": "Botenkoffer", "drin": [["tee", 2], ["tang", 2]]},
	"mumbai/kiste_b": {"n": "Raos Koffer", "schloss": 58, "diebstahl": "kabelwoelfe", "drin": [["beil2", 1], ["tran", 1]], "geld": 80},
	"mumbai/kiste_c": {"n": "Koffer hinter der Hütte", "drin": [["naegel", 25], ["bolzen", 6]]}}
const LADEN := {"anaya": [["tee", 8], ["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["nagler2", 1], ["klinge2", 1]]}
const STATION := {"zu": "In der Mitte des Pults fehlt eine Sicherung, rund, so breit wie eine Blechdose. Daneben steht mit Kreide: 12:30.", "frei": [["mumbai_zugang"], ["rao_tot"]]}
const QUEST := ["Die dritte Dose", {
	1: "Mumbais Dosenboten haben noch nie etwas falsch zugestellt. Heute ist die Farbe von drei Dosen abgewaschen, und in einer davon steckt die Sicherung von Station 7. Am Verteilertisch stehen sie. Wer bekommt welche: Netzflickerin Meera, Brückenwärter Ismail oder Strombaron Rao?",
	2: "Die Sicherung ist gefunden. Am Pult der Station entscheidest du über den Himmel von Mumbai.",
	9: "Station 7 ist entschieden."}]
const SIEG := {"kabelwoelfe": ["set:mumbai_zugang", "quest:mumbai:2", "xp:120"]}
const START := {
	"anaya": [[["mumbai_zugang", "!mumbai_bereit"], "frei"], [["mumbai_zugang"], "danach"], [["anaya_getroffen"], "wieder"]],
	"rao": [[["mumbai_zugang"], "danach"], [["rao_getroffen"], "wieder"]],
	"meera": [[["meera_satt"], "satt"]],
	"ismail": [[["ismail_satt"], "satt"]],
	"mu_dabba": [[["dosen_genommen"], "leer"]],
	"mu_kasten": [[["mumbai_zugang"], "aus"]]}
const D := {
"anaya": {
	"erst": {"t": "Steh nicht im Weg, steh daneben, da ist auch Platz. Deshpande. Fünftausend Boten, zweihunderttausend Dosen am Tag, ein Fehler auf sechs Millionen. Und heute regnet es Säure auf meinen Tisch und wäscht drei Dosen blank.", "do": ["set:anaya_getroffen", "quest:mumbai:1"], "a": [
		{"t": "Ich suche Station 7.", "zu": "station"},
		{"t": "Woran erkennst du sonst, wem was gehört?", "zu": "zeichen"},
		{"t": "Viel Erfolg.", "zu": ""}]},
	"zeichen": {"t": "Farbe, Strich, Punkt. Aber jede Dose hat auch ein Gewicht, einen Geruch und ein Geräusch. Wer lange genug trägt, weiß Bescheid. Ich trage seit dreißig Jahren. Nur diese drei stehen schon da, seit ich weg war.", "a": [{"t": "Ich suche Station 7.", "zu": "station"}, {"t": "Ich stelle sie zu.", "zu": "auftrag"}]},
	"station": {"t": "Die unter der Brücke? Da fehlt die Sicherung. Mein Vorgänger hat sie versteckt, damit Rao nicht drankommt. Wo versteckt ein Dosenbote etwas? Eben. Sie wandert seit zwanzig Jahren jeden Tag durch die Stadt, in einer Dose. Heute in einer von diesen dreien.", "a": [
		{"t": "Kann man sie nicht einfach aufmachen?", "zu": "aufmachen"}, {"t": "Ich stelle sie zu.", "zu": "auftrag"}]},
	"aufmachen": {"t": "Das Mittagessen fremder Leute? Bist du … Nein. Man stellt zu, dann öffnet der Empfänger, dann darf man fragen. So geht das. So ging das immer, auch als das Wasser kam.", "a": [{"t": "Dann stelle ich sie zu.", "zu": "auftrag"}]},
	"auftrag": {"t": "Du? Na gut. Meera sitzt bei den Hütten im Westen, Ismail am Anleger, und die dritte geht an Rao, so ungern ich das sage. Auch Rao isst. Nimm die Dosen vom Tisch, riech, heb, hör hin. Und wehe, eine ist falsch.", "a": [{"t": "Keine wird falsch.", "zu": ""}]},
	"wieder": {"t": "Es ist zwölf Uhr zwölf. Ich sage das ganz ohne Druck.", "a": [
		{"t": "Alle drei sind zugestellt.", "wenn": ["meera_satt", "ismail_satt", "rao_satt"], "zu": "fertig"},
		{"t": "Woran erkennst du, wem was gehört?", "wenn": ["!dosen_genommen"], "zu": "zeichen"},
		{"t": "Hast du etwas für mich?", "zu": "", "do": ["laden:anaya"]},
		{"t": "Kann ich mich kurz setzen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Bin unterwegs.", "zu": ""}]},
	"ruhe": {"t": "Kurz. Trink einen Tee, dann weiter. Niemand hier setzt sich vor halb eins.", "do": ["heile"], "a": [{"t": "Danke.", "zu": ""}]},
	"fertig": {"t": "Zwölf Uhr neunundzwanzig. Drei Dosen ohne Zeichen, kein Fehler. Weißt du was? Die Mütze gehört dir, wenn du willst. Und die Sicherung auch, Rao hat sie wütend auf den Steg geworfen, weil sie nicht schmeckt.", "do": ["set:mumbai_zugang", "set:mumbai_bereit", "quest:mumbai:2", "xp:290", "gib:nagler2:1"], "a": [{"t": "Kannst du die Stadt vor einem Sturm warnen?", "zu": "netz"}]},
	"netz": {"t": "Fünftausend Boten, zweihunderttausend Türen. Gib mir einen Zettel pro Dose. Bis halb eins weiß es jeder.", "a": [{"t": "Unglaublich.", "zu": ""}]},
	"frei": {"t": "Du hast die Sicherung. Nicht auf meinem Weg, aber du hast sie. Und jetzt?", "a": [
		{"t": "Vielleicht kommt Sturm. Kannst du alle warnen?", "zu": "warnung"},
		{"t": "Hast du etwas für mich?", "zu": "", "do": ["laden:anaya"]}, {"t": "Jetzt denke ich nach.", "zu": ""}]},
	"warnung": {"t": "Ein Zettel in jede Dose, zweihunderttausend Stück. Bis halb eins weiß es jeder.", "do": ["set:mumbai_bereit", "xp:80"], "a": [{"t": "Unglaublich.", "zu": ""}]},
	"danach": {"t": "Halb eins. Hörst du das? Die ganze Stadt macht gleichzeitig einen Deckel auf.", "a": [
		{"t": "Hast du etwas für mich?", "zu": "", "do": ["laden:anaya"]}, {"t": "Schönes Geräusch.", "zu": ""}]}},
"mu_dabba": {
	"erst": {"t": "Drei Blechdosen ohne Farbe. Die erste ist leicht und riecht nach Limette und Fisch. Die zweite ist schwer, darin klappert es, sie riecht nach Maschinenöl und Kardamom. Die dritte ist warm, riecht nach viel Butter, und unten klebt ein Etikett: KEINE ZWIEBELN!!!", "a": [
		{"t": "Alle drei mitnehmen.", "wenn": ["anaya_getroffen"], "zu": "genommen"},
		{"t": "Erst mit der Frau am Tisch reden.", "zu": ""}]},
	"genommen": {"t": "Drei Dosen, drei Leute. Meera flickt Netze, Ismail hält die Brücke in Schuss, Rao hält sich für wichtig.", "do": ["set:dosen_genommen", "gib:dose_a:1", "gib:dose_b:1", "gib:dose_c:1"], "a": [{"t": "Losgehen.", "zu": ""}]},
	"leer": {"t": "Der Tisch ist schon wieder voll. Andere Dosen, andere Farben, dasselbe Tempo.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"meera": {
	"erst": {"t": "Vorsicht, Nadel. Bist du von Anaya? Meine Dose ist sonst um zwölf hier. Ich mag nichts Schweres, ich sitze ja den ganzen Tag.", "a": [
		{"t": "Hier, die leichte mit Limette und Fisch.", "wenn": ["hat:dose_a:1"], "zu": "ja"},
		{"t": "Hier, die schwere, die klappert.", "wenn": ["hat:dose_b:1"], "zu": "nein"},
		{"t": "Hier, die warme mit Butter.", "wenn": ["hat:dose_c:1"], "zu": "nein"},
		{"t": "Ich komme gleich wieder.", "zu": ""}]},
	"ja": {"t": "Limette! Von meiner Schwester, sie legt immer zu viel hinein. Genau richtig. Sag Anaya, sie soll sich nicht so aufregen.", "do": ["nimm:dose_a:1", "set:meera_satt", "xp:50", "gib:fisch:2"], "a": [{"t": "Guten Appetit.", "zu": ""}]},
	"nein": {"t": "Das ist nicht meine. Schau, die hält ja kaum einer hoch, oder sie trieft. Meine riecht nach Zuhause.", "a": [{"t": "Entschuldigung. Moment.", "zu": "erst"}]},
	"satt": {"t": "Zu viel Limette. Wie immer. Wunderbar.", "a": [{"t": "Bis bald.", "zu": ""}]}},
"ismail": {
	"erst": {"t": "Hörst du das Knacken? Das ist Seil vierzehn, das macht das immer. Ich ziehe hier seit Jahren die Schrauben nach. Anaya schickt mir mit dem Essen immer das Werkzeug mit, das ich am Tag davor vergessen habe.", "a": [
		{"t": "Hier, die leichte mit Limette und Fisch.", "wenn": ["hat:dose_a:1"], "zu": "nein"},
		{"t": "Hier, die schwere, die klappert.", "wenn": ["hat:dose_b:1"], "zu": "ja"},
		{"t": "Hier, die warme mit Butter.", "wenn": ["hat:dose_c:1"], "zu": "nein"},
		{"t": "Ich komme gleich wieder.", "zu": ""}]},
	"ja": {"t": "Kardamomreis und mein Siebzehner! Ich habe ihn überall gesucht. Danke. Die Brücke dankt auch, aber leise.", "do": ["nimm:dose_b:1", "set:ismail_satt", "xp:50", "gib:schrott:2"], "a": [{"t": "Gern geschehen.", "zu": ""}]},
	"nein": {"t": "Riecht gut, ist aber nicht meine. In meiner müsste es klappern.", "a": [{"t": "Entschuldigung. Moment.", "zu": "erst"}]},
	"satt": {"t": "Seil vierzehn ist jetzt fest. Es knackt trotzdem. Ich glaube, es mag mich.", "a": [{"t": "Bestimmt.", "zu": ""}]}},
"rao": {
	"erst": {"t": "Wer leuchtet, zahlt. Wer zahlt, leuchtet. Rao. Jede Lampe auf diesem Wasser hängt an meinem Kasten. Sie sind neu, also: Was brauchen Sie, und wie viel haben Sie?", "do": ["set:rao_getroffen", "quest:mumbai:1"], "a": [
		{"t": "Ihr Mittagessen.", "wenn": ["dosen_genommen", "!rao_satt"], "zu": "essen"},
		{"t": "Ich suche die Sicherung von Station 7.", "zu": "sicherung"},
		{"t": "Nichts. Schöne Lampen.", "zu": ""}]},
	"essen": {"t": "Endlich. Wehe, da sind Zwiebeln drin.", "a": [
		{"t": "Hier, die leichte mit Limette und Fisch.", "wenn": ["hat:dose_a:1"], "zu": "nein"},
		{"t": "Hier, die schwere, die klappert.", "wenn": ["hat:dose_b:1"], "zu": "nein"},
		{"t": "Hier, die warme mit Butter.", "wenn": ["hat:dose_c:1"], "zu": "ja"},
		{"t": "Moment, bitte.", "zu": ""}]},
	"nein": {"t": "Was ist das? Das ist Essen für Leute, die arbeiten. Wo ist meins?", "a": [{"t": "Ein Versehen. Moment.", "zu": "essen"}]},
	"ja": {"t": "Butter. Keine Zwiebeln. Und was ist … Au! Mein Zahn! Da steckt Metall drin! Welcher Trottel kocht mit Sicherungen? Weg damit!", "do": ["nimm:dose_c:1", "set:rao_satt", "xp:60"], "a": [{"t": "Das gebe ich so weiter.", "zu": ""}]},
	"sicherung": {"t": "Ach. Sie auch. Zwanzig Jahre lasse ich danach suchen. Mit Station 7 gehört mir nicht nur jede Lampe, sondern auch jeder Schatten. Arbeiten Sie für mich, dann fällt für Sie eine Straße ab.", "a": [
		{"t": "Und wenn die Sonne kommt, wer zahlt dann noch für Lampen? Verkaufen Sie jetzt Schatten.", "probe": ["reden", 64], "zu": "schatten", "nein": "ausgelacht"},
		{"t": "Ihre Lampen gehen jetzt aus. (Kampf)", "zu": "", "do": ["kampf:kabelwoelfe"]},
		{"t": "Ich überlege es mir.", "zu": ""}]},
	"ausgelacht": {"t": "Die Sonne! Hahaha. Haben Sie die auf Lager?", "a": [{"t": "Bald.", "zu": ""}]},
	"schatten": {"t": "Schatten. Pro Quadratmeter. Mit Aufschlag um die Mittagszeit. Sie sind ein furchtbarer Mensch, ich mag Sie. Meine Leute haben heute früh den Boden dieser Dosen durchleuchtet. Nehmen Sie das Ding und machen Sie Sonne.", "do": ["set:mumbai_zugang", "quest:mumbai:2", "xp:240"], "a": [{"t": "Mal sehen.", "zu": ""}]},
	"wieder": {"t": "Sie stehen in meinem Licht. Das kostet.", "a": [
		{"t": "Ihr Mittagessen.", "wenn": ["dosen_genommen", "!rao_satt"], "zu": "essen"},
		{"t": "Ich suche die Sicherung von Station 7.", "zu": "sicherung"},
		{"t": "Bin schon weg.", "zu": ""}]},
	"danach": {"t": "Schirme. Ich brauche Schirme. Zehntausend Stück. Lassen Sie mich rechnen.", "a": [{"t": "Viel Spaß.", "zu": ""}]}},
"mu_kasten": {
	"erst": {"t": "Ein Schrank voller Schalter, aus dem hundert Kabel wachsen. Ganz unten eine Leitung ohne Zähler, sauber isoliert. Sie führt zur Brücke.", "do": ["quest:mumbai:1"], "a": [
		{"t": "Die Leitung zur Station umlegen, an der Sicherung vorbei.", "probe": ["hacken", 62], "zu": "um", "nein": "nein"},
		{"t": "Von Hand überbrücken.", "probe": ["mechanik", 62], "zu": "um", "nein": "schlag"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Der Kasten verlangt eine Zahlung, um dir zu sagen, dass du keinen Zugriff hast.", "a": [{"t": "Unverschämt.", "zu": ""}]},
	"schlag": {"t": "Zweihundertdreißig Volt sagen Guten Tag.", "a": [{"t": "Guten Tag.", "zu": ""}]},
	"um": {"t": "Du findest eine Leitung, die nie jemand bezahlt hat, und legst sie um. Unter der Brücke geht ein Pult an. Die Sicherung kann weiter Mittagessen ausliefern.", "do": ["set:mumbai_zugang", "quest:mumbai:2", "xp:240"], "a": [{"t": "Schranktür zu.", "zu": ""}]},
	"aus": {"t": "Der Kasten summt. Einer der hundert Zähler läuft rückwärts.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Mumbai liegt in jeder Dose ein Zettel, und um halb eins ist die ganze Stadt in Sicherheit. Der Sturm kommt um eins. Am nächsten Tag ist wieder keine Dose falsch, und auf allen Deckeln liegt Licht.",
	"offen": "In Mumbai kommt um halb eins zum ersten Mal keine Dose. Da wissen alle, dass etwas Schlimmes passiert ist.",
	"zu": "In Mumbai leuchten die Lampen, und wer leuchtet, zahlt. Um halb eins macht die ganze Stadt einen Deckel auf."}
