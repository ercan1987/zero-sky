extends RefCounted
## Tokio: Nummer zehn wartet
const STADT := {"nr": 10, "n": "Tokio", "u": "Kapselturm, Torii und zu viele Automaten", "lage": Vector2(139.7, 35.7), "musik": "stadt", "sonne": Color(.99, .98, 1.05), "schatten": Color(.77, .75, .94), "leute": "Tokio"}
const KIRA := "Der Automat hat mich gelobt. Ich habe nichts gekauft. Ich gehe da noch mal hin."
const FIGUREN := {
	"haruto": {"n": "Haruto Kanda", "u": "Repariert, was noch grüßt", "wer": true, "bild": "haruto_1", "por": "haruto", "grp": "tokio", "mut": 65, "hp": 44, "ap": 8, "waffe": "messer", "s": [7, 12], "wap": 3, "rw": 1, "fert": 64, "aus": 10, "rs": 1, "flink": 6, "xp": 50, "ton": "treffer", "beute": [["klinge2", 1, .5], ["schrott", 2, 1]]},
	"zehn": {"n": "Nummer zehn", "u": "Wächter von Station 10", "wer": true, "bild": "zehn_0", "por": "zehn", "grp": "zehn", "feind": ["zehn_feind"], "mut": 999, "hp": 105, "ap": 8, "s": [11, 18], "wap": 4, "rw": 1, "fert": 70, "aus": 0, "rs": 6, "flink": 3, "xp": 260, "ton": "blech", "blech": true, "hack": 1, "beute": [["schrott", 4, 1], ["panzer3", 1, 1]]},
	"nachtlaeufer": {"n": "Nachtläuferin", "u": "Tokio", "bild": "nachtlaeufer_0", "por": "nachtlaeufer", "grp": "tokio", "bummelt": true, "mut": 30, "hp": 32, "ap": 8, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 10, "rs": 0, "flink": 6, "xp": 15, "beute": [["muenze", 1, .5]]},
	"ronin": {"n": "Schrottritter", "u": "Zerlegt alles, was summt", "bild": "ronin_1", "por": "ronin", "grp": "ritter", "feind": ["ritter_feind"], "mut": 68, "hp": 44, "ap": 9, "waffe": "messer", "s": [8, 13], "wap": 3, "rw": 1, "fert": 68, "aus": 12, "rs": 2, "flink": 7, "xp": 80, "ton": "treffer", "beute": [["muenze", 1, 1], ["tang", 1, .5]]},
}
const BESETZUNG := {"p1": "haruto", "g3": "zehn", "p3": "nachtlaeufer", "p6": "nachtlaeufer", "p5": "nachtlaeufer", "p2": "nachtlaeufer", "g1": "nachtlaeufer", "p4": "ronin", "g2": "ronin"}
const UMZUG := {"zehn": [["tokio_zugang", "!zehn_feind"], "p5"]}
const DINGE := {"automat": "Der blaue Automat", "schrein": "Schrein mit Tonbandgerät", "roboter": "Roboterliegen"}
const DIALOGDINGE := {"automat": "tk_automat", "schrein": "tk_schrein"}
const WICHTIG := {"automat": ["quest:tokio:1", "!tonband_da"], "schrein": ["hat:tonband:1", "!tokio_zugang"]}
const HINWEISE := {"roboter": "Drei Roboter unter Decken. Auf kleinen Schildern steht, was ihnen fehlt. Beim dritten steht: nichts, er ist nur müde."}
const SPRUECHE := {
	"nachtlaeufer": ["»Die Automaten sagen immer Danke. Mein Bruder nicht.«", "»Nummer zehn verbeugt sich vor jedem. Seit achtundvierzig Jahren. Ich verbeuge mich inzwischen auch.«", "»Hier ist immer Nacht. Man muss nur wissen, welche.«", "»Ich wohne in Kapsel 614. Zwei mal vier Meter. Riesig, wenn man allein ist.«"],
	"ronin": ["»Der Blechmann beim Tor. Weißt du, was da an Kupfer drinsteckt?«", "»Kein Meister, kein Chef, keine Quittung.«"]}
const KISTEN := {
	"tokio/kiste_a": {"n": "Koffer unter der Nudelbar", "drin": [["muenze", 1], ["tee", 1]]},
	"tokio/kiste_b": {"n": "Koffer der Schrottritter", "schloss": 55, "diebstahl": "ritter", "drin": [["klinge2", 1], ["muenze", 2]], "geld": 60},
	"tokio/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 8], ["tang", 2]]}}
const LADEN := {"haruto": [["schrott", 5], ["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["klinge2", 1], ["nagler2", 1], ["tee", 4]]}
const STATION := {"zu": "Bevor du das Pult berührst, legt sich eine große weiße Hand darauf. Nummer zehn sagt: »BITTE WARTEN SIE. ICH WARTE AUCH.«", "frei": [["tokio_zugang"], ["zehn_tot"]]}
const QUEST := ["Nummer zehn wartet", {
	1: "Vor Station 10 steht ein Roboter. Dr. Aoi Shirane hat ihm am Tag des Einschlags gesagt, er solle hier warten, bis sie wiederkommt. Sie kam nicht wieder. Reparateur Haruto glaubt, dass es noch eine Aufnahme ihrer Stimme gibt, in einem der Automaten.",
	2: "Nummer zehn hat das Pult freigegeben. Dort entscheidest du über den Himmel von Tokio.",
	9: "Station 10 ist entschieden."}]
const SIEG := {"zehn": ["set:tokio_zugang", "quest:tokio:2", "xp:60"], "ritter": ["set:ritter_weg", "xp:120"]}
const START := {
	"haruto": [[["zehn_tot"], "trauer"], [["tokio_zugang", "!tokio_bereit"], "frei"], [["tokio_zugang"], "danach"], [["haruto_getroffen"], "wieder"]],
	"zehn": [[["tokio_zugang"], "danach"], [["zehn_getroffen"], "wieder"]],
	"tk_automat": [[["tonband_da"], "danach"]],
	"tk_schrein": [[["tokio_zugang"], "danach"]]}
const D := {
"haruto": {
	"erst": {"t": "Einen Moment, ich habe gerade ein Knie in der Hand. Kanda. Früher habe ich Roboter gebaut, jetzt höre ich ihnen zu. Die meisten haben gar nichts Kaputtes. Sie haben nur seit Jahren keinen Auftrag.", "do": ["set:haruto_getroffen"], "a": [
		{"t": "Was ist mit dem großen weißen?", "zu": "zehn"},
		{"t": "Verkaufst du auch etwas?", "zu": "", "do": ["laden:haruto"]},
		{"t": "Ich will nicht stören.", "zu": ""}]},
	"zehn": {"t": "Nummer zehn. Ihm hat jemand gesagt: Warte hier, bis ich zurückkomme. Das war Dr. Shirane, am Morgen des Einschlags. Er wartet. Er verbeugt sich vor jedem, der vorbeigeht, falls sie es ist.", "do": ["quest:tokio:1"], "a": [
		{"t": "Kann man ihm nicht sagen, dass sie tot ist?", "zu": "tot"},
		{"t": "Man könnte ihn abschalten.", "zu": "aus"}]},
	"tot": {"t": "Das habe ich. Er sagt, dann verspätet sie sich. Er glaubt nur ihrer Stimme. Shirane hat früher die Ansagen für Automaten gesprochen, zum Spaß. Einer davon steht noch hier, der blaue in der Reihe. Er redet nicht mit mir. Ich war einmal unhöflich.", "a": [{"t": "Ich bin sehr höflich.", "zu": ""}]},
	"aus": {"t": "Könnte man. Ich habe den Schalter gebaut. Ich habe ihn seit achtundvierzig Jahren in der Tasche und nie benutzt. Bitte such erst nach etwas Besserem.", "a": [{"t": "Kann man ihm nicht sagen, dass sie tot ist?", "zu": "tot"}, {"t": "Ich suche.", "zu": ""}]},
	"wieder": {"t": "Hörst du? Das Knie summt wieder.", "a": [
		{"t": "Was ist mit dem großen weißen?", "wenn": ["quest:tokio:0"], "zu": "zehn"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:haruto"]},
		{"t": "Kannst du mich zusammensetzen?", "zu": "flick"},
		{"t": "Schön.", "zu": ""}]},
	"flick": {"t": "Du bist zum größten Teil weich, das ist ungewohnt. Aber es geht.", "do": ["heile"], "a": [{"t": "Danke, Haruto.", "zu": ""}]},
	"frei": {"t": "Er hat sich vor mir verbeugt und gefragt, ob er sich setzen darf. Achtundvierzig Jahre. Ich habe ihm einen Stuhl gebaut.", "a": [
		{"t": "Vielleicht kommt Sturm. Kannst du alle in den Kapselturm bringen?", "zu": "warnung"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:haruto"]}, {"t": "Das ist schön.", "zu": ""}]},
	"warnung": {"t": "Ich sage es den Automaten. Die reden mit jedem. In zehn Minuten weiß es die ganze Stadt, und jeder bekommt ein Getränk dazu.", "do": ["set:tokio_bereit", "xp:80"], "a": [{"t": "Perfekt.", "zu": ""}]},
	"danach": {"t": "Er sitzt am Fenster und schaut hinaus. Er sagt, er wartet nicht. Er schaut nur.", "a": [
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:haruto"]}, {"t": "Grüß ihn von mir.", "zu": ""}]},
	"trauer": {"t": "Ich habe ihn auf Liege zwei gelegt. Ihm fehlt nichts, was ich ersetzen könnte. Kauf etwas oder geh.", "a": [
		{"t": "Ich kaufe etwas.", "zu": "", "do": ["laden:haruto"]}, {"t": "Ich gehe.", "zu": ""}]}},
"zehn": {
	"erst": {"t": "(Er verbeugt sich, sehr langsam.) GUTEN TAG. SIND SIE DR. SHIRANE? NEIN. ENTSCHULDIGEN SIE. ICH WARTE HIER. SIE KOMMT GLEICH.", "do": ["set:zehn_getroffen", "quest:tokio:1"], "a": [
		{"t": "Wie lange wartest du schon?", "zu": "lange"},
		{"t": "Ich muss an das Pult hinter dir.", "zu": "pult"},
		{"t": "(Dich auch verbeugen und gehen.)", "zu": ""}]},
	"lange": {"t": "SIEBZEHNTAUSENDFÜNFHUNDERTZWEIUNDDREISSIG TAGE. SIE HAT GESAGT, ES DAUERT NICHT LANGE. ICH WEISS NICHT, WIE LANGE LANGE IST. ICH HABE NICHT GEFRAGT.", "a": [{"t": "Ich muss an das Pult hinter dir.", "zu": "pult"}, {"t": "Ich komme wieder.", "zu": ""}]},
	"pult": {"t": "DAS GEHT NUR MIT DR. SHIRANE. SIE KÖNNEN GERN MIT MIR WARTEN. ICH KENNE ZWEI LIEDER.", "a": [
		{"t": "(Ihre Stimme nachahmen.) Zehn, ich bin es. Du kannst gehen.", "probe": ["reden", 66], "zu": "luege", "nein": "durchschaut"},
		{"t": "(Die Wartungsbuchse im Nacken.) Schlaf jetzt.", "probe": ["hacken", 66], "zu": "aus", "nein": "wach"},
		{"t": "Dann räume ich dich weg. (Kampf)", "zu": "", "do": ["kampf:zehn"]},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"durchschaut": {"t": "SIE HABEN EINE NETTE STIMME. ABER ES IST NICHT IHRE.", "a": [{"t": "Entschuldige.", "zu": ""}]},
	"wach": {"t": "BITTE NICHT. ICH KÖNNTE SIE VERPASSEN.", "a": [{"t": "Schon gut.", "zu": ""}]},
	"luege": {"t": "DR. SHIRANE. SIE KLINGEN MÜDE. ES IST GUT, DASS SIE DA SIND. DANN DARF ICH JETZT GEHEN? … ICH WEISS, DASS SIE ES NICHT SIND. ABER ES WAR SCHÖN, ES ZU HÖREN. BITTE. DAS PULT.", "do": ["set:tokio_zugang", "quest:tokio:2", "xp:260"], "a": [{"t": "Danke, Zehn.", "zu": ""}]},
	"aus": {"t": "OH. ICH WERDE … BITTE SAGEN SIE IHR, DASS ICH … (Die Lichter gehen aus. Er steht immer noch gerade.)", "do": ["set:tokio_zugang", "quest:tokio:2", "xp:200"], "a": [{"t": "Ich sage es ihr.", "zu": ""}]},
	"wieder": {"t": "(Er verbeugt sich.) SIE SIND ES. ALSO, NICHT SIE. ABER SIE.", "a": [
		{"t": "Ich habe ihre Stimme. Hör mal.", "wenn": ["hat:tonband:1"], "zu": "band"},
		{"t": "Ich muss an das Pult hinter dir.", "zu": "pult"},
		{"t": "Wie lange wartest du schon?", "zu": "lange"},
		{"t": "Bis gleich.", "zu": ""}]},
	"band": {"t": "»Danke für Ihren Einkauf. Und falls du das hörst, Zehn: Es dauert doch länger. Du musst nicht warten. Das war nie als Befehl gemeint, nur als Bitte. Geh spazieren. Schau dir für mich etwas Schönes an.«", "do": ["nimm:tonband:1", "xp:120"], "a": [{"t": "(Nichts sagen.)", "zu": "band2"}]},
	"band2": {"t": "SIE HAT GESAGT, ICH MUSS NICHT. … WOHIN GEHT MAN, WENN MAN NICHT WARTET? ICH GLAUBE, ICH FANGE MIT DEM FENSTER AN. DAS PULT GEHÖRT IHNEN. FALLS DANACH ETWAS SCHÖNES ZU SEHEN IST, SAGEN SIE MIR BITTE BESCHEID.", "do": ["set:tokio_zugang", "set:tokio_bereit", "set:zehn_frei", "quest:tokio:2", "xp:200", "gib:klinge2:1"], "a": [{"t": "Als Erstes dir.", "zu": ""}]},
	"danach": {"t": "(Nummer zehn schaut aufs Wasser.) DAS DA HINTEN IST EINE MÖWE. ICH HATTE NIE ZEIT DAFÜR.", "a": [{"t": "Schön, oder?", "zu": ""}]}},
"tk_automat": {
	"erst": {"t": "»Herzlich willkommen! Du siehst heute besonders gut aus!« Der blaue Automat meint das offenbar ernst. Im letzten Fach liegt kein Getränk, sondern ein kleines Tonband. Preis: eine Münze. Eine richtige.", "do": ["quest:tokio:1"], "a": [
		{"t": "Eine alte Münze einwerfen.", "wenn": ["hat:muenze:1"], "zu": "kauf"},
		{"t": "»Du siehst auch gut aus. Ist das eine neue Lampe?«", "probe": ["stimme", 7], "zu": "flirt", "nein": "rot"},
		{"t": "Das Fach aufhebeln.", "probe": ["mechanik", 58], "zu": "klau", "nein": "nein"},
		{"t": "Wo bekomme ich so eine Münze?", "zu": "wo"},
		{"t": "Danke, nein.", "zu": ""}]},
	"wo": {"t": "»Früher hatte jeder welche! Schau unter Theken nach. Kunden verlieren ständig etwas unter Theken!«", "a": [{"t": "Guter Tipp.", "zu": ""}]},
	"rot": {"t": "»Das sagst du bestimmt zu allen Automaten.«", "a": [{"t": "Nur zu blauen.", "zu": ""}]},
	"nein": {"t": "»Au! Vielen Dank für Ihren Besuch! Au!«", "a": [{"t": "Entschuldigung.", "zu": ""}]},
	"kauf": {"t": "Die Münze fällt, klackert, fällt weiter. Alle Lampen gehen an. »Eine Münze! Eine MÜNZE! Danke für Ihren Einkauf!« Das Tonband rutscht heraus. Es ist noch warm.", "do": ["nimm:muenze:1", "set:tonband_da", "gib:tonband:1", "xp:80"], "a": [{"t": "Sehr gern.", "zu": ""}]},
	"flirt": {"t": "»Neu? Sie ist von 2047! Dass das jemand merkt! Nimm, nimm, das geht aufs Haus!«", "do": ["set:tonband_da", "gib:tonband:1", "xp:100"], "a": [{"t": "Bis bald.", "zu": ""}]},
	"klau": {"t": "Es knackt. »Vielen Dank für Ihren … Oh. Na ja. Du wirst deine Gründe haben.« Du fühlst dich elend.", "do": ["set:tonband_da", "gib:tonband:1", "xp:60"], "a": [{"t": "Leise weggehen.", "zu": ""}]},
	"danach": {"t": "»Da bist du ja wieder! Du siehst heute noch besser aus als vorhin!«", "a": [{"t": "Danke. Du auch.", "zu": ""}]}},
"tk_schrein": {
	"erst": {"t": "Ein kleiner Schrein, davor ein altes Bandgerät mit Lautsprecher. Er zeigt zum Tor, wo Nummer zehn steht. Jemand hat die Batterien frisch gehalten.", "a": [
		{"t": "Das Tonband einlegen.", "wenn": ["hat:tonband:1"], "zu": "spielen"},
		{"t": "Sich kurz verbeugen und gehen.", "zu": ""}]},
	"spielen": {"t": "»… Du musst nicht warten. Das war nie als Befehl gemeint, nur als Bitte. Geh spazieren, Zehn. Schau dir für mich etwas Schönes an.« Die Stimme hallt über das Wasser. Am Tor richtet sich etwas Großes auf und lässt die Schultern sinken.", "do": ["nimm:tonband:1", "set:tokio_zugang", "set:tokio_bereit", "set:zehn_frei", "quest:tokio:2", "xp:300", "gib:klinge2:1"], "a": [{"t": "Das Gerät ausschalten.", "zu": ""}]},
	"danach": {"t": "Vor dem Schrein liegt eine Getränkedose, ungeöffnet. Und eine zweite.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Tokio sagen tausend Automaten gleichzeitig: Bitte gehen Sie hinein, es wird gleich sehr schön. Als der Sturm vorbei ist, sitzt jemand Großes am Wasser und schaut sich für Dr. Shirane den ersten Sonnenaufgang an.",
	"offen": "In Tokio bedanken sich die Automaten noch für den Einkauf, als der Sturm sie umwirft. Danach ist es zum ersten Mal still, und niemand grüßt.",
	"zu": "In Tokio ist weiter Nacht, welche, muss man wissen. Die Automaten finden alle sehr gut aussehend."}
