extends Node
## Dialoge als Daten.
## Knoten: "t" Text, "do" Wirkungen beim Betreten, "a" Antworten.
## Antwort: "t" Text, "zu" Zielknoten ("" = Ende), "wenn" Bedingungen, "probe" [Fertigkeit/Attribut, Wert], "do" Wirkungen.
## Bedingungen: "flagge", "!flagge", "hat:ding:zahl", "geld:zahl", "quest:id:stufe" (genau), "begleiter", "!begleiter"
## Wirkungen: "set:x", "gib:ding:zahl", "nimm:ding:zahl", "geld:+n", "xp:n", "quest:id:stufe", "laden:x", "heile",
##            "kampf:gruppe", "beitritt", "austritt", "ende:x", "weg:marke", "ruhe", "start:knoten"

func start_knoten(id: String) -> String:
	var S := Spiel
	match id:
		"wiebke":
			if S.f("ende_da"): return "fertig"
			if not S.f("wiebke_getroffen"): return "erst"
			return "wieder"
		"hauke": return "wieder" if S.f("hauke_getroffen") else "erst"
		"onno": return "wieder" if S.f("onno_getroffen") else "erst"
		"suder": return "wieder" if S.f("suder_getroffen") else "erst"
		"grete":
			if S.f("begleiter"): return "unterwegs"
			if S.f("ida_frei"): return "dank"
			return "wieder" if S.f("grete_getroffen") else "erst"
		"mirko":
			if S.f("dieb_geloest"): return "danach"
			return "wieder" if S.f("mirko_getroffen") else "erst"
		"pelle":
			if S.f("seehund"): return "danach"
			if S.quest("wasserdieb") == 2: return "spur"
			return "erst"
		"brod": return "wieder" if S.f("brod_getroffen") else "erst"
		"wache": return "erst"
		"rahel":
			if S.f("rahel_freund"): return "freund"
			if S.f("ida_frei"): return "danach"
			return "wieder" if S.f("rahel_getroffen") else "erst"
		"ida":
			if S.ort == "riff": return "kaefig"
			return "heim" if S.f("ida_heim") else "heim_erst"
		"waerter": return "wieder" if S.f("waerter_getroffen") else "erst"
	return "erst"

const D := {
"hauke": {
	"erst": {"t": "Halt. Ach, du bist's, der Lotse. Entschuldige, die Sonne steht mir im Gesicht. Wiebke sucht dich, vorn am Rumpf der Henrike. Es geht um das Licht.", "do": ["set:hauke_getroffen"], "a": [
		{"t": "Welches Licht?", "zu": "licht"},
		{"t": "Hast du eine Waffe für mich übrig?", "zu": "waffe"},
		{"t": "Ich gehe zu ihr.", "zu": ""}]},
	"licht": {"t": "Turm 9, ganz hinten am Beckenrand. Drei Nächte schon. Lang, kurz, kurz, Pause. Mein Großvater hat erzählt, das Ding habe zuletzt geblinkt, als noch Wasser da war.", "a": [
		{"t": "Hast du eine Waffe für mich übrig?", "zu": "waffe"},
		{"t": "Dann frage ich Wiebke.", "zu": ""}]},
	"waffe": {"t": "Nimm den Bootshaken. Damit triffst du über ein Feld hinweg, die Krabben kommen gar nicht erst an dich ran. Und achte auf den Wind, wenn du schießt. Der dreht hier jede Runde.", "do": ["einmal:hauke_waffe:gib:haken:1"], "a": [{"t": "Danke, Hauke.", "zu": ""}]},
	"wieder": {"t": "Alles ruhig. So ruhig, wie es auf einem Meeresgrund eben ist.", "a": [
		{"t": "Hast du eine Waffe für mich übrig?", "wenn": ["!hauke_waffe"], "zu": "waffe"},
		{"t": "Was erwartet mich da draußen?", "zu": "rat"},
		{"t": "Halt die Stellung.", "zu": ""}]},
	"rat": {"t": "Im Walfriedhof Stelzkrabben. Im Rippenriff Rahels Strandräuber, die lassen manchmal mit sich reden. Und am Turm laufen Bojen auf drei Beinen herum. Mit denen redet keiner.", "a": [{"t": "Gut zu wissen.", "zu": ""}]}},

"wiebke": {
	"erst": {"t": "Da bist du ja. Der letzte ausgebildete Lotse der Küste, und seit vierzig Jahren gibt es nichts zu lotsen. Bis vor drei Nächten. Turm 9 blinkt. Ich will wissen, wer da oben sitzt und was er uns sagen will.", "do": ["set:wiebke_getroffen", "quest:blinken:1"], "a": [
		{"t": "Kann niemand den Code lesen?", "zu": "code"},
		{"t": "Was ist Turm 9 überhaupt?", "zu": "turm"},
		{"t": "Was springt für mich dabei heraus?", "zu": "lohn"},
		{"t": "Ich mache mich auf den Weg.", "zu": "los"}]},
	"code": {"t": "Ida Lührs könnte es. Unsere Funkerin. Vor einer Woche hat Rahel Rippenbrecherin sie draußen bei der Antenne geschnappt und ins Rippenriff geschleppt. Ihre Schwester Grete läuft seitdem Löcher in das Salz.", "do": ["quest:funkerin:1"], "a": [
		{"t": "Was ist Turm 9 überhaupt?", "zu": "turm"},
		{"t": "Ich hole Ida zurück.", "zu": "los"}]},
	"turm": {"t": "Ein Leuchtturm mit Rohren, so dick wie ein Haus. Niemand geht hin, weil die Wachbojen auf alles schießen, was keine Losung kennt. Der alte Brod behauptet, er kenne sie noch. Der behauptet viel.", "a": [
		{"t": "Kann niemand den Code lesen?", "zu": "code", "wenn": ["quest:funkerin:0"]},
		{"t": "Ich mache mich auf den Weg.", "zu": "los"}]},
	"lohn": {"t": "Sechzig Tropfen sofort. Und wenn du mit Antworten zurückkommst, einen Platz am Kapitänstisch. Der Tisch ist schief, aber er gehört dir.", "do": ["einmal:lohn:geld:60"], "a": [
		{"t": "Kann niemand den Code lesen?", "zu": "code"},
		{"t": "Abgemacht.", "zu": "los"}]},
	"los": {"t": "Der Weg führt durchs Tor im Süden. Verlier keine Zeit. Ich habe ein Gefühl im Knie, und das hatte ich zuletzt vor der großen Ebbe.", "a": [{"t": "Bis bald.", "zu": ""}]},
	"wieder": {"t": "Und? Was sagt der Turm?", "a": [
		{"t": "Das Meer kommt zurück. Du musst die Leute auf die Henrike bringen.", "wenn": ["wissen_flut", "!evakuiert"], "zu": "flut"},
		{"t": "Ida ist frei.", "wenn": ["ida_frei", "!ida_gemeldet"], "zu": "ida"},
		{"t": "Kann niemand den Code lesen?", "wenn": ["quest:funkerin:0"], "zu": "code"},
		{"t": "Kann ich hier schlafen? (heilt vollständig, kostet einen Tag)", "zu": "ruhe"},
		{"t": "Ich arbeite daran.", "zu": ""}]},
	"ruhe": {"t": "Meine Koje ist frei. Ich schlafe seit dem Blinken ohnehin nicht.", "do": ["ruhe"], "a": [{"t": "Danke, Wiebke.", "zu": ""}]},
	"ida": {"t": "Ich habe sie schon funken hören, schief wie immer. Gut gemacht. Hier, achtzig Tropfen, und keine Widerrede.", "do": ["set:ida_gemeldet", "geld:80", "xp:80"], "a": [
		{"t": "Das Meer kommt zurück. Du musst die Leute auf die Henrike bringen.", "wenn": ["wissen_flut", "!evakuiert"], "zu": "flut"},
		{"t": "Gern geschehen.", "zu": ""}]},
	"flut": {"t": "Das Meer. Kind, hier haben Leute Gärten im Salz angelegt. Wenn ich zweihundert Menschen auf ein Wrack jage und es bleibt trocken, bin ich die längste Zeit Hafenmeisterin gewesen. Gib mir einen Grund.", "do": ["quest:warnung:1"], "a": [
		{"t": "Hier, das Logbuch von Turm 9. Lies die letzten Seiten.", "wenn": ["hat:logbuch:1"], "zu": "ueberzeugt"},
		{"t": "Ida hat den Code selbst gelesen. Frag sie.", "wenn": ["ida_heim", "ida_code"], "zu": "ueberzeugt"},
		{"t": "Pelle versteckt einen jungen Seehund. Woher kommt der wohl?", "wenn": ["seehund"], "zu": "seehund"},
		{"t": "Lieber hundertmal umsonst umgezogen als einmal ertrunken.", "probe": ["reden", 50], "zu": "ueberzeugt", "nein": "zweifel"},
		{"t": "Ich komme wieder, wenn ich Beweise habe.", "zu": ""}]},
	"zweifel": {"t": "Schöner Satz. Ich brauche aber etwas, das ich den Leuten auf den Tisch legen kann.", "a": [{"t": "Dann bringe ich dir etwas.", "zu": ""}]},
	"seehund": {"t": "Ein Seehund. Lebend. Dann ist irgendwo Wasser, und es ist näher als vierzig Jahre. Verdammt. Mein Knie hatte recht.", "a": [{"t": "Dein Knie hat immer recht.", "zu": "ueberzeugt"}]},
	"ueberzeugt": {"t": "Gut. Ich lasse die Glocke läuten. Bis übermorgen ist jeder an Bord, vom Säugling bis zum alten Brod. Sorg du dafür, dass Onno die Henrike dicht bekommt. Ein Wrack voller Löcher rettet niemanden.", "do": ["set:evakuiert", "quest:warnung:9", "xp:150", "ton:glocke"], "a": [{"t": "Ich kümmere mich darum.", "zu": ""}]},
	"fertig": {"t": "Es ist entschieden.", "a": [{"t": "Ja.", "zu": ""}]}},

"onno": {
	"erst": {"t": "Vorsicht, frischer Teer. Der letzte, den ich habe. Ich bin Onno, ich baue Schiffe. Rückwärts, meistens: Ich nehme sie auseinander und verkaufe die Teile.", "do": ["set:onno_getroffen"], "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:onno"]},
		{"t": "Könnte die Henrike je wieder schwimmen?", "zu": "rumpf"},
		{"t": "Ein andermal.", "zu": ""}]},
	"wieder": {"t": "Na, Lotse? Kaufen, verkaufen oder Luftschlösser?", "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:onno"]},
		{"t": "Könnte die Henrike je wieder schwimmen?", "wenn": ["quest:rumpf:0"], "zu": "rumpf"},
		{"t": "Hier sind drei Fässer Teer.", "wenn": ["quest:rumpf:1", "hat:teer:3"], "zu": "dicht"},
		{"t": "Zwei Fässer Teer. Ich helfe dir beim Kalfatern, dann reicht das.", "wenn": ["quest:rumpf:1", "hat:teer:2", "!hat:teer:3"], "probe": ["mechanik", 50], "zu": "dicht2", "nein": "zuwenig"},
		{"t": "Hast du etwas über Sperrwerkspumpen?", "wenn": ["wissen_flut"], "zu": "pumpe"},
		{"t": "Bis später.", "zu": ""}]},
	"rumpf": {"t": "Schwimmen? Worin denn? Na ja, möglich wäre es. Drei Fässer Teer, eine Woche Fluchen, und sie wäre dicht wie ein Ei. Im Walfriedhof liegt ein Kutter, der hatte Teer geladen. Rahels Bande sitzt auch auf einem Fass.", "do": ["quest:rumpf:1"], "a": [
		{"t": "Ich bringe dir den Teer.", "zu": "warum"},
		{"t": "Nur so eine Frage.", "zu": ""}]},
	"warum": {"t": "Du meinst das ernst. Hör mal, ich habe diesem Schiff nie etwas Tragendes abgeschraubt. Meine Frau hat mich dafür ausgelacht. Bring mir den Teer, dann lache ich zurück.", "a": [{"t": "Abgemacht.", "zu": ""}]},
	"dicht": {"t": "Drei Fässer! Schau dir das an, schwarz wie die Nacht. Gib mir zwei Leute und lass mich in Ruhe. Die Henrike wird schwimmen, und wenn es nur aus Trotz ist.", "do": ["nimm:teer:3", "set:rumpf_dicht", "quest:rumpf:9", "xp:160", "geld:60", "gib:tran:1"], "a": [{"t": "Du bist ein guter Mann, Onno.", "zu": ""}]},
	"dicht2": {"t": "Du setzt die Naht schräg an? Das spart ja ein ganzes Fass. Wer hat dir das beigebracht? Gut, machen wir es so. Die Henrike wird dicht.", "do": ["nimm:teer:2", "set:rumpf_dicht", "quest:rumpf:9", "xp:190", "geld:60"], "a": [{"t": "Ein Lotse kennt seine Schiffe.", "zu": ""}]},
	"zuwenig": {"t": "Nett gemeint, aber so, wie du den Spachtel hältst, brauche ich danach vier Fässer. Bring mir ein drittes.", "a": [{"t": "Schon gut.", "zu": ""}]},
	"pumpe": {"t": "Große Dinger. Wenn die sterben, dann immer an der Spule. Ich habe noch eine liegen, neunzig Tropfen, weil Kupfer nicht auf Bäumen wächst. Bäume übrigens auch nicht mehr.", "a": [
		{"t": "Zeig mir deine Ware.", "zu": "", "do": ["laden:onno"]}, {"t": "Ich überlege es mir.", "zu": ""}]}},

"suder": {
	"erst": {"t": "Setz dich, Zunge raus. Nein? Dann bist du gesund oder unhöflich. Süder, Ärztin. Ich behandle Salzlunge, Sonnenstich und Dummheit, das Letzte nur gegen Aufpreis.", "do": ["set:suder_getroffen"], "a": [
		{"t": "Flick mich zusammen. (15 Tropfen)", "wenn": ["geld:15"], "zu": "geflickt"},
		{"t": "Was hast du auf Lager?", "zu": "", "do": ["laden:suder"]},
		{"t": "Warum regnet es eigentlich nie?", "zu": "regen"},
		{"t": "Auf Wiedersehen.", "zu": ""}]},
	"wieder": {"t": "Wer blutet?", "a": [
		{"t": "Ich. (15 Tropfen)", "wenn": ["geld:15"], "zu": "geflickt"},
		{"t": "Was hast du auf Lager?", "zu": "", "do": ["laden:suder"]},
		{"t": "Warum regnet es eigentlich nie?", "wenn": ["!regen"], "zu": "regen"},
		{"t": "Kannst du mir etwas beibringen?", "wenn": ["!gelernt"], "zu": "lehre"},
		{"t": "Niemand. Bis dann.", "zu": ""}]},
	"geflickt": {"t": "Halt still. So. Die Narbe wird hübsch, die Geschichte dazu musst du dir selbst ausdenken.", "do": ["geld:-15", "heile"], "a": [{"t": "Danke, Doktor.", "zu": ""}]},
	"regen": {"t": "Weil Regen Meer ist, das spazieren geht. Kein Meer, kein Regen. Unsere Brunnen fallen jedes Jahr um eine Handbreit. Ich gebe Kielholm noch zwölf Jahre. Sag das nicht Wiebke, sie weiß es schon.", "do": ["set:regen", "xp:25"], "a": [{"t": "Zwölf Jahre.", "zu": ""}]},
	"lehre": {"t": "Zeig mir deine Hände. Ruhig genug. Komm, ich zeige dir, wie man einen Tangverband wickelt, der auch hält.", "do": ["set:gelernt", "fert:heilen:12", "gib:tang:2"], "a": [{"t": "Das merke ich mir.", "zu": ""}]}},

"grete": {
	"erst": {"t": "Wenn du Wetter reden willst: heiß. Sonst noch was? Meine Schwester sitzt bei den Strandräubern in einem Käfig, und Wiebke sagt, ich soll warten. Ich bin schlecht im Warten.", "do": ["set:grete_getroffen", "quest:funkerin:1"], "a": [
		{"t": "Dann komm mit. Wir holen sie zurück.", "zu": "mit"},
		{"t": "Was wollen die von Ida?", "zu": "warum"},
		{"t": "Wiebke hat recht. Warte hier.", "zu": "sauer"}]},
	"warum": {"t": "Funken soll sie. Rahel glaubt, da draußen gibt es noch Schiffe, die man plündern kann. Die Frau hat Hunger und eine große Axt, das ist keine gute Mischung.", "a": [
		{"t": "Komm mit. Wir holen sie zurück.", "zu": "mit"}, {"t": "Ich überlege mir etwas.", "zu": ""}]},
	"sauer": {"t": "Das hat mein Vater auch immer gesagt. Er wartet jetzt im Walfriedhof.", "a": [{"t": "Tut mir leid.", "zu": ""}]},
	"mit": {"t": "Endlich einer, der Sätze zu Ende denkt. Die Harpune ist geölt. Du redest, ich ziele.", "do": ["beitritt", "xp:30"], "a": [{"t": "Los geht's.", "zu": ""}]},
	"wieder": {"t": "Und? Reden wir noch oder gehen wir?", "a": [
		{"t": "Wir gehen. Komm mit.", "zu": "mit"}, {"t": "Noch nicht.", "zu": ""}]},
	"unterwegs": {"t": "Ich bin hinter dir. Was gibt es?", "a": [
		{"t": "Was hältst du von der Lage?", "zu": "lage"},
		{"t": "Warte in Kielholm auf mich.", "zu": "warte"}, {"t": "Nichts. Weiter.", "zu": ""}]},
	"lage": {"t": "Zu viel Himmel, zu wenig Wasser. Aber besser hier draußen als am Zaun stehen und Salz zählen.", "a": [{"t": "Weiter.", "zu": ""}]},
	"warte": {"t": "Du weißt, was ich vom Warten halte. Na gut. Ich bin am Boot.", "do": ["austritt"], "a": [{"t": "Bis dann.", "zu": ""}]},
	"dank": {"t": "Ida schnarcht wieder zwei Boote weiter. Das ist das schönste Geräusch auf dem ganzen Meeresgrund. Ich schulde dir etwas.", "a": [
		{"t": "Dann komm mit zum Turm.", "zu": "mit"}, {"t": "Schon gut.", "zu": ""}]}},

"mirko": {
	"erst": {"t": "Finger weg vom Hahn! Entschuldige. Ich brenne Süßwasser aus Salzlake, vierhundert Liter am Tag. Und jede Nacht fehlen zehn. Jemand trinkt der Stadt das Leben weg.", "do": ["set:mirko_getroffen"], "a": [
		{"t": "Ich sehe mich mal um.", "zu": "auftrag"},
		{"t": "Nicht mein Problem.", "zu": ""}]},
	"auftrag": {"t": "Wirklich? Rechts hinter dem Kessel ist der Boden weich, da müsste man Spuren sehen. Fünfzig Tropfen, wenn du mir einen Namen bringst.", "do": ["quest:wasserdieb:1"], "a": [{"t": "Ich finde ihn.", "zu": ""}]},
	"wieder": {"t": "Hast du den Dieb?", "a": [
		{"t": "Ich sehe mich mal um.", "wenn": ["quest:wasserdieb:0"], "zu": "auftrag"},
		{"t": "Es war Pelle. Er füttert einen Seehund durch.", "wenn": ["quest:wasserdieb:3"], "zu": "verrat"},
		{"t": "Dein Kessel leckt nachts, wenn das Metall abkühlt. Ich habe die Naht nachgezogen.", "wenn": ["quest:wasserdieb:3"], "probe": ["reden", 40], "zu": "luege", "nein": "luege_nein"},
		{"t": "Ich zahle das Wasser. Frag nicht weiter. (30 Tropfen)", "wenn": ["quest:wasserdieb:3", "geld:30"], "zu": "gezahlt"},
		{"t": "Noch nicht.", "zu": ""}]},
	"verrat": {"t": "Pelle? Ein Seehund? Der Junge trägt jetzt einen Monat lang Lake, das macht den Rücken gerade. Und das Tier kommt weg. Hier, dein Geld.", "do": ["geld:50", "xp:60", "quest:wasserdieb:9", "set:dieb_geloest", "set:pelle_verraten"], "a": [{"t": "Sei nicht zu hart zu ihm.", "zu": ""}]},
	"luege": {"t": "Die Naht! Und ich beschuldige halb Kielholm. Peinlich. Hier sind deine fünfzig, und bitte erzähl das nicht Wiebke.", "do": ["geld:50", "xp:110", "quest:wasserdieb:9", "set:dieb_geloest"], "a": [{"t": "Kein Wort.", "zu": ""}]},
	"luege_nein": {"t": "Die Naht habe ich gestern selbst geprüft. Du deckst jemanden. Sag mir den Namen, oder bezahl das Wasser.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"gezahlt": {"t": "Du deckst jemanden. Na gut. Dreißig Tropfen sind dreißig Tropfen, und wer so etwas tut, hat wohl einen Grund.", "do": ["geld:-30", "xp:120", "quest:wasserdieb:9", "set:dieb_geloest"], "a": [{"t": "Hat er.", "zu": ""}]},
	"danach": {"t": "Vierhundert Liter, und keiner zu wenig. Nimm dir einen Schluck, Lotse.", "do": ["einmal:mirko_schluck:gib:wasser:1"], "a": [{"t": "Zum Wohl.", "zu": ""}]}},

"pelle": {
	"erst": {"t": "Bist du ein echter Lotse? Hast du schon mal ein Schiff gesehen, das nass ist?", "a": [
		{"t": "Nur auf Bildern.", "zu": "bild"}, {"t": "Ich muss weiter.", "zu": ""}]},
	"bild": {"t": "Ich weiß, wie nasse Sachen riechen. Aber das ist geheim.", "a": [{"t": "Dann behalte es für dich.", "zu": ""}]},
	"spur": {"t": "Was guckst du so? Ich war gar nicht am Kessel. Das waren andere Füße. Größere.", "a": [
		{"t": "Neben den Füßen war eine Schleifspur. Wem bringst du das Wasser?", "zu": "seehund"},
		{"t": "Ich verrate nichts. Lotsenehre.", "probe": ["stimme", 5], "zu": "seehund2", "nein": "seehund"}]},
	"seehund": {"t": "Nicht sagen! Er heißt Heinrich. Er lag hinter dem Zaun, ganz trocken, und hat gejault. Ich glaube, er ist ein Seehund. In Opas Buch wohnen die im Wasser. Wo kommt der denn her, wenn es keins gibt?", "do": ["set:seehund", "quest:wasserdieb:3", "xp:60"], "a": [{"t": "Das ist eine verdammt gute Frage, Pelle.", "zu": ""}]},
	"seehund2": {"t": "Ehrlich? Er heißt Heinrich. Er lag hinter dem Zaun und hat gejault. Er ist ein Seehund, wie in Opas Buch. Er zieht immer nach Norden, zum Turm. Hier, das hatte er im Fell. Glänzt schön.", "do": ["set:seehund", "quest:wasserdieb:3", "xp:90", "geld:20"], "a": [{"t": "Lotsenehre, Pelle.", "zu": ""}]},
	"danach": {"t": "Heinrich hat heute zwei Stockfische gegessen. Zwei!", "a": [
		{"t": "Gib ihm den hier dazu. (1 Stockfisch)", "wenn": ["hat:fisch:1", "!gefuettert"], "zu": "danke"}, {"t": "Pass gut auf ihn auf.", "zu": ""}]},
	"danke": {"t": "Der frisst dir aus der Hand! Du bist jetzt sein Zweitliebster.", "do": ["nimm:fisch:1", "set:gefuettert", "xp:30"], "a": [{"t": "Eine Ehre.", "zu": ""}]}},

"brod": {
	"erst": {"t": "Käpt'n Brod, dreißig Jahre auf See, vierzig daneben. Steh bequem. Wenn du eine Geschichte willst, kostet das einen Lebertran. Der alten Knochen wegen.", "do": ["set:brod_getroffen"], "a": [
		{"t": "Hier, ein Lebertran.", "wenn": ["hat:tran:1"], "zu": "losung", "do": ["nimm:tran:1"]},
		{"t": "Ein Kapitän lässt doch keinen Lotsen ohne Losung auslaufen.", "probe": ["reden", 40], "zu": "losung", "nein": "nichts"},
		{"t": "Wie war das damals, als das Meer ging?", "zu": "damals"},
		{"t": "Rühren, Käpt'n.", "zu": ""}]},
	"wieder": {"t": "Ah, der Lotse. Wind steht falsch, wie immer.", "a": [
		{"t": "Hier, ein Lebertran.", "wenn": ["hat:tran:1", "!losung"], "zu": "losung", "do": ["nimm:tran:1"]},
		{"t": "Ein Kapitän lässt doch keinen Lotsen ohne Losung auslaufen.", "wenn": ["!losung"], "probe": ["reden", 40], "zu": "losung", "nein": "nichts"},
		{"t": "Wie war das damals, als das Meer ging?", "zu": "damals"},
		{"t": "Bis bald, Käpt'n.", "zu": ""}]},
	"nichts": {"t": "Hübsch versucht. Tran.", "a": [{"t": "Ich besorge welchen.", "zu": ""}]},
	"damals": {"t": "Über Nacht. Abends lag die Henrike auf Reede, morgens lag sie auf der Seite. Alle haben gebetet. Ich habe hingesehen. Und ich sage dir: Es ist nicht versickert. Es ist weggezogen, wie wenn einer am Tischtuch zieht. Nach Norden.", "do": ["einmal:damals:xp:25"], "a": [{"t": "Zum Turm.", "zu": ""}]},
	"losung": {"t": "Du hast das Zeug zum Steuermann. Pass auf: Die Bojen fragen, und du antwortest »Nordlicht achteraus«. Hab ich selbst noch benutzt, als wir das Sperrwerk beliefert haben. Beton, Junge. Tausend Schiffe voll Beton.", "do": ["set:losung", "xp:70"], "a": [{"t": "Nordlicht achteraus. Danke, Käpt'n.", "zu": ""}]}},

"frau": {"erst": {"t": "Meine Mutter hat noch schwimmen gelernt. Sie macht es mir manchmal vor, auf dem Küchenboden.", "a": [{"t": "Schönen Tag noch.", "zu": ""}]}},
"mann": {"erst": {"t": "Ich träume jede Nacht von Möwen. Dabei habe ich nie eine gesehen.", "a": [{"t": "Dann weißt du mehr als ich.", "zu": ""}]}},

"wache": {
	"erst": {"t": "Stehen bleiben, Gelbmantel. Das Rippenriff gehört Rahel. Wer rein will, zahlt vierzig Tropfen oder hat einen verdammt guten Grund.", "do": ["set:wache_gesprochen"], "a": [
		{"t": "Hier sind vierzig Tropfen.", "wenn": ["geld:40"], "zu": "rein", "do": ["geld:-40"]},
		{"t": "Ich bringe Rahel Nachricht vom Turm. Willst du ihr erklären, warum sie zu spät kommt?", "probe": ["reden", 40], "zu": "rein2", "nein": "nein"},
		{"t": "Mein Grund steckt vorn auf dieser Stange. (Kampf)", "zu": "", "do": ["kampf:raeuber"]},
		{"t": "Ich gehe wieder.", "zu": ""}]},
	"rein": {"t": "Geht doch. Rahel sitzt am Feuer. Fass nichts an, sonst fassen wir dich an.", "do": ["set:riff_frei"], "a": [{"t": "Verstanden.", "zu": ""}]},
	"rein2": {"t": "Vom Turm? Dann, äh, rein mit dir. Und sag ihr, ich habe dich sofort durchgelassen.", "do": ["set:riff_frei", "xp:50"], "a": [{"t": "Sofort. Klar.", "zu": ""}]},
	"nein": {"t": "Guter Versuch. Vierzig Tropfen.", "a": [
		{"t": "Na gut, hier.", "wenn": ["geld:40"], "zu": "rein", "do": ["geld:-40"]}, {"t": "Ich komme wieder.", "zu": ""}]}},

"rahel": {
	"erst": {"t": "Sieh an, ein Lotse. So etwas Nutzloses habe ich lange nicht gesehen, und ich sammle Schiffe. Du hast genau so lange Zeit, wie der Tee zieht.", "do": ["set:rahel_getroffen"], "a": [
		{"t": "Ich will die Funkerin.", "zu": "ida"},
		{"t": "Warum überfällst du Kielholm?", "zu": "warum"},
		{"t": "Dein Tee ist fertig. (Kampf)", "zu": "", "do": ["kampf:raeuber"]}]},
	"wieder": {"t": "Der Tee ist kalt. Also?", "a": [
		{"t": "Reden wir über die Funkerin.", "zu": "ida"}, {"t": "Es reicht. (Kampf)", "zu": "", "do": ["kampf:raeuber"]}, {"t": "Nichts.", "zu": ""}]},
	"warum": {"t": "Weil Kielholm einen Kessel hat und wir Pfützen auslöffeln. Ich habe vierzehn Leute und Wasser für neun. Rechne selbst, du kannst doch Karten lesen.", "a": [
		{"t": "Reden wir über die Funkerin.", "zu": "ida"}]},
	"ida": {"t": "Die kleine Lührs? Sie funkt für mich, bis sie ein Schiff findet. Hundertzwanzig Tropfen, und sie gehört dir. Oder du nimmst es mit mir auf, nur wir zwei. Meine Leute halten sich raus, da bin ich altmodisch.", "a": [
		{"t": "Hundertzwanzig Tropfen. Hier.", "wenn": ["geld:120"], "zu": "frei", "do": ["geld:-120"]},
		{"t": "Das Meer steht hinter Turm 9 und kommt zurück. Dein Riff liegt am tiefsten Punkt.", "wenn": ["wissen_flut"], "probe": ["reden", 45], "zu": "buendnis", "nein": "glaubt_nicht"},
		{"t": "Lass sie gehen, und ich verhandle mit Kielholm über Wasser für alle vierzehn.", "probe": ["reden", 60], "zu": "handel", "nein": "glaubt_nicht"},
		{"t": "Nur wir zwei. (Duell)", "zu": "", "do": ["kampf:duell"]},
		{"t": "Ich überlege es mir.", "zu": ""}]},
	"glaubt_nicht": {"t": "Hübsche Worte. Kann man die trinken?", "a": [
		{"t": "Reden wir weiter.", "zu": "ida"}, {"t": "Ich gehe.", "zu": ""}]},
	"frei": {"t": "Gezählt und gestimmt. Käfig auf! Nimm sie mit, sie singt ohnehin falsch.", "do": ["set:ida_frei", "quest:funkerin:9", "xp:120"], "a": [{"t": "Bis dann, Rahel.", "zu": ""}]},
	"handel": {"t": "Wasser für alle vierzehn. Das hat noch keiner angeboten, die meisten bieten mir den Galgen an. Nimm die Kleine mit. Aber wenn du lügst, finde ich dich, Gelbmantel. Du leuchtest.", "do": ["set:ida_frei", "set:rahel_freund", "quest:funkerin:9", "xp:200"], "a": [{"t": "Du hast mein Wort.", "zu": ""}]},
	"buendnis": {"t": "Am tiefsten Punkt. Daran hast du gedacht, und ich habe einen Zaun gebaut. Gut. Nimm die Funkerin. Wenn es so weit ist, bringe ich meine Leute zur Henrike, und wehe, da steht einer mit Bootshaken am Tor.", "do": ["set:ida_frei", "set:rahel_freund", "quest:funkerin:9", "xp:220"], "a": [{"t": "Da steht nur Hauke. Der ist harmlos.", "zu": ""}]},
	"danach": {"t": "Du hast, was du wolltest. Geh, bevor ich es bereue.", "a": [{"t": "Schon weg.", "zu": ""}]},
	"freund": {"t": "Mein Wort steht. Nimm dir Teer, wenn du welchen brauchst. Und Tee.", "a": [{"t": "Danke, Rahel.", "zu": ""}]}},

"ida": {
	"kaefig": {"t": "Psst. Bist du von Wiebke? Das Schloss ist Schrott, aber laut. Oder du redest mit Rahel, sie ist nicht ganz so schlimm, wie sie tut.", "a": [
		{"t": "Du bist frei. Der Käfig ist offen.", "wenn": ["ida_frei"], "zu": "code"},
		{"t": "Ich knacke das Schloss. Leise.", "wenn": ["!ida_frei"], "probe": ["mechanik", 45], "zu": "geknackt", "nein": "laut"},
		{"t": "Was bedeutet das Blinken am Turm?", "wenn": ["!ida_code", "!ida_frei"], "zu": "code_teil"},
		{"t": "Halte durch.", "wenn": ["!ida_frei"], "zu": ""}]},
	"laut": {"t": "Das klemmt. Und du atmest wie ein Blasebalg. Lass es, bevor die Wache herschaut.", "a": [{"t": "Mir fällt etwas ein.", "zu": ""}]},
	"geknackt": {"t": "Ha! Drei Tage habe ich mit einem Löffel daran gekratzt. Ich schleiche mich hinten raus, Rahel zählt erst abends durch.", "do": ["set:ida_frei", "quest:funkerin:9", "xp:190"], "a": [{"t": "Was bedeutet das Blinken am Turm?", "zu": "code"}]},
	"code_teil": {"t": "Hol mich hier raus, dann übersetze ich es dir. Das ist kein Geiz, das ist Motivation.", "a": [{"t": "Verstanden.", "zu": ""}]},
	"code": {"t": "Ich habe jede Nacht mitgeschrieben. Es heißt: TORE ÖFFNEN. Und dann eine Zahl, die jeden Tag um eins kleiner wird. Da zählt jemand rückwärts. Hier, der alte Schlüssel lag im Funkraum, da steht eine Neun drauf. Und die Losung für die Bojen ist »Nordlicht achteraus«.", "do": ["set:ida_code", "set:losung", "set:ida_heim", "gib:schluessel:1", "quest:blinken:2", "weg:ida", "xp:60"], "a": [{"t": "Geh nach Hause. Ich gehe zum Turm.", "zu": ""}]},
	"heim_erst": {"t": "Bin wieder da. Kielholm riecht noch genauso.", "a": [{"t": "Was bedeutet das Blinken?", "zu": "code"}]},
	"heim": {"t": "Ich halte die Frequenz frei. Wenn du am Turm jemanden brauchst, der die Tore Stück für Stück mitzählt: Ich sitze am Funkgerät.", "a": [{"t": "Gut zu wissen, Ida.", "zu": ""}]}},

"waerter": {
	"erst": {"t": "Losung erkannt. Besuch. Nach vierzehntausend Tagen Besuch. Verzeih die Stimme, ich benutze sie selten. Ich bin der Wärter. Die anderen acht sind hinter dem Turm begraben.", "do": ["set:waerter_getroffen"], "a": [
		{"t": "Warum blinkt der Turm?", "zu": "warum"},
		{"t": "Was ist hinter den Rohren?", "zu": "meer"}]},
	"wieder": {"t": "Die Pumpen halten noch. Hast du dich entschieden, Lotse?", "a": [
		{"t": "Reden wir über die Tore.", "zu": "wahl"},
		{"t": "Kannst du mir das Logbuch geben?", "wenn": ["!hat:logbuch:1"], "zu": "buch"},
		{"t": "Noch nicht.", "zu": ""}]},
	"warum": {"t": "Damit ihr geht. Ihr wohnt auf dem Grund eines Beckens. Wir haben es leer gepumpt, um Land zu gewinnen. Neues Land für alle, hieß es. Dann fiel oben die Regierung um, und niemand kam mehr zum Ernten.", "a": [{"t": "Was ist hinter den Rohren?", "zu": "meer"}]},
	"meer": {"t": "Das Meer. Alles davon. Es steht vierzig Meter hoch hinter dem Sperrwerk und drückt. Von drei Pumpen laufen noch zwei, und eine davon aus Gewohnheit. Ich öffne die Tore lieber selbst, als dass sie brechen.", "do": ["set:wissen_flut", "quest:blinken:3", "quest:warnung:1", "xp:150"], "a": [
		{"t": "Da unten leben zweihundert Menschen!", "zu": "menschen"},
		{"t": "Reden wir über die Tore.", "zu": "wahl"}]},
	"menschen": {"t": "Darum blinke ich. Ich habe nichts anderes gelernt. Hier, das Logbuch. Zeig es denen, die dir nicht glauben. Und komm zurück, bevor der Zähler auf null steht. Dann reden wir über die Tore.", "do": ["einmal:buch:gib:logbuch:1"], "a": [
		{"t": "Reden wir gleich über die Tore.", "zu": "wahl"}, {"t": "Ich warne sie und komme zurück.", "zu": ""}]},
	"buch": {"t": "Nimm es. Ich kenne es auswendig. Es ist kein gutes Buch.", "do": ["einmal:buch:gib:logbuch:1"], "a": [{"t": "Danke.", "zu": ""}, {"t": "Reden wir über die Tore.", "zu": "wahl"}]},
	"wahl": {"t": "Es gibt nur wenige Wege, und jeder kostet etwas. Sag mir, was du willst. Danach gibt es kein Zurück.", "a": [
		{"t": "Öffne die Tore. Das Meer gehört hierher.", "zu": "sicher_auf"},
		{"t": "Wir fluten langsam. Ida zählt am Funk mit, ich steuere das Schott.", "wenn": ["ida_heim"], "probe": ["mechanik", 40], "zu": "sicher_langsam", "nein": "langsam_nein"},
		{"t": "Wir reparieren die dritte Pumpe. Hier ist eine Spule.", "wenn": ["hat:spule:1"], "probe": ["mechanik", 45], "zu": "sicher_zu", "nein": "spule_nein"},
		{"t": "Du entscheidest hier gar nichts mehr. (Kampf)", "zu": "", "do": ["kampf:waerter"]},
		{"t": "Ich brauche noch Zeit.", "zu": ""}]},
	"langsam_nein": {"t": "Das Schott verzeiht keine zittrige Hand. Ein Grad zu viel, und es reißt aus der Führung. Lern erst mehr über Maschinen.", "a": [{"t": "Dann anders.", "zu": "wahl"}]},
	"spule_nein": {"t": "Die Spule ist gut. Deine Verkabelung würde uns beide grillen. Lern erst mehr über Maschinen.", "a": [{"t": "Dann anders.", "zu": "wahl"}]},
	"sicher_auf": {"t": "Alle Tore auf einmal. Bis morgen früh steht das Wasser bis Kielholm. Bist du sicher?", "a": [{"t": "Ja. Öffnen.", "zu": "", "do": ["ende:auf"]}, {"t": "Warte.", "zu": "wahl"}]},
	"sicher_langsam": {"t": "Eine Handbreit am Tag, über ein ganzes Jahr. Daran hat in vierzig Jahren keiner gedacht. Ich auch nicht. Bist du sicher?", "a": [{"t": "Ja. Handbreit für Handbreit.", "zu": "", "do": ["ende:langsam"]}, {"t": "Warte.", "zu": "wahl"}]},
	"sicher_zu": {"t": "Dann bleibt alles, wie es ist. Trocken und sicher und durstig. Bist du sicher?", "a": [{"t": "Ja. Das Meer bleibt draußen.", "zu": "", "do": ["nimm:spule:1", "ende:zu"]}, {"t": "Warte.", "zu": "wahl"}]}},

"pult": {
	"erst": {"t": "Das Steuerpult des Sperrwerks. Drei Hebel, vier Zeiger, einer davon steht im roten Bereich.", "a": [
		{"t": "Die Wachbojen abschalten.", "wenn": ["!losung", "!bojen_aus"], "probe": ["mechanik", 45], "zu": "aus", "nein": "nein"},
		{"t": "Alle Tore öffnen.", "wenn": ["waerter_tot"], "zu": "", "do": ["ende:auf"]},
		{"t": "Langsam fluten, mit Ida am Funk.", "wenn": ["waerter_tot", "ida_heim"], "probe": ["mechanik", 50], "zu": "langsam", "nein": "nein"},
		{"t": "Die Spule einsetzen und die Tore geschlossen halten.", "wenn": ["waerter_tot", "hat:spule:1"], "probe": ["mechanik", 50], "zu": "zu", "nein": "nein"},
		{"t": "Finger weg.", "zu": ""}]},
	"aus": {"t": "Ein Klacken, dann gehen draußen drei rote Augen aus.", "do": ["set:bojen_aus", "xp:120"], "a": [{"t": "Gute Nacht.", "zu": ""}]},
	"nein": {"t": "Das Pult brummt dich an. Du verstehst zu wenig davon.", "a": [{"t": "Zurücktreten.", "zu": ""}]},
	"langsam": {"t": "Idas Stimme knackt aus dem Lautsprecher: »Bereit, wenn du es bist.«", "a": [{"t": "Eine Handbreit am Tag.", "zu": "", "do": ["ende:langsam"]}, {"t": "Noch nicht.", "zu": ""}]},
	"zu": {"t": "Die Spule rastet ein. Die dritte Pumpe hustet und läuft.", "a": [{"t": "Tore geschlossen halten.", "zu": "", "do": ["nimm:spule:1", "ende:zu"]}, {"t": "Noch nicht.", "zu": ""}]}},
}

## Schlussbilder: [Bildkarte, Pegel 0..1, Text]
func schluss(art: String) -> Array:
	var S := Spiel
	var r: Array = []
	var flut := art != "zu"
	match art:
		"auf": r.append(["turm", .55, "Die Tore gehen auf. Erst ein Zittern, dann ein Ton wie von einer sehr großen Glocke. Um Mitternacht steht das Meer am Fuß des Turms, und es hat nichts vergessen."])
		"spaet": r.append(["turm", .6, "Der Zähler steht auf null. Du bist noch unterwegs, als der Boden zu singen beginnt. Der Wärter hat getan, was er angekündigt hat."])
		"langsam": r.append(["turm", .28, "Eine Handbreit am Tag. Ida zählt am Funk mit, der Wärter dreht am Rad, und nach vierzig Jahren hört er zum ersten Mal, wie jemand »Gute Nacht« zu ihm sagt." if not S.f("waerter_tot") else "Eine Handbreit am Tag. Ida zählt am Funk mit, und du drehst allein am Rad, neben einem leeren Taucheranzug."])
		"zu": r.append(["turm", 0.0, "Die dritte Pumpe läuft. Hinter dem Sperrwerk drückt das Meer weiter, geduldig wie immer. Davor bleibt alles, wie es war."])
	if flut and art != "langsam":
		if S.f("evakuiert") and S.f("rumpf_dicht"):
			r.append(["kielholm", .75, "Am Morgen hebt sich die Henrike. Erst der Bug, dann ächzend das Heck. Zweihundert Menschen stehen an der Reling und halten sich an allem fest, auch aneinander. Onno lacht, bis er weint."])
		elif S.f("evakuiert"):
			r.append(["kielholm", .7, "Alle sind an Bord der Henrike, aber ihr Rumpf ist leck. Eine Nacht lang schöpfen sie, mit Eimern, Töpfen und Helmen. Bei Sonnenaufgang sitzt das Schiff auf einer Sandbank fest, halb voll und ganz am Leben."])
		elif S.f("rumpf_dicht"):
			r.append(["kielholm", .75, "Die Henrike schwimmt, aber niemand hatte Zeit, an Bord zu gehen. Die Schnellsten schaffen es. In Kielholm spricht man später nur leise von dieser Nacht."])
		else:
			r.append(["kielholm", .85, "Niemand hatte Kielholm gewarnt. Das Wasser kommt im Dunkeln. Wer klettern kann, sitzt am Morgen auf den obersten Containern und schaut auf eine Stadt, die nur noch aus Dächern besteht."])
	elif art == "langsam":
		r.append(["kielholm", .3, "Kielholm hat ein Jahr Zeit und nutzt es. Container werden zu Hausbooten, Zäune zu Stegen. " + ("Als das Wasser die Henrike erreicht, hebt sie sich ohne einen einzigen Tropfen im Laderaum." if S.f("rumpf_dicht") else "Die Henrike bleibt als Wellenbrecher liegen, denn dicht bekommt sie niemand mehr.")])
	else:
		r.append(["kielholm", 0.0, "Kielholm bleibt trocken. Der Kessel dampft, der Brunnen fällt jedes Jahr um eine Handbreit. Dr. Süder führt Buch darüber und zeigt es niemandem."])
	if S.f("rahel_freund"):
		r.append(["riff", .6 if flut else 0.0, "Rahel hält Wort. Vierzehn Strandräuber stehen vor dem Tor, und Hauke lässt sie herein, ohne zu fragen. " + ("Seitdem hat Kielholm die beste Bootsmannschaft der Küste." if flut else "Seitdem reicht das Wasser für alle, wenn auch nur knapp.")])
	elif S.f("raeuber_tot"):
		r.append(["riff", .6 if flut else 0.0, "Im Rippenriff brennt kein Feuer mehr. " + ("Das Wasser schließt sich darüber, als wäre nie jemand dort gewesen." if flut else "Der Wind trägt nach und nach die Zelte fort.")])
	else:
		r.append(["riff", .7 if flut else 0.0, "Das Rippenriff liegt am tiefsten Punkt des Beckens. Von Rahel hört man nie wieder etwas." if art in ["auf", "spaet"] else "Rahel und ihre Leute ziehen weiter. Manchmal fehlt nachts ein Fass, und niemand fragt nach."])
	if S.f("seehund"):
		var h := "Pelle trägt Heinrich ans Ufer. Der Seehund schaut sich einmal um und ist weg. Am nächsten Morgen liegt ein Hering vor Pelles Tür." if flut else "Heinrich zieht jede Nacht nach Norden, bis Pelle ihm eines Morgens das Tor aufmacht."
		if S.f("pelle_verraten"): h = "Pelle redet lange nicht mit dir. " + ("Dann steht er eines Tages am Wasser, und im Wasser steht ein runder Kopf und schaut zurück." if flut else "Von Heinrich fehlt jede Spur.")
		r.append(["walfriedhof", .5 if flut else 0.0, h])
	if S.f("ida_frei"):
		r.append(["kielholm", .4 if flut else 0.0, "Ida funkt jeden Abend. Grete sitzt daneben und tut so, als würde sie Netze flicken. In der elften Nacht antwortet jemand." ])
	r.append(["walfriedhof", .65 if flut else 0.0, "Man nennt dich weiterhin den Lotsen. " + ("Nur dass jetzt wieder Schiffe fahren und jemand wissen muss, wo es tief ist." if flut else "Und wenn der Wind aus Norden kommt, schmeckt er nach Salz, und du weißt, warum.")])
	return r
