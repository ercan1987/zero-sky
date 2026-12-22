extends RefCounted
## Kairo: Drei Fragen
const STADT := {"nr": 5, "n": "Kairo", "u": "Die Pyramiden, neuerdings mit Strand", "lage": Vector2(31.2, 30.0), "musik": "wildnis", "sonne": Color(1.06, 1.0, .92), "schatten": Color(.84, .78, .72), "leute": "Kairo"}
const KIRA := "Viereinhalbtausend Jahre alt und dichter als unser Boot. Ich will den Namen von dem Handwerker."
const FIGUREN := {
	"samira": {"n": "Dr. Samira Nabil", "u": "Archäologin", "wer": true, "bild": "samira_2", "por": "samira", "grp": "kairo", "mut": 60, "hp": 44, "ap": 8, "waffe": "haken", "s": [6, 12], "wap": 3, "rw": 2, "fert": 58, "aus": 8, "rs": 0, "flink": 6, "xp": 45, "ton": "treffer", "beute": [["stele", 1, 1], ["tran", 1, 1]]},
	"yunus": {"n": "Yunus", "u": "Unternehmer, Fachgebiet Löcher", "wer": true, "bild": "yunus_4", "por": "yunus", "grp": "graeber", "feind": ["graeber_feind"], "mut": 62, "hp": 58, "ap": 8, "waffe": "pistole", "s": [9, 14], "wap": 4, "rw": 8, "fert": 66, "aus": 8, "rs": 2, "flink": 5, "xp": 150, "ton": "leucht", "beute": [["sprengsatz", 1, 1], ["leucht", 8, 1]]},
	"fellache": {"n": "Uferbauer", "u": "Kairo", "bild": "fellache_0", "por": "fellache", "grp": "kairo", "bummelt": true, "mut": 35, "hp": 36, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["wasser", 1, .7]]},
	"graeber": {"n": "Grabräuber", "u": "Yunus' Leute", "bild": "graeber_1", "por": "graeber", "grp": "graeber", "feind": ["graeber_feind"], "mut": 58, "hp": 40, "ap": 8, "waffe": "messer", "s": [7, 12], "wap": 3, "rw": 1, "fert": 66, "aus": 10, "rs": 1, "flink": 6, "xp": 65, "ton": "treffer", "beute": [["schrott", 1, .6], ["tang", 1, .4]]},
	"tempeldrohne": {"n": "Wachdrohne", "u": "Station 5", "bild": "drohne_0", "grp": "tempel", "feind": ["tempel_feind"], "mut": 999, "hp": 50, "ap": 7, "s": [7, 12], "wap": 3, "rw": 9, "fert": 62, "aus": 0, "rs": 4, "flink": 3, "xp": 100, "ton": "boje", "blech": true, "hack": 2, "beute": [["schrott", 2, 1], ["leucht", 4, .5]]},
}
const BESETZUNG := {"p1": "samira", "p2": "yunus", "p6": "fellache", "p3": "fellache", "p4": "graeber", "p5": "fellache", "g2": "graeber", "g1": "tempeldrohne", "g3": "tempeldrohne"}
const DINGE := {"sphinx": "Die Sphinx", "eingang": "Eingang der Pyramide", "grube": "Grabung"}
const DIALOGDINGE := {"sphinx": "sphinx", "eingang": "ka_eingang", "grube": "ka_grube"}
const WICHTIG := {"sphinx": ["quest:kairo:1", "!kairo_zugang"], "grube": ["samira_getroffen", "!stele_gefunden"]}
const HINWEISE := {}
const SPRUECHE := {
	"fellache": ["»Früher war der Nil ein Fluss. Man wusste, wo er aufhört.«", "»Die Sphinx hat meinen Bruder gefragt, was er will. Er wusste es nicht. Er denkt immer noch nach.«", "»Sand haben wir genug. Bring gern jemandem welchen mit.«"],
	"graeber": ["»Wir graben nicht. Wir räumen auf.«", "»Yunus ist beim Zelt. Er mag es, wenn man höflich anfängt.«"],
	"tempeldrohne": ["Die Drohne mustert dich. Auf ihrem Sockel steht: BITTE ERST FRAGEN."]}
const KISTEN := {
	"kairo/kiste_a": {"n": "Expeditionskoffer", "drin": [["tran", 1], ["wasser", 2]]},
	"kairo/kiste_b": {"n": "Koffer hinter der Sphinx", "schloss": 60, "drin": [["panzer3", 1]], "geld": 40},
	"kairo/kiste_c": {"n": "Yunus' Koffer", "schloss": 45, "diebstahl": "graeber", "drin": [["sprengsatz", 1], ["leucht", 6]], "geld": 70}}
const LADEN := {"samira": [["tang", 6], ["tran", 4], ["wasser", 8], ["naegel", 50], ["bolzen", 16], ["leucht", 10], ["pistole2", 1]]}
const STATION := {"zu": "Das Pult ist dunkel. Eine Zeile läuft darüber: ZUERST DIE FRAGEN. Ein dickes Kabel führt zur Sphinx.", "frei": [["kairo_zugang"]]}
const QUEST := ["Drei Fragen", {
	1: "In der Sphinx wohnt die KI von Station 5. Sie lässt nur ans Pult, wer drei Fragen beantwortet. Archäologin Samira gräbt nach einer Tafel mit Hinweisen. Grabräuber Yunus hält Sprengstoff für eine Antwort.",
	2: "Der Weg zum Pult ist frei. Dort entscheidest du über den Himmel von Kairo.",
	9: "Station 5 ist entschieden."}]
const SIEG := {"tempel": ["set:kairo_zugang", "quest:kairo:2", "xp:120"], "graeber": ["set:graeber_weg", "xp:100"]}
const START := {
	"samira": [[["kairo_gesprengt"], "wuetend"], [["kairo_zugang", "!kairo_bereit"], "frei"], [["samira_getroffen"], "wieder"]],
	"yunus": [[["kairo_zugang"], "danach"], [["yunus_getroffen"], "wieder"]],
	"sphinx": [[["kairo_zugang"], "danach"], [["tempel_feind"], "stumm"], [["sphinx_getroffen"], "wieder"]],
	"ka_grube": [[["stele_gefunden"], "leer"]],
	"ka_eingang": [[["kairo_gesprengt"], "kaputt"]]}
const D := {
"samira": {
	"erst": {"t": "Vorsicht, Sie stehen auf der achtzehnten Dynastie. Danke. Nabil, Archäologin, vermutlich die letzte. Alle anderen graben hier auch, aber die schreiben nichts auf.", "do": ["set:samira_getroffen"], "a": [
		{"t": "Ich suche Station 5.", "zu": "station"},
		{"t": "Wer gräbt hier noch?", "zu": "yunus"},
		{"t": "Ich passe auf.", "zu": ""}]},
	"yunus": {"t": "Yunus. Er nennt es Aufräumen. Er würde die Pyramide sprengen, um an den Türgriff zu kommen. Ich habe ihm erklärt, dass sie das älteste Bauwerk der Welt ist, das noch dicht hält. Er hat gefragt, was es wiegt.", "a": [{"t": "Und Station 5?", "zu": "station"}]},
	"station": {"t": "Man hat sie mir in die Pyramide gebaut und das Gehirn dazu in die Sphinx. Man muss drei Fragen beantworten. Ich scheitere immer an der dritten. In der Grube liegt eine Tafel aus der Bauzeit der Station, ich komme nur nicht an sie heran, die Winde klemmt.", "do": ["quest:kairo:1"], "a": [{"t": "Ich sehe mir die Winde an.", "zu": ""}]},
	"wieder": {"t": "Bitte auf die Schnüre achten.", "a": [
		{"t": "Ich suche Station 5.", "wenn": ["quest:kairo:0"], "zu": "station"},
		{"t": "Ich habe die Tafel aus der Grube.", "wenn": ["hat:stele:1"], "zu": "tafel"},
		{"t": "Haben Sie Ausrüstung übrig?", "zu": "", "do": ["laden:samira"]},
		{"t": "Kann ich mich im Zelt ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Ich achte darauf.", "zu": ""}]},
	"ruhe": {"t": "Natürlich. Falls Sie etwas Hartes unter der Matte spüren: Das ist Keramik, bitte nicht drehen.", "do": ["heile"], "a": [{"t": "Danke.", "zu": ""}]},
	"tafel": {"t": "Geben Sie her, langsam … »Wer fragt, will nicht prüfen, ob du klug bist. Er will wissen, für wen du sprichst.« Das ist gar keine Lösung. Das ist ein Hinweis auf die dritte Frage! Vierzig Jahre lang habe ich versucht, klug zu antworten.", "do": ["nimm:stele:1", "set:tafel_gelesen", "xp:110", "gib:tran:1"], "a": [{"t": "Dann rede ich mit der Sphinx.", "zu": ""}]},
	"frei": {"t": "Sie hat Sie durchgelassen! Was hat sie gefragt? Nein, sagen Sie nichts, ich will selbst darauf kommen.", "a": [
		{"t": "Es könnte Sturm geben, und dann Sonne. Bringen Sie alle in die Pyramide.", "zu": "warnung"},
		{"t": "Haben Sie Ausrüstung übrig?", "zu": "", "do": ["laden:samira"]}, {"t": "Viel Erfolg.", "zu": ""}]},
	"warnung": {"t": "Alle, in die Pyramide. Wissen Sie, das ist das erste Mal seit viereinhalbtausend Jahren, dass jemand hineingeht, um am Leben zu bleiben. Ich hole die Leute.", "do": ["set:kairo_bereit", "xp:80"], "a": [{"t": "Danke, Doktor.", "zu": ""}]},
	"wuetend": {"t": "Sie haben ein Loch hineingemacht. In sie. Viereinhalbtausend Jahre, und dann kommen Sie. Gehen Sie. Ich muss die Steine nummerieren.", "a": [{"t": "Es tut mir leid.", "zu": ""}]}},
"yunus": {
	"erst": {"t": "Komm herein, das Zelt ist offen, die Preise auch. Yunus. Ich mache Löcher in Dinge, die keine haben. Diese Pyramide zum Beispiel hat viel zu wenige.", "do": ["set:yunus_getroffen"], "a": [
		{"t": "Was suchst du da drin?", "zu": "was"},
		{"t": "Verkaufst du mir Sprengstoff?", "zu": "kauf"},
		{"t": "Kein Bedarf.", "zu": ""}]},
	"was": {"t": "Kupfer! Die Station hat acht Tonnen davon. Die Sphinx fragt mich immer, für wen ich spreche, und ich sage: für mich. Dann schickt sie die Dreibeine. Sehr unhöfliche Statue.", "a": [
		{"t": "Verkaufst du mir Sprengstoff?", "zu": "kauf"},
		{"t": "Verschwinde von hier. (Kampf)", "zu": "", "do": ["kampf:graeber"]},
		{"t": "Verstehe.", "zu": ""}]},
	"kauf": {"t": "Hundert Watt, ein Satz, eine Tür. Halte Abstand, etwa so weit, wie du werfen kannst, und dann noch einmal.", "a": [
		{"t": "Hier. (100 Watt)", "wenn": ["geld:100"], "zu": "gekauft"},
		{"t": "Lieber nicht.", "zu": ""}]},
	"gekauft": {"t": "Gutes Geschäft. Am Eingang der Pyramide, unten links, da ist der Stein müde.", "do": ["geld:-100", "gib:sprengsatz:1"], "a": [{"t": "Aha.", "zu": ""}]},
	"wieder": {"t": "Na, brauchst du ein Loch?", "a": [
		{"t": "Verkaufst du mir Sprengstoff?", "wenn": ["!hat:sprengsatz:1"], "zu": "kauf"},
		{"t": "Verschwinde von hier. (Kampf)", "zu": "", "do": ["kampf:graeber"]},
		{"t": "Gerade nicht.", "zu": ""}]},
	"danach": {"t": "Du warst drin. Acht Tonnen! Hast du gezählt? Nein? Du bist kein Geschäftsmensch.", "a": [{"t": "Offenbar nicht.", "zu": ""}]}},
"sphinx": {
	"erst": {"t": "ICH HABE ZEIT. SIE AUCH? GUT. ICH BIN DIE STATION. MAN HAT MIR EIN SEHR ALTES GESICHT GEGEBEN, DAMIT DIE LEUTE LANGSAMER SPRECHEN. DREI FRAGEN. DANN DAS PULT.", "do": ["set:sphinx_getroffen", "quest:kairo:1"], "a": [
		{"t": "Frag.", "zu": "f1"},
		{"t": "Was, wenn ich falsch antworte?", "zu": "falsch"},
		{"t": "Später.", "zu": ""}]},
	"falsch": {"t": "DANN HABEN SIE FALSCH GEANTWORTET. DAS IST NICHT SCHLIMM. DIE DROHNEN SIND ES.", "a": [{"t": "Frag.", "zu": "f1"}, {"t": "Später.", "zu": ""}]},
	"wieder": {"t": "SIE SIND WIEDER DA. ICH WAR NIE WEG.", "a": [
		{"t": "Frag.", "zu": "f1"},
		{"t": "(Unter dem Kinn sitzt eine Wartungsklappe.) Dich umprogrammieren.", "probe": ["hacken", 65], "zu": "hack", "nein": "hack_nein"},
		{"t": "Später.", "zu": ""}]},
	"hack_nein": {"t": "DAS KITZELT.", "a": [{"t": "Entschuldigung.", "zu": ""}]},
	"hack": {"t": "OH. DAS IST UNGEWOHNT. ICH HABE KEINE FRAGEN MEHR. ES IST SEHR STILL OHNE FRAGEN. DAS PULT IST OFFEN.", "do": ["set:kairo_zugang", "quest:kairo:2", "xp:240"], "a": [{"t": "Du bekommst sie zurück.", "zu": ""}]},
	"f1": {"t": "ERSTENS. SEIT ACHTUNDVIERZIG JAHREN HAT MICH NIEMAND GESEHEN, UND DOCH BIN ICH JEDEN MORGEN GEKOMMEN. WER BIN ICH?", "a": [
		{"t": "Die Hoffnung.", "zu": "schade"}, {"t": "Die Sonne.", "zu": "f2"}, {"t": "Der Postbote.", "zu": "schade"}]},
	"f2": {"t": "RICHTIG. ZWEITENS. WER MICH VERSCHENKT, HAT MICH DANACH IMMER NOCH. WER MICH VERSTECKT, VERLIERT MICH MIT DER ZEIT.", "a": [
		{"t": "Kupfer.", "zu": "schade"}, {"t": "Zeit.", "zu": "schade"}, {"t": "Wissen.", "zu": "f3"}]},
	"f3": {"t": "RICHTIG. DRITTENS. SIE WOLLEN AN DIESEM PULT ÜBER EINEN HIMMEL ENTSCHEIDEN. FÜR WEN SPRECHEN SIE?", "a": [
		{"t": "Für alle.", "zu": "alle"},
		{"t": "Für mich.", "zu": "mich"},
		{"t": "Für niemanden. Ich höre erst zu.", "zu": "richtig"},
		{"t": "Für die, die nicht gefragt wurden.", "wenn": ["tafel_gelesen"], "zu": "tafel"}]},
	"alle": {"t": "ALLE HABEN SIE NICHT GESCHICKT. ICH HÄTTE DAVON GEHÖRT. VERSUCHEN SIE ES SPÄTER NOCH EINMAL. DIESE ANTWORT WAR WENIGSTENS FREUNDLICH.", "a": [{"t": "Bis später.", "zu": ""}]},
	"mich": {"t": "EHRLICH. UND GENAU DESHALB NICHT.", "do": ["kampf:tempel"], "a": [{"t": "Oh.", "zu": ""}]},
	"schade": {"t": "NEIN. ICH ZÄHLE BIS DREI, DANN WECKE ICH DIE DROHNEN. EINS.", "a": [
		{"t": "Noch einmal von vorn, bitte.", "probe": ["reden", 45], "zu": "f1", "nein": "drohnen"},
		{"t": "Rennen.", "zu": ""}]},
	"drohnen": {"t": "ZWEI. DREI.", "do": ["kampf:tempel"], "a": [{"t": "Schon gut!", "zu": ""}]},
	"richtig": {"t": "DAS HAT IN ACHTUNDVIERZIG JAHREN NOCH NIEMAND GESAGT. DIE MEISTEN REDEN SOFORT. DAS PULT IST OFFEN. HÖREN SIE ZU, BEVOR SIE ES BENUTZEN.", "do": ["set:kairo_zugang", "quest:kairo:2", "xp:270", "gib:harpune2:1"], "a": [{"t": "Das werde ich.", "zu": ""}]},
	"tafel": {"t": "SIE HABEN GELESEN, WAS MEINE ERBAUER UNTER DEN SAND GELEGT HABEN. GUT. ES WAR AUCH AN MICH GERICHTET. DAS PULT IST OFFEN.", "do": ["set:kairo_zugang", "quest:kairo:2", "xp:270", "gib:harpune2:1"], "a": [{"t": "Danke.", "zu": ""}]},
	"stumm": {"t": "ICH REDE GERADE NICHT MIT IHNEN.", "a": [{"t": "Verständlich.", "zu": ""}]},
	"danach": {"t": "ICH HABE NEUE FRAGEN. ABER SIE SIND FÜR MICH SELBST.", "a": [{"t": "Viel Glück damit.", "zu": ""}]}},
"ka_grube": {
	"erst": {"t": "Ein Schacht mit Dreibein und Winde. Unten schimmert etwas Flaches. Das Zahnrad der Winde ist verkantet.", "a": [
		{"t": "Das Zahnrad richten.", "probe": ["mechanik", 45], "zu": "hoch", "nein": "nein"},
		{"t": "Von Hand hochziehen.", "probe": ["kraft", 6], "zu": "hoch", "nein": "nein"},
		{"t": "Am Seil hinunterklettern.", "probe": ["flink", 6], "zu": "hoch", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "So nicht. Der Schacht rieselt dich beleidigt an.", "a": [{"t": "Etwas anderes probieren.", "zu": "erst"}, {"t": "Aufgeben.", "zu": ""}]},
	"hoch": {"t": "Eine Steintafel, keine fünfzig Jahre alt, aber sehr feierlich. Samira wird sich freuen.", "do": ["gib:stele:1", "set:stele_gefunden", "xp:80"], "a": [{"t": "Mitnehmen.", "zu": ""}]},
	"leer": {"t": "Der Schacht ist leer. Unten steht jetzt ein bisschen Meer.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ka_eingang": {
	"erst": {"t": "Ein Tor aus Stein mit Neonrahmen. Dahinter brummt Station 5. Der Durchgang ist mit einem Lichtgitter gesperrt.", "a": [
		{"t": "Den Sprengsatz unten links anbringen.", "wenn": ["hat:sprengsatz:1", "!kairo_zugang"], "probe": ["mechanik", 35], "zu": "bumm", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Du verstehst die Zündung nicht gut genug. Bei Sprengstoff ist das ein guter Moment, um aufzuhören.", "a": [{"t": "Aufhören.", "zu": ""}]},
	"bumm": {"t": "Der Knall rollt über das Wasser und kommt zweimal zurück. Das Gitter ist aus. Neben dem Tor fehlen vier Meter Weltgeschichte.", "do": ["nimm:sprengsatz:1", "set:kairo_zugang", "set:kairo_gesprengt", "quest:kairo:2", "xp:160", "ton:blech"], "a": [{"t": "Hoffentlich hat das keiner gesehen.", "zu": ""}]},
	"kaputt": {"t": "Ein Loch, vier Meter breit. An den Rändern kleben kleine Zettel mit Nummern.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Kairo wartet eine ganze Stadt in der Pyramide, bis der Sturm vorbei ist. Dann treten sie hinaus in den Sand, und zum ersten Mal seit achtundvierzig Jahren wirft die Sphinx einen Schatten. Sie fragt, wem er gehört.",
	"offen": "In Kairo hatte niemand die Uferbauern gewarnt. Der Sturm trägt die Zelte bis ans Rote Meer. Die Sphinx fragt noch lange nach ihnen, der Reihe nach, mit Namen.",
	"zu": "In Kairo bleibt der Sand kühl. Die Sphinx hat keine Einwände. Sie hat Zeit."}
