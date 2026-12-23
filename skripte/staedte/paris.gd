extends RefCounted
## Paris: Licht auf Marken
const STADT := {"nr": 3, "n": "Paris", "u": "Der Eiffelturm auf drei Beinen", "lage": Vector2(2.35, 48.85), "musik": "paris", "sonne": Color(1.02, .99, 1.02), "schatten": Color(.80, .76, .90), "leute": "Paris"}
const KIRA := "Es riecht nach Brot. Richtigem Brot. Wenn du jetzt eine Rede hältst, verpasse ich das."
const FIGUREN := {
	"odile": {"n": "Odile Garance", "u": "Präfektin des Lichts", "wer": true, "bild": "odile_4", "por": "odile", "grp": "lichtgarde", "feind": ["lichtgarde_feind"], "mut": 70, "hp": 56, "ap": 8, "waffe": "pistole", "s": [9, 15], "wap": 4, "rw": 8, "fert": 70, "aus": 12, "rs": 2, "flink": 7, "xp": 160, "ton": "leucht", "beute": [["leucht", 10, 1], ["tran", 2, 1]]},
	"bastien": {"n": "Bastien Moreau", "u": "Bäcker, angeblich im Ruhestand", "wer": true, "bild": "bastien_5", "por": "bastien", "grp": "paris", "mut": 60, "hp": 62, "ap": 7, "waffe": "axt", "s": [9, 15], "wap": 4, "rw": 1, "fert": 58, "aus": 3, "rs": 1, "flink": 3, "xp": 45, "ton": "blech", "beute": [["brot", 2, 1]]},
	"pariserin": {"n": "Pariserin", "u": "Steht für Licht an", "bild": "pariserin_0", "por": "pariserin", "grp": "paris", "bummelt": true, "mut": 28, "hp": 32, "ap": 8, "s": [3, 6], "wap": 3, "rw": 1, "fert": 50, "aus": 8, "rs": 0, "flink": 5, "xp": 15, "beute": [["fisch", 1, .4]]},
	"lichtgardist": {"n": "Lichtgardist", "u": "Präfektur", "bild": "lichtgarde_7", "por": "lichtgarde", "grp": "lichtgarde", "feind": ["lichtgarde_feind"], "mut": 62, "hp": 40, "ap": 7, "waffe": "nagler", "s": [6, 11], "wap": 3, "rw": 9, "fert": 65, "aus": 8, "rs": 2, "flink": 5, "xp": 70, "ton": "nagler", "beute": [["naegel", 15, 1], ["tang", 1, .5]]},
}
const BESETZUNG := {"p1": "odile", "p2": "bastien", "p3": "pariserin", "p5": "pariserin", "p6": "pariserin", "g1": "lichtgardist", "g2": "lichtgardist", "g3": "pariserin", "p4": "lichtgardist"}
const DINGE := {"aufzug": "Aufzug im Turm", "ofen": "Steinofen"}
const DIALOGDINGE := {"aufzug": "ps_aufzug", "ofen": "ps_ofen"}
const WICHTIG := {"aufzug": ["quest:paris:1", "!paris_zugang"], "ofen": ["bastien_ofen", "!ofen_heiss"]}
const HINWEISE := {}
const SPRUECHE := {
	"pariserin": ["»Ich habe Marke 4117. Dran ist 212. Gestern war 209.«", "»Eine Stunde Licht pro Woche. Ich lese dann immer dieselbe Seite.«", "»Riechst du das? Nein? Gut. Ich auch nicht. Niemand riecht hier Brot.«", "»Das vierte Bein? Ach, das haben wir nie gebraucht.«"],
	"lichtgardist": ["»Marken bereithalten.«", "»Dieses Licht ist nicht für Sie bestimmt. Schauen Sie bitte weg.«"]}
const KISTEN := {
	"paris/kiste_a": {"n": "Mehlkoffer", "drin": [["tran", 1], ["fisch", 2]]},
	"paris/kiste_b": {"n": "Markenkoffer der Präfektur", "schloss": 55, "diebstahl": "lichtgarde", "drin": [["pistole2", 1], ["leucht", 8]], "geld": 70},
	"paris/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 6], ["tang", 2]]}}
const LADEN := {"bastien": [["brot", 6], ["wasser", 6], ["tang", 5], ["tran", 3], ["naegel", 50], ["bolzen", 16], ["beil2", 1]]}
const STATION := {"zu": "Das Pult braucht Strom aus dem Turm. Der kommt nur, wenn oben im Aufzugschacht der Hauptschalter liegt. Und der Aufzug gehört der Präfektur.", "frei": [["paris_zugang"], ["odile_tot"]]}
const QUEST := ["Licht auf Marken", {
	1: "In Paris teilt Präfektin Odile Garance das Licht aus, eine Stunde pro Woche und Person. Der Hauptschalter von Station 3 liegt oben im Turm, der Aufzug ist gesperrt. Bäcker Bastien hat angeblich nichts damit zu tun, dass nachts Strom fehlt.",
	2: "Der Aufzug ist gefahren, das Pult hat Strom. Am Pult der Station entscheidest du über den Himmel von Paris.",
	9: "Station 3 ist entschieden."}]
const SIEG := {"lichtgarde": ["set:paris_zugang", "quest:paris:2", "xp:120"]}
const START := {
	"odile": [[["paris_zugang"], "danach"], [["odile_getroffen"], "wieder"]],
	"bastien": [[["bastien_verraten"], "verraten"], [["paris_zugang", "!paris_bereit"], "frei"], [["bastien_getroffen"], "wieder"]],
	"ps_ofen": [[["ofen_heiss"], "heiss"], [["!bastien_ofen"], "kalt"]],
	"ps_aufzug": [[["paris_zugang"], "offen"]]}
const D := {
"odile": {
	"erst": {"t": "Nummer? Ohne Nummer kein Licht, ohne Licht keine Auskunft. Garance, Präfektin. Ich verwalte einhundertzwölf Glühfäden für neuntausend Menschen. Glauben Sie mir, das ist weniger romantisch, als es von unten aussieht.", "do": ["set:odile_getroffen", "quest:paris:1"], "a": [
		{"t": "Ich muss in den Turm, an den Hauptschalter.", "zu": "turm"},
		{"t": "Warum teilen Sie es nicht gerechter auf?", "zu": "gerecht"},
		{"t": "Ich ziehe eine Nummer.", "zu": ""}]},
	"gerecht": {"t": "Gerechter als eine Stunde für jeden? Ich habe keine Lampe in meinem Büro. Fragen Sie die Gardisten, die lachen darüber. Irgendwer zapft uns nachts sechs Kilowattstunden ab. Finden Sie den, wenn Sie Gerechtigkeit wollen.", "a": [{"t": "Ich muss in den Turm.", "zu": "turm"}, {"t": "Ich halte die Augen offen.", "zu": ""}]},
	"turm": {"t": "Niemand fährt in den Turm. Der Aufzug frisst in einer Fahrt so viel wie ein ganzes Viertel in einer Nacht. Nennen Sie mir einen Grund, der neuntausend Menschen eine Nacht Dunkelheit wert ist.", "a": [
		{"t": "Vielleicht braucht danach keiner mehr Marken.", "probe": ["reden", 64], "zu": "ueberzeugt", "nein": "nein"},
		{"t": "Ich habe Ihnen etwas mitgebracht. Es ist noch warm.", "wenn": ["hat:brot:1"], "zu": "brot"},
		{"t": "Bastien der Bäcker zapft Ihnen den Strom ab.", "wenn": ["bastien_weiss"], "zu": "verrat"},
		{"t": "Machen Sie Platz. (Kampf)", "zu": "", "do": ["kampf:lichtgarde"]},
		{"t": "Ich denke mir einen aus.", "zu": ""}]},
	"nein": {"t": "Vielleicht. Vielleicht ist das Wort, mit dem man Städte verliert.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"brot": {"t": "Was ist … Das ist Brot. Mit Kruste. Meine Tante hatte einen Laden in der Rue Lepic, ich durfte die Enden essen. Ich weiß natürlich, woher das kommt. Ich weiß es seit einem Jahr. Ich habe nur nie den Mut gehabt, hinzugehen und eines zu kaufen.", "do": ["nimm:brot:1", "set:paris_zugang", "set:paris_bereit", "quest:paris:2", "xp:270", "gib:pistole2:1"], "a": [
		{"t": "Und der Aufzug?", "zu": "faehrt"}]},
	"faehrt": {"t": "Fährt. Eine Nacht ohne Licht, dafür backt der Mann mit offener Tür, und jeder bekommt ein Stück. Falls der Himmel aufbricht, sitzen alle beisammen, wo es Mauern gibt. Das ist die erste Verfügung seit Jahren, auf die ich mich freue.", "a": [{"t": "Guten Appetit, Präfektin.", "zu": ""}]},
	"verrat": {"t": "Moreau. Natürlich. Ich hatte gehofft, Sie sagen mir einen anderen Namen. Garde! Den Ofen löschen, den Mann mitnehmen. Und Sie bekommen Ihren Aufzug, ich halte mein Wort. Schauen Sie mich nicht so an.", "do": ["set:paris_zugang", "set:bastien_verraten", "quest:paris:2", "xp:160", "geld:120"], "a": [{"t": "Ich schaue gar nicht.", "zu": ""}]},
	"ueberzeugt": {"t": "Keine Marken mehr. Wissen Sie, wie gern ich arbeitslos wäre? Also gut. Eine Fahrt. Wenn es schiefgeht, erkläre ich es neuntausend Leuten, und Sie halten dabei meine Hand.", "do": ["set:paris_zugang", "quest:paris:2", "xp:240"], "a": [{"t": "Abgemacht.", "zu": ""}]},
	"wieder": {"t": "Haben Sie jetzt einen Grund oder wenigstens eine Nummer?", "a": [
		{"t": "Einen Grund, vielleicht.", "zu": "turm"}, {"t": "Weder noch.", "zu": ""}]},
	"danach": {"t": "Der Schalter liegt um, das Pult wartet. Ich gebe zu, ich habe Angst. Schreiben Sie das bitte nirgends hin.", "a": [{"t": "Kein Wort.", "zu": ""}]}},
"bastien": {
	"erst": {"t": "Ich backe nicht. Das ist kein Mehl an meinen Händen, das ist Asche. Und der Ofen da ist ein … Kunstwerk. Moreau, angenehm. Sie sind nicht von der Garde, die klopfen nie an.", "do": ["set:bastien_getroffen"], "a": [
		{"t": "Hier fehlen nachts sechs Kilowattstunden.", "zu": "strom"},
		{"t": "Schade. Ich hätte gern ein Brot.", "zu": "brot"},
		{"t": "Schönes Kunstwerk.", "zu": ""}]},
	"strom": {"t": "Sechs? Fünfeinhalb! Entschuldigung. Ja. Nachts, für den Ofen. Sechzig Brote, eins für jeden, der am nächsten Tag Geburtstag hat. Soll ich denen sagen, es gab leider nur eine Marke?", "do": ["set:bastien_weiss"], "a": [
		{"t": "Von mir erfährt es keiner. Bekomme ich ein Brot?", "zu": "brot"},
		{"t": "Ich muss darüber nachdenken.", "zu": ""}]},
	"brot": {"t": "Ein Brot. Der Ofen ist aus, seit gestern hängt der Zünder. Wenn Sie den in Gang bekommen, backe ich Ihnen das beste der Stadt. Es gibt nur eins, aber es ist wirklich das beste.", "do": ["set:bastien_ofen", "set:bastien_weiss"], "a": [{"t": "Ich sehe mir den Ofen an.", "zu": ""}]},
	"wieder": {"t": "Leise. Was gibt es?", "a": [
		{"t": "Der Ofen brennt wieder.", "wenn": ["ofen_heiss", "!bastien_brot"], "zu": "fertig"},
		{"t": "Hier fehlen nachts sechs Kilowattstunden.", "wenn": ["!bastien_weiss"], "zu": "strom"},
		{"t": "Ich hätte gern ein Brot.", "wenn": ["!bastien_ofen"], "zu": "brot"},
		{"t": "Was hast du unter dem Tresen?", "zu": "", "do": ["laden:bastien"]},
		{"t": "Hast du einen Platz zum Ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Nichts. Weiterbacken.", "zu": ""}]},
	"ruhe": {"t": "Hinter dem Ofen ist es warm. Da schläft sonst nur der Teig.", "do": ["heile"], "a": [{"t": "Danke, Bastien.", "zu": ""}]},
	"fertig": {"t": "Hören Sie das? Die Kruste singt. Das macht sie nur in den ersten zehn Minuten. Hier, zwei Stück. Eins für Sie. Und das andere bringen Sie jemandem, der es nötig hat. Vielleicht jemandem mit einer sehr geraden Jacke.", "do": ["set:bastien_brot", "gib:brot:2", "xp:90"], "a": [{"t": "Ich weiß schon, wem.", "zu": ""}]},
	"frei": {"t": "Der Aufzug ist gefahren! Ich habe das noch nie gehört, es klingt wie ein sehr großer Löffel. Und jetzt?", "a": [
		{"t": "Vielleicht geht der Himmel auf. Hol die Leute unter ein Dach.", "zu": "warnung"},
		{"t": "Was hast du unter dem Tresen?", "zu": "", "do": ["laden:bastien"]}, {"t": "Jetzt denke ich nach.", "zu": ""}]},
	"warnung": {"t": "Leute unter ein Dach holen ist einfach. Ich mache die Tür auf und lasse es riechen.", "do": ["set:paris_bereit", "xp:80"], "a": [{"t": "Genial.", "zu": ""}]},
	"verraten": {"t": "Der Ofen ist kalt. Sie haben ihn mit Seinewasser gelöscht. Bitte gehen Sie. Morgen haben sechzig Leute Geburtstag, und ich muss ihnen etwas erklären.", "a": [{"t": "Es tut mir leid.", "zu": ""}]}},
"ps_ofen": {
	"kalt": {"t": "Ein Steinofen, sehr sauber geputzt für etwas, das angeblich nie benutzt wird.", "a": [{"t": "Aha.", "zu": ""}]},
	"erst": {"t": "Der Zünder ist verkohlt, der Rest sieht gut aus.", "a": [
		{"t": "Den Zünder neu wickeln.", "probe": ["mechanik", 45], "zu": "an", "nein": "nein"},
		{"t": "Mit einer Thermopatrone zünden.", "wenn": ["hat:leucht:1"], "zu": "bumm"},
		{"t": "Eine Platine als Heizdraht opfern.", "wenn": ["hat:schrott:1"], "zu": "platine"},
		{"t": "Später.", "zu": ""}]},
	"nein": {"t": "Es riecht nach verbranntem Daumen.", "a": [{"t": "Au.", "zu": ""}]},
	"an": {"t": "Ein Klick, ein Fauchen, dann Wärme.", "do": ["set:ofen_heiss", "xp:70"], "a": [{"t": "Bastien wird sich freuen.", "zu": ""}]},
	"bumm": {"t": "Man kann mit einer Leuchtpatrone einen Ofen zünden. Man sollte dabei nur nicht davorstehen.", "do": ["nimm:leucht:1", "set:ofen_heiss", "xp:50"], "a": [{"t": "Augenbrauen prüfen.", "zu": ""}]},
	"platine": {"t": "Die Platine glüht erst rot, dann gelb, dann ist sie ein Heizdraht.", "do": ["nimm:schrott:1", "set:ofen_heiss", "xp:50"], "a": [{"t": "Bastien wird sich freuen.", "zu": ""}]},
	"heiss": {"t": "Der Ofen brennt, und auf dem ganzen Platz drehen sich Leute um.", "a": [{"t": "Tief einatmen.", "zu": ""}]}},
"ps_aufzug": {
	"erst": {"t": "Der alte Aufzug hängt an drei von vier Seilen. Eine Lampe sagt: GESPERRT, PRÄFEKTUR.", "do": ["quest:paris:1"], "a": [
		{"t": "Die Sperre umgehen.", "probe": ["hacken", 60], "zu": "hack", "nein": "nein"},
		{"t": "Außen am Schacht hochklettern.", "probe": ["flink", 7], "zu": "klettern", "nein": "rutsch"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Die Lampe sagt jetzt: GESPERRT, WIRKLICH.", "a": [{"t": "Verstanden.", "zu": ""}]},
	"rutsch": {"t": "Du kommst vier Meter hoch und drei davon sehr schnell wieder runter.", "a": [{"t": "Den Staub abklopfen.", "zu": ""}]},
	"hack": {"t": "Der Aufzug fährt, ganz leise, als wüsste er, dass er nicht darf. Oben legst du den Schalter um. Halb Paris flackert, und niemand sieht nach oben, weil das hier keiner mehr tut.", "do": ["set:paris_zugang", "quest:paris:2", "xp:230"], "a": [{"t": "Wieder nach unten.", "zu": ""}]},
	"klettern": {"t": "Dreihundert Stufen Rost, dann ein Hebel, so groß wie dein Arm. Er bewegt sich erst beim vierten Versuch.", "do": ["set:paris_zugang", "quest:paris:2", "xp:230"], "a": [{"t": "Und jetzt alles wieder runter.", "zu": ""}]},
	"offen": {"t": "Der Hauptschalter liegt um. Das Pult hat Strom.", "a": [{"t": "Gut.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Paris sitzen neuntausend Menschen zwischen warmen Mauern und essen Brot, als draußen der Himmel aufbricht. Am nächsten Tag kommt niemand mehr mit einer Marke. Odile schläft bis mittags.",
	"offen": "In Paris fällt das Licht auf neuntausend Leute, die seit Jahren gelernt haben, dafür anzustehen. Der Sturm nimmt keine Nummern an.",
	"zu": "In Paris ist Nummer 213 dran. Es ist eine gute Stunde. Danach ist es wieder dunkel."}
