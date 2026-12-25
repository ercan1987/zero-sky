extends RefCounted
## Prinzeninsel: Ein Schiff mit 214 Leuten wartet seit neun Tagen
const FIGUREN := {
	"oksana": {"n": "Oksana Hryhorenko", "u": "Kapitänin der Umut", "wer": true, "bild": "oksana_0", "por": "oksana", "grp": "istanbul", "mut": 85, "hp": 52, "ap": 8, "waffe": "pistole", "s": [8, 13], "wap": 4, "rw": 8, "fert": 66, "aus": 8, "rs": 2, "flink": 6, "xp": 50, "ton": "leucht", "beute": [["leucht", 8, 1]]},
	"selim": {"n": "Dr. Selim Arslan", "u": "Hafenarzt, seit neun Tagen wach", "wer": true, "bild": "selim_0", "por": "selim", "grp": "istanbul", "mut": 40, "hp": 38, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 5, "xp": 20, "beute": [["tran", 2, 1]]},
	"perihan": {"n": "Perihan Teyze", "u": "Zweihundert Katzen, ein Haus", "wer": true, "bild": "perihan_0", "por": "perihan", "grp": "istanbul", "mut": 90, "hp": 34, "ap": 6, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 2, "rs": 0, "flink": 3, "xp": 15, "beute": [["fisch", 2, 1]]},
	"passagier": {"n": "Passagier der Umut", "u": "Tag neun", "bild": "durst_0", "por": "durst", "grp": "istanbul", "mut": 35, "hp": 30, "ap": 7, "s": [3, 6], "wap": 3, "rw": 1, "fert": 48, "aus": 4, "rs": 0, "flink": 4, "xp": 10, "beute": [["wasser", 1, .3]]},
}
const DINGE := {"zum_insel": "Zur Prinzeninsel"}
const VIERTEL := {"istanbul_insel": {"n": "Prinzeninsel", "u": "Quarantäne, Kiefern, Katzen", "musik": "istanbul", "sonne": Color(1.0, 1.01, 1.0), "schatten": Color(.75, .81, .87),
	"BESETZUNG": {"p1": "oksana", "p2": "selim", "p3": "perihan", "p4": "passagier", "p5": "passagier", "g4": "passagier", "g1": "kaper", "g2": "kaper"},
	"DINGE": {"tank": "Trinkwassertank der Umut", "liegen": "Krankenliegen", "napf": "Neun Näpfe", "zum_haupt": "Zum Goldenen Horn"}}}
const DIALOGDINGE := {"tank": "is_tank", "liegen": "is_liegen", "napf": "is_napf"}
const WICHTIG := {"tank": ["quest:is_schiff:1", "!is_wasser"], "liegen": ["quest:is_schiff:1", "!is_husten"]}
const HINWEISE := {}
const FORT := {"istanbul_insel/kaper": ["kaperer_weg"], "istanbul_insel/passagier": ["schiff_weg"], "istanbul_insel/oksana": ["schiff_weg"]}
const SPRUECHE := {
	"passagier": [[["schiff_rein"], "»Eine Straße! Nass, ja. Aber sie bewegt sich nicht! Ich bin erst mal hingefallen.«"], "»Man sieht die Lichter von hier. Man hört sogar Musik. Man darf nur nicht.«", "»Ich war Lehrerin. Ich unterrichte jetzt auf dem Vordeck. Thema heute: Geduld. Alle durchgefallen.«", "»Neun Tage auf dem Meer, neun am Kai. Am Kai ist es weiter.«"],
	"kaper": [[["!kaperer_weg"], "»Zweihundert Leute, Schmuck in den Mänteln, und kein Land lässt sie rein. Wir warten nur, bis sie wieder ablegen.«"]]}
const KISTEN := {
	"istanbul_insel/kiste_a": {"n": "Frachtkiste Korn", "drin": [["brot", 1], ["wasser", 1]]},
	"istanbul_insel/kiste_b": {"n": "Arztkoffer", "schloss": 50, "drin": [["tran", 2], ["tang", 3]]},
	"istanbul_insel/kiste_c": {"n": "Katzenkiste", "drin": [["buch_is", 1], ["fisch", 4]]}}
const NEBEN := {"is_schiff": ["Tag neun", {
	1: "Vor der Prinzeninsel liegt die Umut, ein Kornfrachter mit 214 Leuten vom Schwarzen Meer. Vierzig davon haben Fieber, und Hafenarzt Selim lässt keinen an Land. Kapitänin Oksana hat noch Wasser für zwei Tage. Bevor jemand entscheidet, sollte jemand nachsehen, was es überhaupt ist: am Trinkwassertank und an den Krankenliegen.",
	2: "Das Fieber kommt aus dem Tank, das ist nicht ansteckend. Dr. Selim sollte das wissen. Falls es noch etwas anderes an Bord gibt, sollte er auch das wissen.",
	9: "Die Umut liegt nicht mehr vor der Insel."}]}
const NEBEN_PERSON := {"is_schiff": "oksana"}
const TATEN := {
	"is_katzen": {"t": "In Istanbul sind 214 Leute an Land gegangen, und an Bord gingen vierzig Katzen.", "s": "»Vierzig Katzen im Gänsemarsch auf einen Frachter? Wer denkt sich so was aus? … Warum lachst du?«", "w": 8},
	"is_offen": {"t": "In Istanbul hast du ein Schiff an Land gelassen, auf dem niemand sicher war, was er hatte.", "s": "»Ihr habt sie reingelassen, gut. In Istanbul husten jetzt ein paar. Trotzdem gut. Glaube ich.«", "w": 2},
	"is_weg": {"t": "Vor Istanbul hat ein Schiff wieder abgelegt, mit 214 Leuten, und du hast die Leine geworfen.", "s": "»Die Umut hat bei uns gefunkt. Ob wir Platz haben. Sie sagten, sie hätten schon überall gefragt.«", "w": -13}}
const MEINUNG := {
	"is_katzen": {"kira": [2, "Ich habe eine getragen. Sie hat mich angesehen, als wäre ich das Personal."], "zehn": [2, "EINE KATZE HAT AUF MIR GESCHLAFEN. ICH HABE MICH VIER STUNDEN NICHT BEWEGT."], "pip": [2, "Zweihundert Katzen. Endlich ein Hofstaat, der sich nichts gefallen lässt."]},
	"is_offen": {"kira": [1, "Tür auf. Und dann sehen wir weiter. Ist ja meistens so."], "pip": [0, "Ich hätte die Hustenden zumindest nach hinten gesetzt."]},
	"is_weg": {"kira": [-5, "Da waren Leute drauf, die uns gewunken haben. Beim ABLEGEN."], "zehn": [-5, "ICH HABE GEFRAGT, WOHIN SIE FAHREN. SIE WUSSTEN ES NICHT."], "pip": [-4, "Bei mir unten hat nie einer draußen gestanden. Nie. Das ist das Einzige, was ich vorweisen kann."]}}
const NACHKLANG := [
	[["schiff_katzen"], "Die Umut fährt jetzt Korn zwischen dem Schwarzen Meer und dem Goldenen Horn. Der Erste Offizier ist grau getigert und schläft auf der Seekarte."],
	[["schiff_rein"], "In Istanbul gab es drei Wochen lang einen Husten. Er ging vorbei, bei fast allen. Oksanas Leute haben die Krankenliegen getragen."],
	[["schiff_weg"], "Auf der Prinzeninsel stehen noch die Zelte. Dr. Selim hat sie nicht abgebaut. Er sagt, er wartet auf jemanden."]]
const START := {
	"oksana": [[["schiff_fertig"], "danach"], [["oksana_getroffen"], "wieder"]],
	"selim": [[["schiff_weg"], "leer"], [["schiff_fertig"], "danach"], [["selim_getroffen"], "wieder"]],
	"perihan": [[["schiff_katzen"], "stolz"], [["perihan_getroffen"], "wieder"]],
	"is_tank": [[["is_wasser"], "danach"]],
	"is_liegen": [[["schiff_fertig"], "leer"], [["is_husten"], "danach"]]}
const FRAGEN := {
	"cemal": {"an": {
		"danach": [{"t": "Könnt ihr 214 Leute von der Prinzeninsel holen?", "wenn": ["schiff_rein", "!is_faehre"], "zu": "faehre"}],
		"wieder": [{"t": "Kannst du 214 Leute von der Prinzeninsel holen?", "wenn": ["schiff_rein", "!is_faehre"], "zu": "faehre_allein"}]},
		"neu": {"faehre": {"t": "Zweihundertvierzehn? Defne! DEFNE! Mach Dampf, wir fahren beide! … Sie sagt, sie ist schneller drüben als ich. Das werden wir ja sehen.", "do": ["set:is_faehre", "ruf:4", "xp:90"], "a": [{"t": "Bitte kein Rennen.", "zu": ""}]},
			"faehre_allein": {"t": "Auf eine Fähre passen hundertzehn. Dann bräuchte ich ja … Nein. Doch. Sag der Blauen, sie soll die andere Hälfte nehmen. Aber sag ihr, es war meine Idee.", "do": ["set:is_faehre", "ruf:3", "xp:70"], "a": [{"t": "Selbstverständlich.", "zu": ""}]}}},
	"teemann": {"an": {"wieder": [{"t": "Was erzählt man sich über das Schiff vor der Insel?", "wenn": ["!schiff_fertig"], "zu": "schiff"}]},
		"neu": {"schiff": {"t": "Die einen sagen Pest, die anderen sagen Diebe. Ich sage: Vierzig Fieberkranke, alle vom selben Schiff, und die Ratten sind dicker als die Kapitänin. Wer Tee macht, fragt zuerst nach dem Wasser. Fragt da draußen jemand nach dem Wasser?", "do": ["quest:is_schiff:1"], "a": [{"t": "Jetzt schon.", "zu": ""}]}}}}
const D := {
"oksana": {
	"erst": {"t": "Stopp. Eine Leinenlänge Abstand, das ist Vorschrift, nicht meine. Hryhorenko, Kapitänin. Zweihundertvierzehn Leute, elf Kinder, ein Klavier ohne Beine. Wir liegen seit neun Tagen an einem Kai, an dem wir nicht liegen dürfen. Und du? Kommst du mit Papieren oder mit Wasser?", "do": ["set:oksana_getroffen", "quest:is_schiff:1"], "a": [
		{"t": "Was ist an Bord los?", "zu": "bord"},
		{"t": "Woher kommt ihr?", "zu": "woher"},
		{"t": "Mit Fragen.", "zu": "bord"}]},
	"woher": {"t": "Von einem Ort, der jetzt acht Meter tief liegt. Wir hatten Glück, wir hatten einen Frachter voll Korn. Man glaubt, Korn macht einen überall willkommen. Man glaubt viel auf See.", "a": [{"t": "Was ist an Bord los?", "zu": "bord"}]},
	"bord": {"t": "Vierzig mit Fieber. Bauchkrämpfe, Kopf, weiße Zunge. Angefangen hat es am vierten Tag. Der Doktor sagt: Seuche. Ich sage: Ich bin auch krank, und zwar vor Wut. Ich habe noch Wasser für zwei Tage. Danach fahre ich los, egal wohin, oder ich fahre in eure Stadt. Mitten rein.", "a": [
		{"t": "Darf ich mir das Wasser ansehen?", "zu": "wasser"},
		{"t": "Ist sonst noch jemand krank? Anders krank?", "zu": "anders"},
		{"t": "Gib mir einen Tag.", "zu": ""}]},
	"wasser": {"t": "Der Tank steht da, am Kai. Dreißig Jahre alt, war vorher in einer Farbenfabrik. Was? Schau nicht so. Es stand »ausgespült« drauf.", "a": [{"t": "Ich sehe nach.", "zu": ""}]},
	"anders": {"t": "Nein. … Warum fragst du?", "a": [
		{"t": "Du hast zu schnell geantwortet.", "probe": ["stimme", 6], "zu": "bohdan", "nein": "anders_nein"},
		{"t": "Ich bin nicht vom Hafen. Ich will nur, dass ihr da rauskommt.", "probe": ["reden", 50], "zu": "bohdan", "nein": "anders_nein"},
		{"t": "Nur so.", "zu": ""}]},
	"anders_nein": {"t": "Ich antworte immer schnell. Auf See hat man keine Zeit für das andere.", "a": [{"t": "Verstehe.", "zu": ""}]},
	"bohdan": {"t": "Mein Steuermann. Bohdan. Er hustet grau. Seit vor dem Auslaufen. Ich habe ihn in der Kettenkammer, allein, ich bringe ihm das Essen selbst. Wenn ich das sage, sind wir für immer die Pest. Wenn ich es nicht sage … Er hat uns durch zwei Stürme gebracht, verstehst du?", "do": ["set:is_husten", "xp:80"], "a": [
		{"t": "Er ist nicht allein. Auf seiner Brust schläft ein dicker Kater?", "wenn": ["perihan_pasa"], "zu": "pasa"},
		{"t": "Der Doktor muss es erfahren. Von dir oder von mir.", "zu": "sagen"},
		{"t": "Von mir erfährt es keiner.", "zu": "schweigen"}]},
	"pasa": {"t": "Woher weißt du …? Seit drei Tagen. Er ist einfach die Leine hochgelaufen. Einohrig, riesig, gibt Befehle. Seit er da ist, hustet Bohdan weniger. Und Ratten habe ich auch keine mehr gesehen in der Kammer. Nur in der Kammer nicht.", "do": ["set:is_ratten", "xp:60"], "a": [{"t": "Dann weiß ich, was euer Schiff braucht.", "zu": ""}]},
	"sagen": {"t": "Von mir. Ich bin keine, die andere vorschickt. Aber dann musst du ihm vorher das mit dem Wasser beweisen. Sonst hört er nur noch das eine Wort.", "do": ["set:oksana_sagt"], "a": [{"t": "Abgemacht.", "zu": ""}]},
	"schweigen": {"t": "Danke. Glaube ich. Ich weiß nicht, ob man sich dafür bedankt.", "a": [{"t": "Ich auch nicht.", "zu": ""}]},
	"wieder": {"t": "Leinenlänge. … Ach, was soll's. Komm her. Gibt es was Neues?", "a": [
		{"t": "Es ist euer Tank. Blei und alte Farbe.", "wenn": ["is_wasser", "!oksana_wasser"], "zu": "tankneu"},
		{"t": "Ist noch jemand krank? Anders krank?", "wenn": ["!is_husten"], "zu": "anders"},
		{"t": "Liegt bei Bohdan zufällig ein dicker Kater?", "wenn": ["is_husten", "perihan_pasa", "!is_ratten"], "zu": "pasa"},
		{"t": "Noch nicht.", "zu": ""}]},
	"tankneu": {"t": "Der Tank. Ich habe sie vergiftet. Ich habe jeden Morgen selbst ausgeschenkt, mit der Kelle, der Reihe nach, Kinder zuerst. … Gut. Gut. Das heißt, es hört auf, wenn man aufhört. IHOR! TANK ZU! ALLE BECHER ÜBER BORD!", "do": ["set:oksana_wasser", "xp:60"], "a": [{"t": "Du konntest es nicht wissen.", "zu": ""}]},
	"danach": {"t": "Ich stehe hier nur noch, weil ich meinen Beinen nicht traue. Land ist komisch. Es kommt einem nicht entgegen.", "a": [
		{"t": "Wie geht es Bohdan?", "zu": "bohdan2"}, {"t": "Willkommen in Istanbul.", "zu": ""}]},
	"bohdan2": {"t": "Er sitzt in der Sonne. Also: im Grau, an der Stelle, wo sie wäre. Er sagt, das Steuern übernimmt jetzt jemand anders.", "a": [{"t": "Gute Fahrt.", "zu": ""}]}},
"selim": {
	"erst": {"t": "Maske auf oder drei Schritte zurück. Danke. Arslan, Hafenarzt. Ich bin der, den gerade zweihundert Leute hassen. Ich kann es ihnen nicht verdenken, ich habe neun Tage nicht geschlafen, und ich mag mich auch nicht.", "do": ["set:selim_getroffen", "quest:is_schiff:1"], "a": [
		{"t": "Warum lassen Sie sie nicht rein?", "zu": "warum"},
		{"t": "Was haben die Leute?", "zu": "was"},
		{"t": "Schlafen Sie mal.", "zu": ""}]},
	"warum": {"t": "Vor sechs Jahren kam ein Schiff aus Süden. Drei Leute mit Husten. Ich sagte: Erkältung, kommt rein, trinkt Tee. Wir haben achthundert begraben. Ich kenne die Zahl so genau, weil ich die Löcher mitgezählt habe. Also frage ich diesmal lieber einmal zu viel.", "a": [
		{"t": "Was haben die Leute diesmal?", "zu": "was"}, {"t": "Das wusste ich nicht.", "zu": ""}]},
	"was": {"t": "Fieber, Krämpfe, Schwindel. Es könnte alles sein. Ich darf nicht an Bord, sie dürfen nicht runter, also rate ich aus zwanzig Metern Entfernung. Wenn Sie so mutig sind, schauen Sie sich die auf den Liegen an. Die hat man mir heute Nacht herübergeschoben, auf einer Tür.", "a": [{"t": "Mache ich.", "zu": ""}]},
	"wieder": {"t": "Haben Sie etwas für mich? Irgendetwas, das kein Verdacht ist?", "a": [
		{"t": "Es ist das Trinkwasser. Blei und Farbe aus dem Tank.", "wenn": ["is_wasser"], "zu": "wasser"},
		{"t": "Können Sie mich zusammenflicken?", "zu": "flick"},
		{"t": "Noch nicht.", "zu": ""}]},
	"flick": {"t": "Ausgerechnet jemand mit einer Wunde. Sie glauben nicht, wie mich das freut. Etwas, das man nähen kann!", "do": ["heile"], "a": [{"t": "Gern geschehen.", "zu": ""}]},
	"wasser": {"t": "Blei. BLEI! Darauf hätte ich … Weiße Zunge, Koliken, natürlich! Das ist nicht ansteckend! Das ist nur furchtbar! Dann könnten sie … Warten Sie. Bevor ich die Leine löse: Gibt es an Bord irgendetwas anderes? Sagen Sie es mir jetzt. Ich werde nicht schreien.", "a": [
		{"t": "Einer hustet grau. Er ist allein in einer Kammer, von Anfang an.", "wenn": ["is_husten"], "zu": "husten"},
		{"t": "Nein. Nur das Wasser.", "wenn": ["is_husten"], "zu": "luege"},
		{"t": "Nicht, dass ich wüsste.", "wenn": ["!is_husten"], "zu": "rein"},
		{"t": "Moment. Ich frage noch einmal nach.", "zu": ""}]},
	"rein": {"t": "Dann … dann machen wir die Leine los. Ich mache sie los. Kommen Sie, halten Sie mal das andere Ende, meine Hände zittern. Es ist nur Schlafmangel. Es ist fast nur Schlafmangel.", "do": ["set:schiff_rein", "set:schiff_fertig", "quest:is_schiff:9", "tat:is_offen", "ruf:6", "xp:200"], "a": [{"t": "(Die Leine lösen.)", "zu": ""}]},
	"luege": {"t": "Gut. Gut! Ich glaube Ihnen. Ich will Ihnen so gern glauben, dass ich gar nicht weiterfrage. Das ist vermutlich ein Fehler. Helfen Sie mir mit der Leine.", "do": ["set:schiff_rein", "set:schiff_fertig", "set:is_gelogen", "quest:is_schiff:9", "tat:is_offen", "ruf:4", "xp:140"], "a": [{"t": "(Die Leine lösen und nichts sagen.)", "zu": ""}]},
	"husten": {"t": "… Danke. Nein, wirklich. Vor sechs Jahren hat mir das keiner gesagt. Einer, in einer Kammer, von Anfang an. Das ist gut gemacht. Das ist besser, als ich es damals gemacht habe. Der Grauhusten springt nicht von Mensch zu Mensch. Er reist mit den Ratten.", "do": ["set:selim_weiss", "xp:90"], "a": [
		{"t": "Vierzig Katzen an Bord, und Bohdan zu Perihan ins Haus.", "wenn": ["perihan_ja"], "zu": "katzen"},
		{"t": "Dann schicken Sie sie weg?", "zu": "wegfrage"},
		{"t": "Ratten. Ich kenne da jemanden mit Katzen.", "wenn": ["!perihan_ja"], "zu": "ratten"}]},
	"ratten": {"t": "Perihan? Die redet seit dem letzten Bürgermeister mit keinem mehr, der auf zwei Beinen läuft. Versuchen Sie es. Ich warte. Ich habe Übung.", "a": [{"t": "Bis gleich.", "zu": ""}]},
	"wegfrage": {"t": "Das Protokoll sagt: ja. Leinen los, dreißig Seemeilen Abstand. Ich habe das Protokoll geschrieben. Nach den achthundert. Sagen Sie mir, dass es falsch ist. Oder sagen Sie mir, dass es richtig ist. Aber sagen Sie es.", "a": [
		{"t": "Halten Sie sich ans Protokoll.", "zu": "weg"},
		{"t": "Es ist falsch. Es muss anders gehen.", "zu": "ratten"}]},
	"weg": {"t": "Er unterschreibt. Die Leinen werden losgeworfen, von Leuten in Masken. Auf dem Vordeck unterrichtet eine Lehrerin, sie unterbricht nicht. Als die Umut abdreht, winken ein paar Kinder, weil man bei Schiffen winkt. Selim winkt zurück, mit der Hand, in der er den Stift hat.", "do": ["set:schiff_weg", "set:schiff_fertig", "quest:is_schiff:9", "tat:is_weg", "ruf:-9", "xp:80"], "a": [{"t": "(Dem Schiff nachsehen.)", "zu": ""}]},
	"katzen": {"t": "Katzen. Vierzig Katzen als medizinische Maßnahme. Das steht in keinem Lehrbuch. Das schreibe ICH in ein Lehrbuch! Und Bohdan auf Perihans Veranda, sie hatte den Husten schon, als Mädchen, sie bekommt ihn nicht noch mal. Los! Los, bevor ich einschlafe!", "a": [
		{"t": "Öffnen Sie die Laufplanke.", "zu": "katzen2"}]},
	"katzen2": {"t": "Vierzig Katzen gehen an Bord, eine nach der anderen, als hätten sie das Schiff bestellt. Zweihundertvierzehn Menschen kommen ihnen entgegen. Auf der Planke ist es eng, und niemand drängelt. Ganz zum Schluss trägt Oksana einen grauen Mann an Land, und auf seiner Brust liegt ein einohriger Kater und duldet das Ganze.", "do": ["set:schiff_rein", "set:schiff_katzen", "set:schiff_fertig", "quest:is_schiff:9", "tat:is_katzen", "ruf:15", "xp:360"], "a": [{"t": "(Platz machen.)", "zu": ""}]},
	"danach": {"t": "Ich habe elf Stunden geschlafen. Als ich aufwachte, saß jemand auf meinem Gesicht. Er schnurrte.", "a": [
		{"t": "Können Sie mich zusammenflicken?", "zu": "flick"}, {"t": "Gute Besserung, Doktor.", "zu": ""}]},
	"leer": {"t": "Das Protokoll hat funktioniert. Niemand in der Stadt hustet. Ich sage mir das. Ich sage es mir ziemlich oft.", "a": [
		{"t": "Können Sie mich zusammenflicken?", "zu": "flick"}, {"t": "(Gehen.)", "zu": ""}]}},
"perihan": {
	"erst": {"t": "Leise. Efendi schläft, Şeker schläft, Minister schläft auf deinem Fuß. Nicht bewegen. … So. Jetzt ist er weg. Wer bist du, und wer hat dir erlaubt, so zu trampeln?", "do": ["set:perihan_getroffen"], "a": [
		{"t": "Wie viele Katzen sind das?", "zu": "viele"},
		{"t": "Da draußen liegt ein Schiff mit 214 Leuten.", "zu": "schiff"},
		{"t": "(Auf Zehenspitzen gehen.)", "zu": ""}]},
	"viele": {"t": "Zweihundert. Zweihundertvier mit denen, die nicht zugeben, dass sie hier wohnen. Als das Wasser stieg, haben die Leute ihre Kinder mitgenommen und ihre Töpfe. Und die Katzen haben sie am Kai gelassen. Mit einer Schüssel. Ich habe die Schüsseln noch.", "a": [
		{"t": "Fehlt gerade eine?", "zu": "pasa"}, {"t": "Da draußen liegt ein Schiff mit 214 Leuten.", "zu": "schiff"}]},
	"pasa": {"t": "Woher weißt du das? Paşa. Einohrig, dreizehn Kilo, schlechter Charakter. Seit drei Nächten fort. Er geht sonst nie weg. Er hält nichts von der Welt.", "do": ["set:perihan_pasa"], "a": [
		{"t": "Ich glaube, ich weiß, auf wessen Brust er liegt.", "wenn": ["is_ratten"], "zu": "pasa2"},
		{"t": "Ich halte die Augen offen.", "zu": ""}]},
	"pasa2": {"t": "Auf dem Schiff? Bei einem Kranken? Paşa? Der hat noch nie jemanden getröstet! Mich hat er elf Jahre lang nur angesehen! … Dann ist das ein guter Mensch, da drüben. Dann ist das ein sehr guter Mensch. Was braucht ihr?", "a": [{"t": "Vierzig Katzen und ein Bett.", "zu": "ja"}]},
	"schiff": {"t": "Leute. Ich habe genug von Leuten. Die kommen, die wollen was, dann steigt das Wasser, und dann lassen sie jemanden mit einer Schüssel zurück.", "a": [
		{"t": "Diese hier wurden selbst zurückgelassen. Ohne Schüssel.", "probe": ["reden", 52], "zu": "ohne", "nein": "schiff_nein"},
		{"t": "(Fünf Fische hinlegen und still sitzen.)", "wenn": ["hat:fisch:5"], "zu": "sitzen"},
		{"t": "(Dich auf den Boden legen und warten, bis eine Katze kommt.)", "wenn": ["max:kopf:3"], "zu": "liegen"},
		{"t": "Verstehe.", "zu": ""}]},
	"schiff_nein": {"t": "Siehst du Minister? Er hat gegähnt. Er merkt, wenn einer etwas auswendig gelernt hat.", "a": [{"t": "Guten Tag, Minister.", "zu": ""}]},
	"sitzen": {"t": "Zwanzig Minuten lang passiert nichts. Dann kommen sie, von allen Seiten, und fressen dir aus der Hand. Perihan sieht zu. »Die meisten reden die ganze Zeit«, sagt sie. »Was willst du?«", "do": ["nimm:fisch:5", "xp:60"], "a": [{"t": "Vierzig Katzen und ein Bett. Für das Schiff.", "zu": "ja"}]},
	"liegen": {"t": "Du liegst. Der Boden ist kalt. Irgendwann liegt etwas Warmes auf deinem Bauch, dann noch etwas, dann bist du ein Möbelstück. »Der hat keinen einzigen Gedanken im Kopf«, sagt Perihan anerkennend. »Dem kann man trauen. Was brauchst du, Kind?«", "do": ["xp:90"], "a": [{"t": "Vierzig Katzen. Für das Schiff. Da sind Ratten.", "zu": "ja"}]},
	"ohne": {"t": "… Ohne Schüssel. Und mit Kindern? Und keiner lässt sie rein, weil sie krank sein könnten. Ja. So haben sie das mit den Katzen auch gesagt. Was braucht ihr?", "a": [{"t": "Vierzig Katzen gegen die Ratten an Bord und ein Bett für einen Kranken.", "zu": "ja"}]},
	"ja": {"t": "Vierzig. Ich suche sie aus, nach Charakter. Nicht Minister, der wird seekrank. Und das Bett steht auf der Veranda, ich hatte den Husten mit neun, mich nimmt er nicht mehr. Aber eins sage ich dir: Wenn das Schiff ablegt, nehmen sie die Katzen MIT. Schriftlich.", "do": ["set:perihan_ja", "xp:80"], "a": [{"t": "Schriftlich. Ich sage es Selim.", "zu": ""}]},
	"wieder": {"t": "Du trampelst schon weniger.", "a": [
		{"t": "Fehlt gerade eine Katze?", "wenn": ["!perihan_pasa"], "zu": "pasa"},
		{"t": "Ich weiß, auf wessen Brust Paşa liegt.", "wenn": ["is_ratten", "perihan_pasa", "!perihan_ja"], "zu": "pasa2"},
		{"t": "Reden wir noch einmal über das Schiff.", "wenn": ["!perihan_ja", "!schiff_fertig"], "zu": "schiff"},
		{"t": "Darf ich mich zu ihnen legen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "(Auf Zehenspitzen gehen.)", "zu": ""}]},
	"ruhe": {"t": "Such dir einen Platz, wo keiner liegt. Den gibt es nicht. Also leg dich dazu.", "do": ["ruhe"], "a": [{"t": "(Unter Katzen aufwachen.)", "zu": ""}]},
	"stolz": {"t": "Paşa hat geschrieben. Also, die Kapitänin hat geschrieben, und Paşa ist über die Tinte gelaufen. Sie wollen nächsten Monat mit Fisch kommen. Mit Fisch! Und einer hat gefragt, ob ich mitfahren will. Ich! Auf ein Schiff!", "a": [
		{"t": "Darf ich mich zu ihnen legen? (heilt vollständig)", "zu": "ruhe"}, {"t": "Fahren Sie mit.", "zu": ""}]}},
"is_tank": {
	"erst": {"t": "Ein Tank aus rostigem Stahl. Unter dem Rost blättert Farbe, unter der Farbe steht in drei Sprachen: NUR FÜR LACKE. Am Hahn hängt eine Kelle.", "a": [
		{"t": "Eine Probe gegen das Licht halten und an der Zunge prüfen.", "probe": ["heilen", 42], "zu": "blei", "nein": "nein"},
		{"t": "Die Innenwand anbohren.", "probe": ["mechanik", 46], "zu": "blei", "nein": "nein"},
		{"t": "Trinken. Einen großen Schluck.", "wenn": ["min:kraft:7"], "zu": "trinken"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Das Wasser ist trüb. Alles Wasser ist trüb. Du bist dir nicht sicher genug, um es laut zu sagen.", "a": [{"t": "Anders versuchen.", "zu": "erst"}, {"t": "Lassen.", "zu": ""}]},
	"trinken": {"t": "Süß. Das ist das Schlimme an Blei, es schmeckt süß. Eine Stunde später liegst du hinter dem Tank und weißt alles, was es über dieses Wasser zu wissen gibt.", "do": ["wunde:kopf", "zeit:2"], "a": [{"t": "Ergebnis: eindeutig.", "zu": "blei"}]},
	"blei": {"t": "Blei. Und ein Lack, der »Meeresblau« heißt. Vierzig Leute haben ihn getrunken, weil auf dem Tank »ausgespült« stand. Es ist kein Fieber, das springt. Es ist nur Gift.", "do": ["set:is_wasser", "quest:is_schiff:2", "xp:110"], "a": [{"t": "Selim muss das wissen.", "zu": ""}]},
	"danach": {"t": "Jemand hat den Hahn mit Draht zugebunden und einen Totenkopf daraufgemalt. Der Totenkopf trägt eine Kapitänsmütze.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"is_liegen": {
	"erst": {"t": "Drei Liegen, drei Leute, dreimal weiße Zunge und dasselbe Zittern. Der dritte hat einen grauen Fleck am Ärmel. Es ist nicht sein eigener.", "a": [
		{"t": "Den Fleck genauer ansehen.", "probe": ["heilen", 38], "zu": "fleck", "nein": "nein"},
		{"t": "Freundlich fragen, wem er die Jacke geliehen hat.", "probe": ["reden", 40], "zu": "fleck", "nein": "nein"},
		{"t": "Nanoverband dalassen. (1 Nanoverband)", "wenn": ["hat:tang:1"], "zu": "verband"},
		{"t": "Sie schlafen lassen.", "zu": ""}]},
	"nein": {"t": "»Tee«, sagt der Mann. »Nur Tee.« Er schaut dabei nicht dich an, sondern das Schiff.", "a": [{"t": "Gute Besserung.", "zu": ""}]},
	"verband": {"t": "Der Verband hilft nicht gegen das, was sie haben. Aber einer nimmt deine Hand und lässt sie eine Weile nicht los, und das hilft offenbar doch.", "do": ["nimm:tang:1", "ruf:2", "xp:30"], "a": [{"t": "Bis bald.", "zu": ""}]},
	"fleck": {"t": "Grauer Auswurf. Das hat mit dem Fieber nichts zu tun. »Die Jacke war für Bohdan«, sagt der Mann leise. »Unten ist es kalt. Bitte sag nichts. Er ist der beste Steuermann vom ganzen Schwarzen Meer.«", "do": ["set:is_husten", "xp:80"], "a": [{"t": "Ich rede zuerst mit der Kapitänin.", "zu": ""}]},
	"danach": {"t": "Der dritte Mann sieht dich an und legt den Finger auf die Lippen.", "a": [{"t": "Nicken.", "zu": ""}]},
	"leer": {"t": "Die Liegen sind leer und ordentlich zusammengelegt. Auf einer schläft eine Katze.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"is_napf": {
	"erst": {"t": "Neun Näpfe aus Messing, blank geleckt. Hinter dem Haus stehen noch hundert andere, aus Plastik, aus Blech, aus Porzellan. In jeden ist ein Name geritzt, und kein Name ist der einer Katze.", "a": [
		{"t": "Einen Fisch hineinlegen.", "wenn": ["hat:fisch:1"], "zu": "fisch"}, {"t": "Weitergehen.", "zu": ""}]},
	"fisch": {"t": "Eine graue Pfote kommt unter der Veranda hervor, prüft die Lage und nimmt den Fisch mit. Ein Danke gibt es nicht. Es ist trotzdem eines.", "do": ["nimm:fisch:1", "einmal:napf_dank:xp:25"], "a": [{"t": "Bitte sehr.", "zu": ""}]}}}
