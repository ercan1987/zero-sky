extends RefCounted
## London: Dreihundert im Trockenen
const STADT := {"nr": 2, "n": "London", "u": "Uhrturm, dahinter das Riesenrad im Nebel", "lage": Vector2(-0.1, 51.5), "musik": "wildnis", "sonne": Color(.97, 1.02, .99), "schatten": Color(.72, .82, .82), "leute": "London"}
const KIRA := "Eine ganze Stadt unter dem Wasser, und die stellen sich trotzdem ordentlich an. Ich bin fast gerührt."
const FIGUREN := {
	"imogen": {"n": "Imogen Thorne", "u": "Glockenmeisterin", "wer": true, "bild": "imogen_2", "por": "imogen", "grp": "london", "mut": 70, "hp": 50, "ap": 7, "waffe": "haken", "s": [7, 13], "wap": 3, "rw": 2, "fert": 62, "aus": 6, "rs": 1, "flink": 4, "xp": 50, "ton": "blitz", "beute": [["haken2", 1, .4], ["wasser", 2, 1]]},
	"pip": {"n": "Pip Marlow", "u": "König der Tube", "wer": true, "bild": "pip_4", "por": "pip", "grp": "ratten", "feind": ["ratten_feind"], "mut": 65, "hp": 60, "ap": 8, "waffe": "pistole", "s": [8, 14], "wap": 4, "rw": 8, "fert": 66, "aus": 10, "rs": 2, "flink": 6, "xp": 150, "ton": "leucht", "beute": [["dichtung", 1, 1], ["leucht", 8, 1], ["tran", 1, 1]]},
	"lotse": {"n": "Tunnellotse", "u": "London", "bild": "lotse_0", "por": "lotse", "grp": "london", "bummelt": true, "mut": 35, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["wasser", 1, .5]]},
	"ratte": {"n": "Tunnelratte", "u": "Pips Leute", "bild": "ratte_1", "por": "ratte", "grp": "ratten", "feind": ["ratten_feind"], "mut": 58, "hp": 40, "ap": 9, "waffe": "messer", "s": [7, 12], "wap": 3, "rw": 1, "fert": 68, "aus": 12, "rs": 1, "flink": 7, "xp": 65, "ton": "treffer", "beute": [["naegel", 10, .6], ["tang", 1, .4]]},
}
const BESETZUNG := {"p1": "imogen", "p2": "pip", "p6": "lotse", "p4": "lotse", "p3": "lotse", "p5": "ratte", "g1": "ratte", "g3": "ratte"}
const DINGE := {"tube": "Eingang zur Tube", "pumpe": "Hauptpumpe"}
const DIALOGDINGE := {"pumpe": "ld_pumpe"}
const WICHTIG := {"pumpe": ["quest:london:1", "!london_zugang"]}
const HINWEISE := {"tube": "Eine Treppe nach unten. Es riecht nach Tee, nassem Beton und dreihundert Menschen, die leise reden."}
const SPRUECHE := {
	"lotse": ["»Bitte rechts stehen. Links ist es tief.«", "»Unten sind es achtzehn Grad. Immer. Mein Großvater hat das noch gehasst.«", "»Die Uhr geht zwölf Minuten vor. Damit wir rechtzeitig fertig sind, falls etwas ist.«", "»Regen? Das ist kein Regen. Das ist nur die Luft.«"],
	"ratte": ["»Zoll ist Zoll.«", "»Frag Pip. Ich hab Pause.«"]}
const KISTEN := {
	"london/kiste_a": {"n": "Zollkoffer", "schloss": 50, "diebstahl": "ratten", "drin": [["dichtung", 1], ["schrott", 2]], "geld": 50},
	"london/kiste_b": {"n": "Koffer hinter dem Teehaus", "drin": [["tran", 1], ["leucht", 6]]},
	"london/kiste_c": {"n": "Wartungskoffer", "drin": [["naegel", 25], ["tang", 2]]}}
const LADEN := {"imogen": [["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["haken2", 1], ["wasser", 6]]}
const STATION := {"zu": "Das Pult ist an die Turmuhr gekoppelt. Eine Kette mit Vorhängeschloss läuft um den Hebel. Am Schloss hängt ein Zettel: Erst die Pumpe. I. T.", "frei": [["london_zugang"], ["imogen_tot"]]}
const QUEST := ["Dreihundert im Trockenen", {
	1: "Unter London leben dreihundert Menschen in der trockenen Tube. Station 2 treibt die Uhr und die Hauptpumpe an. Schaltet man sie ab, läuft die Tube voll. Glockenmeisterin Imogen gibt das Pult erst frei, wenn die Pumpe allein läuft oder die Leute oben sind. Tubenkönig Pip kassiert unten Zoll und hat die passende Dichtung.",
	2: "Imogen hat die Kette abgenommen. Am Pult der Station entscheidest du über den Himmel von London.",
	9: "Station 2 ist entschieden."}]
const SIEG := {"ratten": ["set:pip_weg", "xp:100"]}
const START := {
	"imogen": [[["london_zugang", "!london_bereit"], "frei"], [["london_zugang"], "danach"], [["imogen_getroffen"], "wieder"]],
	"pip": [[["pip_raeumt"], "danach"], [["pip_getroffen"], "wieder"]],
	"ld_pumpe": [[["pumpe_laeuft"], "laeuft"]]}
const D := {
"imogen": {
	"erst": {"t": "Noch vier Minuten bis zum Schlag, halten Sie sich dann die Ohren zu. Thorne, Glockenmeisterin. Sie wollen an Station 2, das sehe ich. Alle, die mit einem Boot voller Fragen kommen, wollen an Station 2. Die Antwort ist nein.", "do": ["set:imogen_getroffen", "quest:london:1"], "a": [
		{"t": "Warum nicht?", "zu": "warum"},
		{"t": "Dann eben mit Gewalt.", "zu": "drohung"},
		{"t": "Verstehe.", "zu": ""}]},
	"drohung": {"t": "Mein Kind, ich stehe seit vierzig Jahren neben einer Glocke von dreizehn Tonnen. Ich höre Sie kaum.", "a": [{"t": "Entschuldigung. Warum darf ich nicht ans Pult?", "zu": "warum"}]},
	"warum": {"t": "Unter uns sitzen dreihundert Menschen im alten U-Bahn-Tunnel. Trocken, warm, stur. Die Pumpe hängt am Strom der Station. Wenn Sie da oben den Himmel umschalten, bleibt sie stehen, und in vierzig Minuten ist der Tunnel ein Aquarium.", "a": [
		{"t": "Und wenn die Pumpe ohne Station liefe?", "zu": "pumpe"},
		{"t": "Und wenn alle nach oben kämen?", "zu": "oben"}]},
	"pumpe": {"t": "Dann gern. Sie braucht eine neue Dichtung und jemanden, der weiß, was er tut. Die letzte passende Dichtung hat Pip Marlow. Er nennt sich König der Tube und verlangt Zoll für Treppenstufen.", "a": [{"t": "Und wenn alle nach oben kämen?", "zu": "oben"}, {"t": "Ich kümmere mich darum.", "zu": ""}]},
	"oben": {"t": "Das entscheidet Pip. Er lebt davon, dass sie unten bleiben. Überreden Sie ihn, und ich läute, bis der Letzte auf dem Steg steht.", "a": [{"t": "Ich rede mit ihm.", "zu": ""}]},
	"wieder": {"t": "Die Uhr geht, die Pumpe auch. Gerade noch. Was haben Sie erreicht?", "a": [
		{"t": "Die Pumpe läuft jetzt allein.", "wenn": ["pumpe_laeuft"], "zu": "gut"},
		{"t": "Pip lässt die Leute nach oben.", "wenn": ["pip_raeumt"], "zu": "gutoben"},
		{"t": "Pip ist weg. Niemand hält die Leute mehr unten.", "wenn": ["pip_weg"], "zu": "gutoben"},
		{"t": "Verkaufen Sie auch etwas?", "zu": "", "do": ["laden:imogen"]},
		{"t": "Darf ich mich hier ausruhen? (heilt vollständig)", "zu": "ruhe"},
		{"t": "Noch nichts.", "zu": ""}]},
	"ruhe": {"t": "Hinter dem Zifferblatt steht ein Feldbett. Bei der vollen Stunde fallen Sie heraus, sonst ist es sehr bequem.", "do": ["heile"], "a": [{"t": "Danke.", "zu": ""}]},
	"gut": {"t": "Ich höre es. Ein ganz anderer Ton, tiefer, satter. Achtundvierzig Jahre habe ich auf diesen Ton gewartet. Hier, die Kette ist ab.", "do": ["set:london_zugang", "quest:london:2", "xp:260", "gib:haken2:1"], "a": [
		{"t": "Falls der Himmel aufgeht, kommt ein Sturm.", "zu": "sturm"}, {"t": "Danke, Imogen.", "zu": ""}]},
	"gutoben": {"t": "Alle? Auch die Whitlocks mit dem Klavier? Dann läute ich jetzt. Halten Sie sich die Ohren zu. Und gehen Sie an Ihr Pult, bevor ich es mir überlege.", "do": ["set:london_zugang", "set:london_bereit", "quest:london:2", "xp:240", "ton:glocke"], "a": [{"t": "Danke, Imogen.", "zu": ""}]},
	"frei": {"t": "Die Pumpe schnurrt. Sie sehen aus, als hätten Sie noch etwas auf dem Herzen.", "a": [
		{"t": "Falls der Himmel aufgeht, kommt ein Sturm.", "zu": "sturm"},
		{"t": "Verkaufen Sie auch etwas?", "zu": "", "do": ["laden:imogen"]}, {"t": "Nein, alles gut.", "zu": ""}]},
	"sturm": {"t": "Dann bleiben alle unten, wo es trocken ist, und ich schlage erst wieder, wenn es vorbei ist. Eine Stadt, die auf eine Glocke hört, ist schnell gewarnt.", "do": ["set:london_bereit", "xp:80", "ton:glocke"], "a": [{"t": "Gut.", "zu": ""}]},
	"danach": {"t": "Der Hebel gehört Ihnen. Ich stelle nur die Uhr.", "a": [
		{"t": "Verkaufen Sie auch etwas?", "zu": "", "do": ["laden:imogen"]}, {"t": "Bis dann.", "zu": ""}]}},
"pip": {
	"erst": {"t": "Stehen bleiben, Zoll. Fünf Watt für die Treppe, drei fürs Geländer. Marlow, Pip, König der Tube, der Erste und hoffentlich nicht der Letzte. Was führt Sie in mein Reich?", "do": ["set:pip_getroffen"], "a": [
		{"t": "Sie haben eine Pumpendichtung.", "zu": "dichtung"},
		{"t": "Ihre dreihundert Leute müssen nach oben.", "zu": "leute"},
		{"t": "Ich gehe außen herum.", "zu": ""}]},
	"wieder": {"t": "Majestät lauscht.", "a": [
		{"t": "Sie haben eine Pumpendichtung.", "wenn": ["!hat:dichtung:1", "!pumpe_laeuft"], "zu": "dichtung"},
		{"t": "Ihre dreihundert Leute müssen nach oben.", "zu": "leute"},
		{"t": "Dieses Königreich ist abgeschafft. (Kampf)", "zu": "", "do": ["kampf:ratten"]},
		{"t": "Nichts.", "zu": ""}]},
	"dichtung": {"t": "Das ist keine Dichtung, das sind Kronjuwelen. Aber ein König braucht auch Bargeld. Hundertfünfzig.", "a": [
		{"t": "Hier. (150 Watt)", "wenn": ["geld:150"], "zu": "verkauft"},
		{"t": "Ohne Pumpe haben Sie bald ein Reich voller Fische. Fische zahlen keinen Zoll.", "probe": ["reden", 55], "zu": "geschenkt", "nein": "stur"},
		{"t": "Zu teuer.", "zu": ""}]},
	"verkauft": {"t": "Ein Vergnügen. Das Geländer schenke ich Ihnen.", "do": ["geld:-150", "gib:dichtung:1"], "a": [{"t": "Zu gütig.", "zu": ""}]},
	"geschenkt": {"t": "Fische. Hm. Da ist etwas dran. Nehmen Sie das Ding, aber sagen Sie überall, ich hätte lange mit mir gerungen.", "do": ["gib:dichtung:1", "xp:60"], "a": [{"t": "Stundenlang.", "zu": ""}]},
	"stur": {"t": "Fische sind sehr angenehme Untertanen. Hundertfünfzig.", "a": [{"t": "Ich überlege es mir.", "zu": ""}]},
	"leute": {"t": "Nach oben? Wo es zieht? Die sind hier geboren. Die halten das da für die Decke, und sie haben recht. Was wollen die mit Wetter?", "a": [
		{"t": "Ein König, der sein Volk rettet, kommt in Bücher. Einer, der es ertränkt, auch.", "probe": ["reden", 65], "zu": "raeumt", "nein": "nein"},
		{"t": "Ich zahle den Zoll für alle. (250 Watt)", "wenn": ["geld:250"], "zu": "bezahlt"},
		{"t": "Reden wir über die Dichtung.", "wenn": ["!hat:dichtung:1", "!pumpe_laeuft"], "zu": "dichtung"},
		{"t": "Schon gut.", "zu": ""}]},
	"nein": {"t": "In Bücher! Unten liest doch keiner, da ist es viel zu dunkel.", "a": [{"t": "Schade.", "zu": ""}]},
	"raeumt": {"t": "Marlow der Retter. Marlow der Trockene. Wir proben das noch. Sagen Sie Imogen, sie soll läuten, und sagen Sie ihr, sie soll es feierlich machen.", "do": ["set:pip_raeumt", "xp:120"], "a": [{"t": "Sehr feierlich.", "zu": ""}]},
	"bezahlt": {"t": "Für alle dreihundert? Sie hätten verhandeln sollen, ich wäre bis achtzig runtergegangen. Sagen Sie Imogen, sie soll läuten.", "do": ["geld:-250", "set:pip_raeumt", "xp:60"], "a": [{"t": "Mache ich.", "zu": ""}]},
	"danach": {"t": "Alle packen. Haben Sie gewusst, dass jemand dort unten ein Klavier hat? Drei Jahre Zoll hinterzogen!", "a": [{"t": "Unerhört.", "zu": ""}]}},
"ld_pumpe": {
	"erst": {"t": "Die Hauptpumpe stampft im Takt der Turmuhr. Am Flansch spritzt Wasser heraus. Ein dickes Kabel führt zur Station.", "a": [
		{"t": "Die neue Dichtung einsetzen und das Kabel abklemmen.", "wenn": ["hat:dichtung:1"], "zu": "fertig"},
		{"t": "Aus Schrott eine Dichtung bauen. (2 Platinen)", "wenn": ["hat:schrott:2"], "probe": ["mechanik", 60], "zu": "schrott", "nein": "nein"},
		{"t": "Lieber nichts anfassen.", "zu": ""}]},
	"nein": {"t": "Es hält genau so lange, wie du hinsiehst.", "a": [{"t": "Mist.", "zu": ""}]},
	"fertig": {"t": "Der Ring sitzt. Du ziehst das Kabel zur Station ab und hältst die Luft an. Die Pumpe stockt, hustet und findet ihren eigenen Takt.", "do": ["nimm:dichtung:1", "set:pumpe_laeuft", "xp:120"], "a": [{"t": "Imogen Bescheid geben.", "zu": ""}]},
	"schrott": {"t": "Zwei Platinen, rund gefeilt, mit Klebeband. Es sollte nicht funktionieren. Es funktioniert.", "do": ["nimm:schrott:2", "set:pumpe_laeuft", "xp:160"], "a": [{"t": "Imogen Bescheid geben.", "zu": ""}]},
	"laeuft": {"t": "Die Pumpe läuft aus eigener Kraft, tief und gleichmäßig.", "a": [{"t": "Gut so.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In London schlägt die Glocke, und dreihundert Menschen steigen eine Treppe hinauf, die sie nur von unten kannten. Einer fragt, wie man die Decke so hoch bekommen hat.",
	"offen": "In London hört niemand den Sturm kommen, auch die Tube nicht. Imogen läutet die ganze Nacht. Am Morgen zählt sie, wer noch antwortet.",
	"zu": "In London bleibt es achtzehn Grad, unten wie immer. Die Uhr geht zwölf Minuten vor, und nichts passiert."}
