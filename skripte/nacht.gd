class_name Nacht extends Node
## Akt 1: die Nacht am Alex. Wer sich vorbereitet, hat mehr Wege. Wer verliert, sieht mehr.
## Merker: akt1 (neues Spiel mit dieser Nacht), boot_frei, n_* (was du vorher herausgefunden oder besorgt hast), nacht_an, nacht_vorbei,
## und genau ein Ausgang: nacht_vertrieben, nacht_erkannt, nacht_abgewiesen, nacht_getaeuscht, nacht_versteckt, nacht_geholt, nacht_verkauft, nacht_allein

const MARKEN := {"abend": [9, 29]}
const SPRECHER := {"lore": ["Eine alte Frau", "Hinter dem Glas"], "intendantin": ["Die Intendantin", "Haus Stille"]}
const NAMEN := {"nacht": ["Die Nacht am Alex", "Alle Lampen aus"], "n_boot": ["Der Kormoran", "Südsteg, an der Kette"], "abholer": ["Der Abholer", "Eins von elf"], "glocke": ["Unter Wasser", "Irgendwo unter der Spree"]}
const FIGUREN := Alexander.NACHTLEUTE # dort, weil der Paketbau ohne Spielzustand laeuft
const GEGENSTAENDE := {
	"aschetee": {"n": "Aschetee", "art": "quest", "wert": 0, "ico": "wasser", "txt": "Von Dr. Voss. Drei Schluck, und du klingst eine Nacht lang wie alle anderen. Riecht nach nassem Kamin."},
	"pakt": {"n": "Quittung von 2051", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "»Eins. Geliefert.« Darunter ein Stempel: Haus Stille. Darunter, mit Bleistift, eine andere Hand: L. K."},
	"kabelschere": {"n": "Kabelschere", "art": "quest", "wert": 0, "ico": "haken", "txt": "Vom alten Flughafen. Beißt durch alles, was nicht zurückbeißt."},
	"handschuh": {"n": "Weißer Handschuh", "art": "quest", "wert": 0, "ico": "folie", "txt": "Gummi, sehr sauber. Innen ein Stoffband, von Hand bestickt: L. Krause."}}
const QUESTS := {"nacht": ["Eins von elf", {
	1: "Heute Nacht legt am Alex keiner ab, und niemand will dir sagen, warum. Hör dich um: bei Hatice, Krause, Dr. Voss, bei Milo. Such dir Verbündete. Wenn du bereit bist, leg dich irgendwo am Alex schlafen oder sag es Hatice.",
	2: "Die Nacht ist vorbei. Hatice wartet im Foyer.",
	9: "Etwas aus Haus Stille sucht elf Menschen, und du bist einer davon. In drei Nächten kommt es wieder."}]}
const WEGWEISER := [[["quest:nacht:1"], "Fernsehturm, Foyer"], [["quest:nacht:2"], "Fernsehturm, Foyer"]]
const FORT := {"alex/kalle": ["kalle_weg"]}
const START := {
	"n_boot": [[["boot_frei"], "frei"]],
	"hatice": [[["nacht_vorbei", "!n_morgen", "nacht_allein"], "morgen_allein"], [["nacht_vorbei", "!n_morgen", "nacht_geholt"], "morgen_geholt"], [["nacht_vorbei", "!n_morgen", "kalle_weg"], "morgen_kalle"], [["nacht_vorbei", "!n_morgen", "nacht_vertrieben"], "morgen_sieg"], [["nacht_vorbei", "!n_morgen"], "morgen_still"]]}

## [Bedingungen, Satz bei offenem Himmel, Satz bei geschlossenem]
const NACHKLANG := [
	[["kalle_weg"], "In der Nudelbar steht ein kalter Topf. Rosa spült ihn einmal im Monat aus. Voll macht ihn keiner.", "In der Nudelbar steht ein kalter Topf. Rosa spült ihn einmal im Monat aus. Voll macht ihn keiner."],
	[["n_kalle", "!kalle_weg", "!kalle_tot"], "Auf Kalles Topf klebt ein Zettel: Nie leer. Nie kalt. Nie wieder allein im Keller.", "Auf Kalles Topf klebt ein Zettel: Nie leer. Nie kalt. Nie wieder allein im Keller."],
	[["lore_tot", "krause_weiss"], "Opa Krause putzt jeden Morgen den Sitz vorn rechts. Er sagt, sie sei schon ausgestiegen. Er sagt es sehr freundlich.", "Opa Krause putzt jeden Morgen den Sitz vorn rechts. Er sagt, sie sei schon ausgestiegen. Er sagt es sehr freundlich."],
	[["lore_tot", "!krause_weiss"], "Opa Krause wartet jeden Abend auf dem Südsteg. Du bist der einzige Mensch, der weiß, dass niemand kommt.", "Opa Krause wartet jeden Abend auf dem Südsteg. Du bist der einzige Mensch, der weiß, dass niemand kommt."],
	[["lore_erkannt", "!lore_tot"], "Jeden Abend hält Opa Krause am Südsteg die Bustür auf. In manchen Nächten summt unter dem Wasser jemand mit.", "Jeden Abend hält Opa Krause am Südsteg die Bustür auf. In manchen Nächten summt unter dem Wasser jemand mit."],
	[["pakt_offen"], "In der Schule am Alex hängt ein neues Blatt an der Wand. Ganz oben steht: Lore Krause. Darunter ist viel Platz, und die Kinder achten darauf, dass er leer bleibt.", "In der Schule am Alex hängt ein neues Blatt an der Wand. Ganz oben steht: Lore Krause. Darunter ist viel Platz, und die Kinder achten darauf, dass er leer bleibt."],
	[["pakt_schweigen"], "Im Herbst liegen wieder vierzig Filter auf dem Südsteg. Hatice zählt sie zweimal und sagt nichts.", "Im Herbst liegen wieder vierzig Filter auf dem Südsteg. Hatice zählt sie zweimal und sagt nichts."]]

## Neue Fragen an die Leute vom Alex, vor der Nacht und danach
const FRAGEN := {
"hatice": {"an": {
	"los": [{"t": "Warum legt heute Nacht keiner ab?", "wenn": ["!nacht_vorbei"], "zu": "n_warum"}],
	"wieder": [
		{"t": "Warum legt heute Nacht keiner ab?", "wenn": ["quest:nacht:1", "!n_filter"], "zu": "n_warum"},
		{"t": "Ich weiß, was mit Lore Krause passiert ist.", "wenn": ["quest:nacht:1", "n_pakt", "!n_hatice"], "zu": "n_pakt"},
		{"t": "Das Messgerät von Dr. Voss hat meine Lunge gemeldet. An wen?", "wenn": ["quest:nacht:1", "n_lunge", "!n_hatice"], "probe": ["reden", 32], "zu": "n_pakt", "nein": "n_nein"},
		{"t": "Ich brauche deine Wachen.", "wenn": ["quest:nacht:1", "n_hatice", "!n_wachen"], "zu": "n_wachen"},
		{"t": "Gib mir die Quittung von damals.", "wenn": ["quest:nacht:1", "n_hatice", "!hat:pakt:1"], "zu": "n_quittung"},
		{"t": "Ich bin so weit. Lass es Nacht werden.", "wenn": ["quest:nacht:1"], "zu": "n_bereit"},
		{"t": "Du musst den Leuten sagen, woher die Filter kommen.", "wenn": ["n_morgen", "n_hatice", "!pakt_offen", "!pakt_schweigen"], "zu": "m_sagen"}]},
	"neu": {
	"n_warum": {"t": "Weil ich es sage. … Einmal im Jahr, wenn die Filter kommen, bleiben abends alle drinnen. Das war schon so, als ich klein war. Es ist noch nie jemandem etwas passiert, der drinnen war.", "do": ["quest:nacht:1"], "a": [
		{"t": "Die Filter kommen von allein?", "zu": "n_filter"}, {"t": "Gut. Dann bleibe ich drinnen.", "zu": ""}]},
	"n_filter": {"t": "Vierzig Stück, in Wachstuch, auf dem Südsteg. Jeden Herbst. Ich habe zweihundert Leute, die atmen wollen. Da fragt man nicht, wer das Paket geschickt hat. … Dieses Jahr kamen sie zu früh. Mehr sage ich dazu nicht.", "do": ["set:n_filter", "xp:30"], "a": [{"t": "Jemand hier wird mir mehr sagen.", "zu": ""}]},
	"n_nein": {"t": "Linh misst viel, wenn der Tag lang ist. Geh schlafen, Strippe. Und schließ ab.", "a": [{"t": "Du lügst schlecht.", "zu": ""}]},
	"n_pakt": {"t": "(Sie schließt die Tür.) Zweitausendeinundfünfzig waren wir neunhundert, und jeden Morgen ein paar weniger. Dann stand etwas Weißes auf dem Steg und bot uns Luft an. Eine gesunde Lunge, ein einziges Mal, und dafür Filter, jedes Jahr. Ich war acht. Ich habe das geerbt, so wie andere Leute Geschirr.", "a": [{"t": "Und dieses Jahr?", "zu": "n_zettel"}]},
	"n_zettel": {"t": "Dieses Jahr lag ein Zettel dabei. »Abholung folgt.« Drei Tage bevor du gefallen bist. Ich dachte, sie wollen jemanden von uns. Dann hingst du da oben, sauber wie ein Teller. Und ich war erleichtert. Das ist das Schlimmste, was ich dir heute sage.", "do": ["set:n_hatice", "set:n_filter", "xp:90"], "a": [
		{"t": "Dann stell mir deine Wachen hin.", "wenn": ["!n_wachen"], "zu": "n_wachen"}, {"t": "Gib mir die Quittung von damals.", "zu": "n_quittung"}, {"t": "Das müssen die Leute erfahren.", "zu": "n_sagen"}, {"t": "Ich mache das allein.", "zu": ""}]},
	"n_wachen": {"t": "Bolle, und noch einer, der nicht zittert. Wenn morgen früh einer von ihnen fehlt, sagst du es der Mutter. Nicht ich.", "do": ["set:n_wachen", "xp:30"], "a": [{"t": "Gib mir auch die Quittung von damals.", "wenn": ["!hat:pakt:1"], "zu": "n_quittung"}, {"t": "Einverstanden.", "zu": ""}]},
	"n_quittung": {"t": "Sechsundvierzig Jahre in dieser Schublade. »Eins. Geliefert.« Mein Vorgänger hat sie aufgehoben, falls jemand fragt. Es hat nie jemand gefragt.", "do": ["gib:pakt:1", "xp:40"], "a": [{"t": "Und ich brauche deine Wachen.", "wenn": ["!n_wachen"], "zu": "n_wachen"}, {"t": "Heute fragt jemand.", "zu": ""}]},
	"n_sagen": {"t": "Heute? Zweihundert Leute in Panik, im Dunkeln, auf einem Platz mit zwölf Löchern? Morgen. Wenn wir morgen noch hier sind, sage ich es ihnen. Oder du.", "do": ["set:n_versprochen"], "a": [{"t": "Dann gib mir wenigstens die Quittung.", "wenn": ["!hat:pakt:1"], "zu": "n_quittung"}, {"t": "Ich nehme dich beim Wort.", "zu": ""}]},
	"n_bereit": {"t": "Dann mache ich die Lampen aus. Nicht, weil ich will. Sie gehen in dieser Nacht immer von selbst aus, und mir ist lieber, es war meine Hand.", "a": [{"t": "Noch nicht. Ich muss noch etwas besorgen.", "zu": ""}, {"t": "(Hinausgehen.)", "zu": "", "do": ["nacht:warten"]}]},
	"morgen_sieg": {"t": "Da draußen liegt ein Stück weißer Schlauch, und die Kinder springen darüber. Sechsundvierzig Jahre lang haben wir geglaubt, so etwas kann man nicht schlagen. Das Boot gehört dir. Nicht geliehen. Dir.", "do": ["set:n_morgen", "set:boot_frei", "quest:nacht:9", "xp:120"], "a": [{"t": "Wer schickt so etwas?", "zu": "m_haus"}, {"t": "Ich muss los.", "zu": ""}]},
	"morgen_still": {"t": "Kein Schuss, kein Schrei, und trotzdem fehlt keiner. Ich habe gezählt, die ganze Nacht, dreimal. Ich weiß nicht, was da draußen war, und ich glaube, ich will es auch nicht wissen. Das Boot gehört dir.", "do": ["set:n_morgen", "set:boot_frei", "quest:nacht:9", "xp:120"], "a": [{"t": "Du solltest es wissen wollen. Wer schickt so etwas?", "zu": "m_haus"}, {"t": "Ich muss los.", "zu": ""}]},
	"morgen_kalle": {"t": "Kalle ist weg. Der Topf steht noch da, er ist kalt. Elf Jahre lang war dieser Topf nicht ein einziges Mal kalt. … Nimm das Boot. Und sieh mich heute bitte nicht an.", "do": ["set:n_morgen", "set:boot_frei", "quest:nacht:9", "xp:60"], "a": [{"t": "Wer schickt so etwas?", "zu": "m_haus"}, {"t": "Ich hole ihn zurück.", "zu": "m_haus", "do": ["set:kalle_versprochen"]}, {"t": "(Gehen.)", "zu": ""}]},
	"morgen_geholt": {"t": "Du warst weg. Die ganze Nacht. Und jetzt stehst du hier, nass bis auf die Knochen, und atmest. Von dort ist noch nie jemand zurückgekommen. Setz dich. Nein, ich setze mich. … Das Boot gehört dir.", "do": ["set:n_morgen", "set:boot_frei", "quest:nacht:9", "xp:120"], "a": [{"t": "Sie nennen es Haus Stille.", "zu": "m_haus"}, {"t": "Ich muss los.", "zu": ""}]},
	"morgen_allein": {"t": "Du hast die Kette geknackt und bist gefahren. Ich mache dir keinen Vorwurf, ich hätte es genauso gemacht. Er war hier. Er hat dich gesucht, er hat alle Türen gezählt, und bei Kalle hat er geklopft.", "do": ["set:n_morgen", "quest:nacht:9", "xp:30"], "a": [{"t": "Wer schickt so etwas?", "zu": "m_haus"}, {"t": "(Gehen.)", "zu": ""}]},
	"m_haus": {"t": "Auf jedem Filter ist ein Stempel. Zwei Wörter: Haus Stille. Mehr hatte ich nie. Und es kommt wieder. In drei Nächten, das sagt es immer, und es hält sich daran. Finde deine Leute, bevor es sie findet.", "do": ["set:weiss_hausstille", "set:n_hatice", "xp:40"], "a": [
		{"t": "Die Leute müssen es erfahren.", "wenn": ["!pakt_offen"], "zu": "m_sagen"}, {"t": "Das bleibt unter uns.", "zu": "m_schweigen"}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"m_sagen": {"t": "Ja. … (Sie geht hinaus auf den Platz, stellt sich auf eine Kiste und sagt es. Alles. Es dauert vier Minuten. Dann hilft ihr jemand von der Kiste herunter.) Das war Nour. Sie sagt, ab morgen steht es im Geschichtsunterricht.", "do": ["set:pakt_offen", "xp:120"], "a": [{"t": "Das war mutig.", "zu": ""}]},
	"m_schweigen": {"t": "Dann sind wir jetzt zu dritt. Krause, du und ich. Willkommen im Verein. Der Beitrag ist hoch.", "do": ["set:pakt_schweigen"], "a": [{"t": "Bis bald, Hatice.", "zu": ""}]}}},
"krause": {"an": {"wieder": [
		{"t": "Heute Nacht legt keiner ab. Warum?", "wenn": ["quest:nacht:1", "!n_pakt", "!n_krause"], "zu": "n_wetter"},
		{"t": "Was ist wirklich mit Lore passiert?", "wenn": ["quest:nacht:1", "!n_pakt", "n_krause"], "probe": ["reden", 38], "zu": "n_lore", "nein": "n_zu"},
		{"t": "In Rosas Bar läuft wieder B 7. Wer ist sie holen gekommen?", "wenn": ["quest:nacht:1", "!n_pakt", "n_krause", "musik_an"], "zu": "n_lore"},
		{"t": "Hier, ein Klarsaft. Und jetzt die Wahrheit über Lore.", "wenn": ["quest:nacht:1", "!n_pakt", "n_krause", "hat:tran:1"], "zu": "n_lore", "do": ["nimm:tran:1"]},
		{"t": "In dem weißen Anzug war jemand. Es war Lore.", "wenn": ["lore_erkannt", "!lore_tot", "!krause_weiss"], "zu": "m_lebt"},
		{"t": "Ich habe den Weißen getötet. Herr Krause, es war Lore.", "wenn": ["lore_tot", "!krause_weiss", "!krause_luege"], "zu": "m_tot"},
		{"t": "Der Anzug war leer.", "wenn": ["lore_tot", "!krause_weiss", "!krause_luege"], "zu": "m_luege"}]},
	"neu": {
	"n_wetter": {"t": "Wejen dem Wetter. … Wat kiekste so? Is immer dit Wetter. War ooch dit Wetter, dit meene Lore jeholt hat. Dit Wasser, mein ick. Dit Wasser hat se jeholt.", "do": ["set:n_krause"], "a": [{"t": "Sie haben zuerst »geholt« gesagt.", "zu": "n_zu"}, {"t": "Das tut mir leid.", "zu": ""}]},
	"n_zu": {"t": "Und denn hab ick Wasser jesacht. Jeh ma weiter, mir tun die Jelenke weh. Ohne Klarsaft red ick heut nich mehr.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"n_lore": {"t": "Dit Wasser hat se nich jeholt. Ick sach dit seit sechsundvierzig Jahren, und keener fragt nach. Eener musste mit, eener mit sauberer Lunge, sonst keene Filter. Dit Los war meins. Und morgens is ihre Seite kalt, und uffm Tisch steht der Kaffee. Runterjejangen isse, bevor ick wach war. Zu dem Weißen.", "do": ["set:n_pakt", "xp:120"], "a": [{"t": "Kommt er heute Nacht?", "zu": "n_er"}, {"t": "Sie hat es für Sie getan.", "zu": "n_er"}]},
	"n_er": {"t": "Er zählt immer erst. Elf Töne, janz sauber. Und weeßte wat? Eenmal, vor Jahren, da hat er wat jesummt. Ick stand am Fenster und hab jedacht, jetzt werd ick verrückt. Dit war B 7.", "do": ["set:n_summt", "xp:30"], "a": [{"t": "Bleiben Sie heute Nacht im Bus, Herr Krause.", "zu": ""}]},
	"m_lebt": {"t": "Jesprochen hat se? Wat hat se jesacht? … Ob der Hunderter noch fährt. (Er setzt die Mütze auf. Er setzt sie wieder ab. Er setzt sie auf.) Sach ihr, er wartet. Sach ihr, ick hab die Tür offen. Wennde se wiedersiehst, sach ihr jenau dit.", "do": ["set:krause_weiss", "gib:tran:2", "xp:180"], "a": [{"t": "Genau das.", "zu": ""}]},
	"m_tot": {"t": "… Ick hab se sechsundvierzig Jahre lang jeden Abend nach Hause jebracht. Im Kopp. Na. Denn isse jetz wohl anjekommen. Lass mich ma 'n Oogenblick, ja?", "do": ["set:krause_weiss", "xp:120"], "a": [{"t": "(Ihn allein lassen.)", "zu": ""}]},
	"m_luege": {"t": "Leer. Na denn. … Du lügst schlecht, Kind. Aber du lügst nett. Jeh ma. Ick wart hier noch 'n bisschen.", "do": ["set:krause_luege"], "a": [{"t": "(Gehen.)", "zu": ""}]}}},
"linh": {"an": {"wieder": [
		{"t": "Dieses Glas, in das ich geatmet habe. Woher hast du das Gerät?", "wenn": ["quest:nacht:1", "linh_rein", "!n_lunge"], "zu": "n_geraet"},
		{"t": "Kann man eine saubere Lunge verstecken?", "wenn": ["quest:nacht:1", "n_lunge", "!n_tee_da"], "zu": "n_tee"},
		{"t": "Wer hat hier noch so eine Lunge?", "wenn": ["n_lunge", "!weiss_kalle"], "zu": "n_wer"}]},
	"neu": {
	"n_geraet": {"t": "Aus einer Kiste mit den Filtern. Bestes Gerät, das ich je hatte. (Sie dreht es um. An der Unterseite blinkt etwas, ganz klein.) Das hat noch nie geblinkt. … Es sendet. Du hast hineingeatmet, und es hat gesendet. Und ich halte es dir auch noch hin.", "do": ["set:n_lunge", "xp:70"], "a": [{"t": "Kann man eine saubere Lunge verstecken?", "zu": "n_tee"}, {"t": "Wer hat hier noch so eine Lunge?", "zu": "n_wer"}]},
	"n_tee": {"t": "Man kann sie verkleiden. Aschetee. Drei Schluck, und du klingst eine Nacht lang wie alle anderen. Es brennt, du hustest schwarz, und ich verspreche dir nichts. Trink ihn erst, wenn das Licht ausgeht.", "do": ["set:n_tee_da", "gib:aschetee:1", "xp:20"], "a": [{"t": "Wer hat hier noch so eine Lunge?", "wenn": ["!weiss_kalle"], "zu": "n_wer"}, {"t": "Danke, Doktor.", "zu": ""}]},
	"n_wer": {"t": "Kalle. Elf Jahre über der Brühe, immer mit Maske, wegen der Haare im Topf. Kein einziger Faden. Ich habe es ihm nie gesagt. So etwas behält man hier besser für sich.", "do": ["set:weiss_kalle", "xp:30"], "a": [{"t": "Kann man so eine Lunge verstecken?", "wenn": ["!n_tee_da"], "zu": "n_tee"}, {"t": "Jemand sollte es ihm heute noch sagen.", "zu": ""}]}}},
"bolle": {"an": {"wieder": [
		{"t": "Heute Nacht kommt etwas aus dem Wasser. Ich brauche Leute.", "wenn": ["quest:nacht:1", "!n_wachen"], "probe": ["reden", 34], "zu": "n_ja", "nein": "n_neinb"},
		{"t": "Und wenn die Kette am Südsteg heute offen wäre? (40 Watt)", "wenn": ["quest:nacht:1", "!boot_frei", "geld:40"], "zu": "n_kette"}]},
	"neu": {
	"n_ja": {"t": "Ick hab's ja jewusst. Jedet Jahr sacht se, bleibt drinne, und jedet Jahr sind morjens Abdrücke uffm Steg. Nasse. Von Schuhen, die hier keener hat. Ick komm mit. Und ick bring noch eenen mit, der doof jenuch is.", "do": ["set:n_wachen", "xp:40"], "a": [{"t": "Danke, Bolle.", "zu": ""}]},
	"n_neinb": {"t": "Ohne Wort von Hatice? Keene Chance. Ick bin hier die Wache, nich die Kavallerie.", "a": [{"t": "Dann hole ich mir ihr Wort.", "zu": ""}]},
	"n_kette": {"t": "Vierzig Watt, und ick hab jeschlafen. Dit kann ick jut. Aber eens sach ick dir: Wennde fährst, is trotzdem Nacht. Nur eben ohne dich.", "do": ["geld:-40", "set:boot_frei", "set:n_bestochen"], "a": [{"t": "Du hast geschlafen.", "zu": ""}]}}},
"stulle": {"an": {"wieder": [{"t": "Kannst du heute Nacht alle Lampen auf einmal anmachen?", "wenn": ["quest:nacht:1", "!n_licht"], "zu": "n_lampen"}], "danach": [{"t": "Kannst du heute Nacht alle Lampen auf einmal anmachen?", "wenn": ["quest:nacht:1", "!n_licht"], "zu": "n_lampen"}]},
	"neu": {
	"n_lampen": {"t": "Alle? Auf einmal? Das hält der Generator genau einen Atemzug aus, dann fliegt er mir um die Ohren. … Einen Atemzug. Wofür denn?", "a": [
		{"t": "Leg die Reserve vor, dann hält er drei.", "probe": ["mechanik", 34], "zu": "n_hebel", "nein": "n_reserve"},
		{"t": "Hier ist Draht für eine zweite Leitung. (6 Draht)", "wenn": ["hat:draht:6"], "zu": "n_hebel", "do": ["nimm:draht:6"]},
		{"t": "Für mich. Ich habe dir den Dieb gefunden.", "wenn": ["dieb_geloest"], "zu": "n_hebel"},
		{"t": "Vergiss es.", "zu": ""}]},
	"n_reserve": {"t": "Die Reserve ist seit vierzehn Tagen kaputt, das sieht man doch am Regler. Wenn du mir Draht bringst, ziehe ich eine zweite Leitung. Sechs Stück, ordentliche.", "a": [{"t": "Ich suche welchen.", "zu": ""}]},
	"n_hebel": {"t": "Gut. Ich sitze heute Nacht am Hebel. Du rufst, ich ziehe. Und wenn es mir die Augenbrauen wegbrennt, will ich neue.", "do": ["set:n_licht", "xp:60"], "a": [{"t": "Du rettest vielleicht jemanden, Stulle.", "zu": ""}]}}},
"zange": {"an": {"wieder": [{"t": "Ich brauche etwas, das durch Stahl geht.", "wenn": ["quest:nacht:1", "!hat:kabelschere:1"], "zu": "n_schere"}]},
	"neu": {"n_schere": {"t": "Kabelschere, vom Flughafen. Die beißt durch alles, was nicht zurückbeißt. Fünfundzwanzig Watt. Und bring sie wieder, ich schlafe damit.", "a": [{"t": "Abgemacht. (25 Watt)", "wenn": ["geld:25"], "zu": "", "do": ["geld:-25", "gib:kabelschere:1"]}, {"t": "Ein andermal.", "zu": ""}]}}},
"rosa": {"an": {"wieder": [{"t": "Lass die Truhe heute Nacht laufen. B 7, immer wieder.", "wenn": ["quest:nacht:1", "musik_an", "!n_lied"], "zu": "n_truhe"}]},
	"neu": {"n_truhe": {"t": "Die ganze Nacht? Dasselbe Lied? … Ich habe vierzig Jahre lang dasselbe Lied gehört, Schätzchen, ich halte das aus. Ich mache die Tür auf. Dann hat der ganze Platz etwas davon.", "do": ["set:n_lied", "xp:40"], "a": [{"t": "Danke, Rosa.", "zu": ""}]}}},
"kalle": {"an": {
	"wieder": [{"t": "Kalle, heute Nacht sucht etwas nach sauberen Lungen. Du hast eine.", "wenn": ["quest:nacht:1", "weiss_kalle", "!n_kalle"], "zu": "n_warnung"}, {"t": "Du bist noch da.", "wenn": ["n_kalle", "nacht_vorbei", "!kalle_dank"], "zu": "m_keller"}],
	"danach": [{"t": "Kalle, heute Nacht sucht etwas nach sauberen Lungen. Du hast eine.", "wenn": ["quest:nacht:1", "weiss_kalle", "!n_kalle"], "zu": "n_warnung"}, {"t": "Du bist noch da.", "wenn": ["n_kalle", "nacht_vorbei", "!kalle_dank"], "zu": "m_keller"}]},
	"neu": {
	"n_warnung": {"t": "Ich? Ich huste doch. … Nein. Stimmt. Ich huste nie. Ich dachte immer, das liegt an der Brühe. (Er sieht den Topf an, dann die Tür.) Ich gehe heute Nacht in den Keller. Der Topf kommt mit.", "do": ["set:n_kalle", "xp:60"], "a": [{"t": "Und mach niemandem auf.", "zu": ""}]},
	"m_keller": {"t": "Neun Stunden im Keller, mit vierzig Litern Brühe auf dem Schoß. Irgendwann hat draußen etwas gezählt, bis elf, ganz sauber. Weißt du, wie schwer das ist, nicht nachzusehen, wenn man Koch ist? … Iss. Heute zahlst du nicht.", "do": ["set:kalle_dank", "gib:tee:2", "gib:brot:1", "heile", "xp:60"], "a": [{"t": "(Essen.)", "zu": ""}]}}},
"milo": {"an": {"erst": [{"t": "Warum sind hier heute Abend alle drinnen?", "wenn": ["quest:nacht:1", "!n_milo"], "zu": "n_weisser"}], "danach": [{"t": "Warum sind hier heute Abend alle drinnen?", "wenn": ["quest:nacht:1", "!n_milo"], "zu": "n_weisser"}]},
	"neu": {"n_weisser": {"t": "Wegen dem Weißen. Der kommt, wenn das Licht müde wird. Dann zählt er. Elf Mal macht es ping. Ich hab letztes Jahr unter der Decke mitgezählt, und bei elf hab ich die Luft angehalten, damit er mich nicht hört. Opa Krause hat auch die Luft angehalten. Frag den mal.", "do": ["set:n_milo", "set:n_krause", "xp:30"], "a": [{"t": "Heute hältst du dir einfach die Ohren zu.", "zu": ""}]}}}}

const D := {
"n_boot": {
	"erst": {"t": "Das Boot hängt an einer Kette. Am Schloss ein neues Schild: »Heute nicht. H. B.« Das Wasser dahinter ist glatt wie ein Tuch, und es ist kein einziges anderes Boot draußen.", "a": [
		{"t": "Das Schloss knacken.", "probe": ["mechanik", 44], "zu": "auf", "nein": "zu"},
		{"t": "Die Kette mit der Kabelschere durchschneiden.", "wenn": ["hat:kabelschere:1"], "zu": "auf"},
		{"t": "Zurück auf den Platz.", "zu": ""}]},
	"zu": {"t": "Das Schloss ist von Zange. Es hat vier Riegel, und einer davon ist ein Witz auf deine Kosten.", "a": [{"t": "Zurück auf den Platz.", "zu": ""}]},
	"auf": {"t": "Die Kette fällt ins Wasser, und das Geräusch läuft einmal um den ganzen Platz. Niemand kommt. Du könntest jetzt fahren. Niemand würde es dir übel nehmen, außer vielleicht du.", "do": ["set:boot_frei", "xp:40"], "a": [{"t": "Ablegen, bevor es dunkel wird.", "zu": "sicher"}, {"t": "Noch nicht.", "zu": ""}]},
	"frei": {"t": "Der Kormoran liegt lose am Steg. In einer Stunde ist es dunkel. Was heute Nacht hier passiert, passiert auch ohne dich.", "a": [{"t": "Ablegen, bevor es dunkel wird.", "zu": "sicher"}, {"t": "Hierbleiben.", "zu": ""}]},
	"sicher": {"t": "Die Leine ist schon in deiner Hand. Hinter dir macht jemand ein Fenster zu, dann noch eins, dann alle. Wenn du jetzt fährst, sucht es dich hier. Und es findet dann jemand anderen.", "a": [{"t": "Fahren.", "zu": "", "do": ["nacht:fort"]}, {"t": "Die Leine wieder festmachen.", "zu": ""}]}},
"nacht": {
	"erst": {"t": "Es fängt mit der Stille an. Der Generator setzt aus, dann das Neon, dann die Lampen, eine nach der anderen, als ginge jemand über den Platz und pustete sie aus. Dann kommt der erste Ton. Er kommt aus dem Wasser.", "a": [
		{"t": "Auf den Platz hinausgehen.", "zu": "", "do": ["nacht:platz"]},
		{"t": "Den Aschetee trinken.", "wenn": ["hat:aschetee:1"], "zu": "tee"},
		{"t": "Unter Krauses Bus kriechen und warten.", "probe": ["schleichen", 38], "zu": "bus", "nein": "gefunden"}]},
	"tee": {"t": "Er schmeckt nach Straße. Beim zweiten Schluck brennt es, beim dritten hustest du, und auf deinem Ärmel ist ein schwarzer Fleck. Du klingst wie alle hier. Zum ersten Mal.", "do": ["nimm:aschetee:1", "set:n_tee", "schaden:5"], "a": [{"t": "Auf den Platz hinausgehen.", "zu": "", "do": ["nacht:platz"]}]},
	"gefunden": {"t": "Du hältst den Atem an. Genau das hört es. Das Licht auf seinem Helm dreht sich zu dir um, ohne Eile, und bleibt.", "a": [{"t": "Aufstehen.", "zu": "", "do": ["nacht:nah"]}]},
	"bus": {"t": "Zehn Töne. Elf. Dann geht etwas Weißes vorbei, so nah, dass du das Wasser aus seinen Stiefeln laufen hörst. Auf dem Rücken trägt es zwei rote Flaschen, ganz ohne Schutz. Es bleibt vor der Nudelbar stehen.", "do": ["set:n_flaschen"], "a": [
		{"t": "Liegen bleiben.", "wenn": ["!n_kalle"], "zu": "klopfen"}, {"t": "Liegen bleiben.", "wenn": ["n_kalle"], "zu": "leer"},
		{"t": "Aufstehen und ihm von hinten folgen.", "zu": "", "do": ["set:n_hinterhalt", "nacht:nah"]}]},
	"tuer": {"t": "Der Weiße hat dich verloren. Er steht vor der Nudelbar, den Haken in der Hand, und hebt die andere.", "a": [
		{"t": "Nichts tun.", "wenn": ["!n_kalle"], "zu": "klopfen"}, {"t": "Nichts tun.", "wenn": ["n_kalle"], "zu": "leer"},
		{"t": "Von hinten heranlaufen.", "zu": "", "do": ["set:n_hinterhalt", "nacht:nah"]}]},
	"klopfen": {"t": "Es klopft. Dreimal, sehr höflich. Kalle macht auf, weil Kalle immer aufmacht. Er ruft nicht. Das Letzte, was du hörst, ist der Deckel, den er noch auf den Topf legt.", "do": ["set:kalle_weg", "set:nacht_versteckt"], "a": [{"t": "(Warten, bis es hell wird.)", "zu": "", "do": ["nacht:ende"]}]},
	"leer": {"t": "Es klopft. Dreimal, sehr höflich. Niemand macht auf. Es wartet so lange, wie man wartet, wenn man keine Eile kennt. Dann geht es ins Wasser zurück, Stufe für Stufe, als gäbe es dort eine Treppe.", "do": ["set:nacht_versteckt", "xp:150"], "a": [{"t": "(Ausatmen.)", "zu": "", "do": ["nacht:ende"]}]}},
"abholer": {
	"erst": {"t": "Eins. Von elf. Bitte ruhig atmen. Es tut nicht weh. Es tut nie weh.", "a": [
		{"t": "(Ihm hustend ins Fenster atmen.)", "wenn": ["n_tee"], "zu": "befallen"},
		{"t": "Jetzt, Stulle!", "wenn": ["n_licht"], "zu": "licht", "do": ["blitz"]},
		{"t": "(Still sein. Aus der Bar kommt Musik.)", "wenn": ["n_lied"], "zu": "lied"},
		{"t": "Berlin hat schon geliefert. Hier ist die Quittung.", "wenn": ["hat:pakt:1"], "zu": "quittung"},
		{"t": "Wer schickt dich?", "wenn": ["!weiss_bestellt"], "zu": "wer"},
		{"t": "Nicht mich. Drüben, der Koch. Der ist auch sauber.", "wenn": ["weiss_kalle", "!n_kalle"], "zu": "koch"},
		{"t": "Ich komme mit.", "zu": "mit"},
		{"t": "(Angreifen.)", "zu": "", "do": ["kampf:abholer"]}]},
	"wer": {"t": "Haus Stille dankt für Ihre Geduld. Sie werden erwartet. Ihr Stuhl ist vorbereitet.", "do": ["set:weiss_bestellt", "set:weiss_hausstille", "xp:40"], "a": [{"t": "Welcher Stuhl?", "zu": "erst"}]},
	"mit": {"t": "Vernünftig. Die meisten sind vernünftig.", "a": [{"t": "(Dem Licht folgen.)", "zu": "", "do": ["set:n_freiwillig", "nacht:holen"]}, {"t": "Ich habe es mir anders überlegt.", "zu": "", "do": ["kampf:abholer"]}]},
	"koch": {"t": "Danke für Ihre Mithilfe. Sie werden vorgemerkt.", "do": ["set:kalle_weg", "set:kalle_verraten", "set:nacht_verkauft"], "a": [{"t": "(Wegsehen.)", "zu": "", "do": ["nacht:ende"]}]},
	"befallen": {"t": "(Das Licht wandert über dein Gesicht. Hinter dem Glas klickt etwas.) Befallen. Kein Fund. Bitte entschuldigen Sie die Störung.", "do": ["xp:120"], "a": [
		{"t": "(Er dreht sich um, zur Nudelbar. Nichts sagen.)", "wenn": ["!n_kalle"], "zu": "klopft", "do": ["set:nacht_getaeuscht"]},
		{"t": "(Er dreht sich um und geht zurück ins Wasser.)", "wenn": ["n_kalle"], "zu": "", "do": ["set:nacht_getaeuscht", "nacht:ende"]},
		{"t": "(Ihm in den Rücken fallen.)", "zu": "", "do": ["set:n_hinterhalt", "kampf:abholer"]}]},
	"klopft": {"wer": "erz", "bild": "-", "t": "Es klopft. Dreimal, sehr höflich. Kalle macht auf, weil Kalle immer aufmacht. Er ruft nicht. Das Letzte, was du hörst, ist der Deckel, den er noch auf den Topf legt.", "do": ["set:kalle_weg"], "a": [{"t": "(Schwarz husten.)", "zu": "", "do": ["nacht:ende"]}]},
	"licht": {"wer": "erz", "t": "Zwölf Straßen, dreihundert Lampen, ein Atemzug. So hell war der Platz noch nie. Das Glas in seinem Helm wird schwarz, und der Weiße steht da wie jemand, der nachts vor dem offenen Kühlschrank erwischt wird.", "do": ["set:n_blind"], "a": [
		{"t": "(Die Kabelschere an den Schlauch.)", "wenn": ["hat:kabelschere:1"], "zu": "schnitt"},
		{"t": "(Zuschlagen, solange er nichts sieht.)", "zu": "", "do": ["kampf:abholer"]}]},
	"schnitt": {"wer": "erz", "t": "Einmal zudrücken. Es zischt, der Schlauch peitscht über das Pflaster und verschwindet im Wasser wie ein Aal. Der Anzug macht zwei Schritte rückwärts, dann noch einen. Im Helm klopft jemand von innen ans Glas. Dann ist er weg.", "do": ["set:nacht_vertrieben", "set:abh_schlauch", "xp:280", "gib:gewebe:4", "gib:zelle:4"], "a": [{"t": "Da hat jemand geklopft.", "zu": "", "do": ["set:lore_gesehen", "nacht:ende"]}]},
	"lied": {"wer": "erz", "t": "Morgen fährt der Hunderter ans Meer. Der Haken sinkt. Der Weiße steht still, mitten im Takt, und dann, sehr leise, durch Glas und Gummi, summt etwas mit.", "do": ["set:n_blind"], "a": [
		{"t": "Lore?", "wenn": ["n_pakt"], "zu": "lore1"},
		{"t": "Geh nach Hause.", "zu": "lied_weg"},
		{"t": "(Zuschlagen, solange er lauscht.)", "zu": "", "do": ["kampf:abholer"]}]},
	"lied_weg": {"wer": "erz", "t": "Er hört bis zum Ende zu. An der Stelle, wo auf der Platte der Kratzer ist, zuckt der Helm, als hätte ihn jemand gerufen. Dann geht er. Den ganzen Weg bis zum Wasser bleibt er im Takt.", "do": ["set:nacht_abgewiesen", "xp:200"], "a": [{"t": "(Ihm nachsehen.)", "zu": "", "do": ["nacht:ende"]}]},
	"quittung": {"t": "(Er nimmt das Papier zwischen zwei Finger. Das Licht läuft über die Zeile, hin und her.) Eins. Geliefert. Zweitausendeinundfünfzig. … Widerspruch. Der Vorgang wird geprüft. Drei Nächte.", "do": ["nimm:pakt:1", "set:nacht_abgewiesen", "xp:220"], "a": [{"t": "Lassen Sie sich ruhig Zeit.", "zu": "", "do": ["nacht:ende"]}]},
	"knie": {"wer": "erz", "t": "Er geht in die Knie, erst das eine, dann das andere, wie eine Maschine, die eine Treppe zählt. Die Lampe flackert. Hinter dem Glas bewegt sich etwas, und es ist kein Licht.", "a": [
		{"t": "Den Helm öffnen.", "zu": "helm"},
		{"t": "Geh. Und sag ihnen, ich bin nicht zu haben.", "zu": "lauf"},
		{"t": "Es zu Ende bringen.", "zu": "tod"}]},
	"lauf": {"t": "Vorgang unterbrochen. Drei Nächte. … Danke.", "do": ["set:nacht_vertrieben"], "a": [{"t": "Hat er danke gesagt?", "zu": "", "do": ["nacht:ende"]}]},
	"tod": {"wer": "erz", "t": "Du triffst die Flasche noch einmal. Es wird sehr weiß und dann sehr ruhig. Im Helm liegt eine alte Frau, das Gesicht zur Seite, als würde sie aus einem Fenster sehen. Am Handgelenk ein Stoffband, von Hand bestickt: L. Krause.", "bild": "lore", "do": ["set:lore_tot", "set:nacht_vertrieben", "gib:handschuh:1", "xp:120"], "a": [{"t": "(Den Helm wieder schließen.)", "zu": "", "do": ["nacht:ende"]}]},
	"helm": {"wer": "erz", "bild": "lore", "t": "Das Glas ist von innen beschlagen. Dahinter sitzt eine sehr alte Frau mit sehr sauberer Haut. Sie blinzelt in die Asche, als wäre es Schnee.", "do": ["set:lore_gesehen"], "a": [
		{"t": "Lore?", "wenn": ["n_pakt"], "zu": "lore1"},
		{"t": "Wer sind Sie?", "wenn": ["!n_pakt"], "zu": "fremd"},
		{"t": "(Sie aus dem Anzug ziehen.)", "zu": "ziehen"}]},
	"fremd": {"wer": "lore", "bild": "lore", "t": "Ist das schon … die Endstation? Ich habe den Namen vergessen. Es geht von allein, wissen Sie. Ich atme nur. Machen Sie bitte wieder zu. Es ist so laut hier draußen.", "a": [{"t": "(Den Helm schließen und sie gehen lassen.)", "zu": "", "do": ["set:nacht_vertrieben", "nacht:ende"]}, {"t": "(Sie aus dem Anzug ziehen.)", "zu": "ziehen"}]},
	"ziehen": {"wer": "erz", "bild": "lore", "t": "Der Anzug lässt sie nicht los. Er ist überall angewachsen, am Rücken, an den Handgelenken, am Hals. Als du ziehst, schreit nicht sie, sondern er. Du lässt los. Er steht auf, ganz allein, und trägt sie fort.", "do": ["set:nacht_vertrieben"], "a": [{"t": "(Ihr nachsehen.)", "zu": "", "do": ["nacht:ende"]}]},
	"lore1": {"wer": "lore", "bild": "lore", "t": "Fährt … der Hunderter noch?", "do": ["set:lore_erkannt", "xp:150"], "a": [{"t": "Er steht am Alex. Heinz wartet darin.", "wenn": ["!krause_tot"], "zu": "lore2"}, {"t": "Er steht am Alex. Heinz ist tot.", "wenn": ["krause_tot"], "zu": "lore2b"}]},
	"lore2b": {"wer": "lore", "bild": "lore", "t": "Dann sitzt er schon vorn. Er wollte immer einmal vorn sitzen und nicht fahren müssen. … Lauf, Kind. Ich halte es fest. Ich habe es jetzt nicht mehr eilig.", "a": [{"t": "Ich hole Sie da raus.", "zu": "lore3"}]},
	"lore2": {"wer": "lore", "bild": "lore", "t": "Heinz. Der soll nicht warten. Der soll schlafen, der hat Frühschicht. … Ich kann hier nicht raus, Kind. Es geht von allein, ich atme nur. Lauf. Ich halte es fest, solange ich mich an das Lied erinnere.", "a": [{"t": "Ich hole Sie da raus.", "zu": "lore3"}]},
	"lore3": {"wer": "lore", "bild": "lore", "t": "Das hat der Letzte auch gesagt. … Drei Nächte, dann kommt es wieder, und dann weiß ich nichts mehr von dir. Nimm den Handschuh mit. Da steht mein Name drin. Falls ich frage.", "do": ["gib:handschuh:1", "set:nacht_erkannt", "xp:200"], "a": [{"t": "(Den Handschuh nehmen.)", "zu": "", "do": ["nacht:ende"]}]}},
"glocke": {
	"erst": {"t": "Dunkel. Dann ein Summen, dann Licht, weiß und ohne Quelle. Eine Kugel aus Stahl, kaum größer als deine Kapsel. An der Wand elf Haken. An zehn davon hängt ein Anzug, und unter jedem steht ein Name. Cass. Ivo. Sanne. Der elfte Haken ist leer. Darunter steht deiner.", "do": ["set:nacht_geholt", "xp:120"], "a": [{"t": "Ist da jemand?", "zu": "stimme"}, {"t": "(Sofort nach einem Ausgang suchen.)", "zu": "luke"}]},
	"stimme": {"wer": "intendantin", "bild": "intendantin", "t": "Guten Abend. Bitte erschrecken Sie nicht, ich bin nur eine Stimme. Man nennt mich die Intendantin. Es tut mir leid, dass es so grob zugegangen ist. Haben Sie Durst? Links von Ihnen steht Wasser. Es ist das sauberste, das es gibt.", "do": ["set:weiss_intendantin", "set:weiss_hausstille"], "a": [
		{"t": "Was wollt ihr von uns?", "zu": "will"}, {"t": "Woher wusstet ihr, dass wir kommen?", "zu": "wusste"}, {"t": "(Das Wasser stehen lassen und nach einem Ausgang suchen.)", "zu": "luke"}]},
	"will": {"wer": "intendantin", "bild": "intendantin", "t": "Elf Stühle, an elf Pulten, in elf Städten. Daran hängt der Himmel, und unter diesem Himmel leben Menschen, die zu krank sind, um ihn zu verlieren. Auf den Stühlen darf nur sitzen, wer nicht hustet. Ich würde Ihnen gern etwas Schöneres anbieten. Es gibt nichts Schöneres.", "do": ["set:weiss_elf", "xp:120"], "a": [
		{"t": "Woher wusstet ihr, dass wir kommen?", "wenn": ["!weiss_liste"], "zu": "wusste"}, {"t": "(Nach einem Ausgang suchen.)", "zu": "luke"}]},
	"wusste": {"wer": "intendantin", "bild": "intendantin", "t": "Man hat Sie angekündigt. Mit Namen, Gewicht und Blutgruppe. Es war eine sehr sorgfältige Liste. Jemand hat neben jeden Namen geschrieben, wovor Sie Angst haben, damit wir es vermeiden. Fragen Sie mich nicht, wer. Sie würden mich dafür hassen, und das hätte ich nicht verdient.", "do": ["set:weiss_liste", "xp:120"], "a": [
		{"t": "Und was wollt ihr von uns?", "wenn": ["!weiss_elf"], "zu": "will"}, {"t": "(Nach einem Ausgang suchen.)", "zu": "luke"}]},
	"luke": {"t": "Eine Luke unter deinen Füßen. Drei Riegel, dahinter Druck, dahinter die Spree. Niemand hält dich auf. Das ist beinahe das Unheimlichste daran.", "a": [
		{"t": "Die Riegel aufstemmen.", "probe": ["kraft", 6], "zu": "auf", "nein": "klemmt"},
		{"t": "Den Ballast abwerfen.", "probe": ["mechanik", 38], "zu": "auf", "nein": "klemmt"},
		{"t": "Lassen Sie mich gehen. Ich komme freiwillig wieder, wenn Berlin versorgt ist.", "probe": ["reden", 42], "zu": "wort", "nein": "klemmt"},
		{"t": "Den Atem anhalten und die Scheibe einschlagen.", "zu": "scheibe"}]},
	"klemmt": {"t": "So geht es nicht. Etwas knackt, aber es ist nur dein Handgelenk. Die Kugel sinkt weiter, ganz ruhig, wie ein Aufzug.", "a": [{"t": "Dann eben die Scheibe.", "zu": "scheibe"}]},
	"auf": {"t": "Das Wasser kommt nicht herein, es ist einfach da. Dann oben, dann Luft, schlechte, dreckige, herrliche Luft. Unter dir geht ein Licht aus, ganz langsam, als hätte jemand keine Eile.", "do": ["xp:150"], "a": [{"t": "(Schwimmen.)", "zu": "", "do": ["nacht:heim"]}]},
	"wort": {"wer": "intendantin", "bild": "intendantin", "t": "Wissen Sie, das glaube ich Ihnen sogar. Ich war auch einmal jemand, der vorher noch etwas erledigen musste. Drei Nächte. Und ziehen Sie sich bitte etwas Trockenes an.", "do": ["set:wort_gegeben", "xp:150", "gib:wasser:3"], "a": [{"t": "(Die Luke geht von selbst auf.)", "zu": "", "do": ["nacht:heim"]}]},
	"scheibe": {"t": "Beim dritten Schlag springt sie. Du verlierst einen Stiefel, die Hälfte deines Geldes und für einen Moment auch die Richtung. Dann ist oben wieder oben.", "do": ["schaden:14", "wunde:arm", "set:n_halb"], "a": [{"t": "(Schwimmen.)", "zu": "", "do": ["nacht:heim"]}]}}}

# --- Regeln --------------------------------------------------------------------------------
static func steht_aus() -> bool: return Spiel.kapitel == 1 and Spiel.f("akt1") and Spiel.quest("nacht") == 1 and not Spiel.f("nacht_vorbei")
static func boot_zu() -> bool: return Spiel.kapitel == 1 and Spiel.f("akt1") and not Spiel.f("boot_frei") and not Spiel.wut.has("alex")

static func tu(h: Node, was: String) -> void:
	match was:
		"warten": _anfang(h)
		"platz", "nah": _los(h, was == "nah")
		"ende": await ende(h)
		"holen": await holen(h)
		"heim": await ende(h, "strand")
		"fort": _fort(h)

static func _anfang(h: Node) -> void:
	if not steht_aus() or Spiel.f("nacht_an"): return
	Spiel.hp = Spiel.max_hp(); Spiel.wunden = []; Spiel.flaggen["nacht_an"] = true
	var fehlt := Spiel.stumme() # wer tot ist oder nicht mehr mit dir redet, hilft heute Nacht auch nicht
	for p in [["stulle", "n_licht"], ["rosa", "n_lied"], ["bolle", "n_wachen"]]: if p[0] in fehlt: Spiel.flaggen.erase(p[1])
	if Spiel.f("kalle_tot"): Spiel.flaggen["n_kalle"] = true # hinter der Tuer ist niemand mehr
	await h._zu(1.2); h.karte.gesperrt = true
	var w := Nacht.new(); w.name = "Nacht"; w.haupt = h; w.karte = h.karte; h.karte.add_child(w); w.dunkel()
	h.karte.setze_ab("abend"); Ton.musik("wildnis"); await h._auf(1.6)
	h.rede("nacht", null)

static func _los(h: Node, nah: bool) -> void:
	var w: Nacht = h.karte.get_node_or_null("Nacht")
	if w: w.komm(nah)

## Er nimmt dich mit: keine Niederlage, sondern ein Ort, den Sieger nie sehen
static func holen(h: Node) -> void:
	await h._zu(1.0); Ton.fx("flut", -4); Spiel.hp = maxi(Spiel.hp, 16)
	if not Spiel.f("n_kalle") and Spiel.f("n_freiwillig"): pass
	var k: Karte = h.karte; var w: Nacht = k.get_node_or_null("Nacht")
	if w: w.schwarz()
	await h.get_tree().create_timer(1.2).timeout; Ton.musik("titel"); h.hud.visible = false
	await h._auf(1.4); h.rede("glocke", null)

static func ende(h: Node, marke := "") -> void:
	h.karte.gesperrt = true
	await h._zu(1.2)
	if Spiel.f("n_halb"): Spiel.geld = Spiel.geld / 2; Spiel.flaggen.erase("n_halb")
	for f in ["nacht_an", "abholer_feind", "n_blind", "n_hinterhalt"]: Spiel.flaggen.erase(f)
	if Spiel.f("kalle_weg") and Spiel.quest("suppen") == 1: Spiel.setze_quest("suppen", 8)
	Spiel.flaggen["nacht_vorbei"] = true; _ohne_hatice(); Spiel.hp = maxi(Spiel.hp, Spiel.max_hp() * 6 / 10); Spiel.setze_quest("nacht", 2); Spiel.zeit_vergeht(9)
	if Spiel.stunden <= 0: return
	var k: Karte = h.karte; var z: Vector2i = k.marken.get(marke, k.strippe.zelle)
	h.reise_an("alex", z); h.hud.ortsschild("Der Morgen danach", "Es wird grau, also ist es Tag")

## Ist Hatice tot oder redet sie nicht mehr, haelt dich danach niemand mehr auf
static func _ohne_hatice() -> void:
	if "hatice" in Spiel.stumme(): Spiel.flaggen["n_morgen"] = true; Spiel.flaggen["boot_frei"] = true; Spiel.setze_quest("nacht", 9)

## Vor der Nacht davongefahren
static func _fort(h: Node) -> void:
	Spiel.flaggen["nacht_vorbei"] = true; Spiel.flaggen["nacht_allein"] = true; Spiel.setze_quest("nacht", 2); _ohne_hatice()
	if Spiel.f("kalle_tot"): Spiel.flaggen["n_kalle"] = true
	if not Spiel.f("n_kalle"): Spiel.flaggen["kalle_weg"] = true
	if Spiel.f("kalle_weg") and Spiel.quest("suppen") == 1: Spiel.setze_quest("suppen", 8)
	Ton.fx("sonar", -4); h.hud.melde("Hinter dir gehen am Alex die Lampen aus. Alle, eine nach der anderen. Über das Wasser kommt ein Ton, dann noch einer.", Stil.KORALLE)
	h.karte.entferne("kalle") if Spiel.f("kalle_weg") else null
	Spiel.speichern(h.karte.strippe.zelle); h.fahre()

static func nach_kampf(h: Node, sieg: bool) -> void:
	h.karte.gesperrt = true; Spiel.flaggen.erase("abholer_feind"); h.karte.aktualisiere_feinde()
	if not sieg: await h.get_tree().create_timer(1.6).timeout; await holen(h); return
	var ab: Figur = null
	for f in h.karte.figuren: if f.id == "abholer": ab = f
	for q in ["schlauch", "bein", "lampe"]: if ab and ab.zonen.has(q): Spiel.flaggen["abh_" + q] = true
	Spiel.wirke(["xp:260", "gib:zelle:5", "gib:schaltung:4", "gib:keramik:3"])
	if ab: ab.set_process(false); ab.anim = 4; ab.zeit = .26; ab.queue_redraw()
	await h.get_tree().create_timer(1.0).timeout; var d := Dialogfenster.new(); d.haupt = h; d.anfang = "knie"; d.setup("abholer", ab); h.oeffne(d)
	d.vorbei.connect(func(): h.schliesse(); h._erledige())

# --- Auf der Karte -------------------------------------------------------------------------
var haupt: Node
var karte: Karte
var ab: Figur
var _schleier: ColorRect
var _mat := ShaderMaterial.new()
var _ton := 1.0
var _zahl := 0
var _weg := 0.0
var _zeit := 0.0
var _blitz := 0.0
var _leine := Line2D.new()
var _da := false

func dunkel() -> void:
	var l := CanvasLayer.new(); l.layer = 1; add_child(l); _schleier = ColorRect.new(); _schleier.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _schleier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat.shader = load("res://shader/nacht.gdshader"); _schleier.material = _mat; l.add_child(_schleier)
	for f in karte.figuren.duplicate(): # alle sitzen hinter verriegelten Tueren
		if f == karte.strippe or f in karte.gefolge or f.tot or f.daten.has("fass"): continue
		karte.figuren.erase(f); f.queue_free()
	Spiel.aktion.connect(_auf_aktion)

func schwarz() -> void: _mat.set_shader_parameter("nacht", Vector3(.0, .0, .0)); _mat.set_shader_parameter("anzahl", 0); set_process(false)

func _exit_tree() -> void:
	if Spiel.aktion.is_connected(_auf_aktion): Spiel.aktion.disconnect(_auf_aktion)

func _auf_aktion(art: String, _w: String) -> void:
	if art == "blitz": _blitz = 1.0; Ton.fx("strom", -2); Ton.fx("glocke", -8)

func komm(nah: bool) -> void:
	var L := karte.strippe; var wo: Vector2i = karte.marken["start"]
	if nah: wo = karte.freie_zelle(L.zelle + (Vector2i(5, -3) if not Spiel.f("n_hinterhalt") else Vector2i(-3, -3)), L.zelle)
	ab = karte._neu("abholer", karte.freie_zelle(wo, L.zelle), "abholer"); ab.geschw = 2.3
	_leine.width = 7; _leine.default_color = Color("b9b8ac"); _leine.joint_mode = Line2D.LINE_JOINT_ROUND; karte._liegend.add_child(_leine)
	_da = true; _zahl = 0; _ton = .4; karte.gesperrt = false; karte.hinweis.emit("Etwas kommt aus dem Wasser.")
	if not nah:
		karte.gesperrt = true; karte._folge = false; karte.kamera.position = karte._begrenzt(ab.position); await get_tree().create_timer(3.4).timeout
		if not is_instance_valid(karte): return
		karte.gesperrt = false; karte._folge = true; karte.kamera.position = karte._begrenzt(L.position)
	elif Spiel.f("n_hinterhalt"): ab.richtung = posmod(ab.richtung + 4, 8); ab.weg.clear(); karte.hinweis.emit("Er sieht dich nicht. Zwei rote Flaschen, eine Armlänge entfernt."); _da = false

func _process(dt: float) -> void:
	_zeit += dt; _blitz = move_toward(_blitz, 0.0, dt * .22); _male()
	if not is_instance_valid(ab) or ab.tot: return
	_ziehe_leine()
	if karte.kampf.aktiv or karte.gesperrt: return
	_ton -= dt
	if _ton < 0 and _zahl < 11: _zahl += 1; _ton = 1.9; Ton.fx("sonar", -6 - clampf(Karte.abstand(ab.zelle, karte.strippe.zelle) * .35, 0, 12)); karte.schwebetext(ab.position + Vector2(0, -150), str(_zahl), Stil.SALZ, 26)
	if not _da: return
	var L := karte.strippe; var d := Karte.abstand(ab.zelle, L.zelle); var hoert := d < (5.0 if Spiel.schleicht else 60.0) and _zeit < 95
	if d < 3.3 and karte.sicht(ab.zelle, L.zelle) and hoert: _da = false; L.halt(); ab.weg.clear(); ab.blicke(L.zelle); L.blicke(ab.zelle); haupt.rede("abholer", ab); return
	_weg -= dt
	if _weg < 0:
		_weg = .7; var ziel: Vector2i = L.zelle if hoert else karte.marken["nudel"]
		if not hoert and Karte.abstand(ab.zelle, ziel) < 5: _da = false; ab.weg.clear(); var f := Dialogfenster.new(); f.haupt = haupt; f.anfang = "tuer"; f.setup("nacht", null); haupt.oeffne(f); f.vorbei.connect(func(): haupt.schliesse(); haupt._erledige()); return
		var p := karte.astar.get_id_path(ab.zelle, karte.freie_zelle(ziel, ab.zelle))
		if p.size() > 1: p.pop_front(); ab.geschw = 2.5; ab.gehe(p)

## Der Schlauch, der bis ins Wasser reicht
func _ziehe_leine() -> void:
	if ab.zonen.has("schlauch"): _leine.visible = false; return
	var a := ab.position + Vector2(0, -8); var b: Vector2 = karte.mitte(karte.marken["exit"]); var n := 26; var p: PackedVector2Array = []
	for i in n + 1:
		var t := i / float(n); var q := a.lerp(b, t); q += Vector2(0, 1).rotated(t * 5.0 + _zeit * .4) * sin(t * PI) * 34.0; p.append(q)
	_leine.points = p

func _male() -> void:
	if _schleier == null: return
	var tr := karte.get_viewport().get_canvas_transform(); var z := tr.get_scale().x; var l: Array[Vector3] = []; var g := _schleier.get_viewport_rect().size
	l.append(Vector3((tr * karte.strippe.position).x, (tr * karte.strippe.position).y - 50 * z, 300 * z))
	if is_instance_valid(ab): var q := tr * ab.position; l.append(Vector3(q.x, q.y - 110 * z, 250 * z + sin(_zeit * 9) * 6)); l.append(Vector3(q.x, q.y - 30 * z, 330 * z))
	for f in karte.figuren: if f.ist_begleiter and l.size() < 7: var q2: Vector2 = tr * f.position; l.append(Vector3(q2.x, q2.y - 60 * z, 210 * z))
	var arr: PackedVector3Array = []; for i in 8: arr.append(l[i] if i < l.size() else Vector3.ZERO)
	_mat.set_shader_parameter("licht", arr); _mat.set_shader_parameter("anzahl", l.size()); _mat.set_shader_parameter("masse", g); _mat.set_shader_parameter("blitz", _blitz)

## Wer dir hilft, wenn du ihm vorher geholfen hast
static func helfer(k: Karte) -> Array:
	var r: Array = []; var L := k.strippe; var wer: Array = []
	if Spiel.f("n_wachen") and not Spiel.f("bolle_tot"): wer.append_array(["bolle", "wachmann"])
	if Spiel.quest("mehl") == 9 and not "wanda" in Spiel.stumme(): wer.append("wanda")
	if Spiel.quest("ring") == 9 and not "jupp" in Spiel.stumme(): wer.append("jupp")
	for i: String in wer.slice(0, 3):
		var f: Figur = k._neu(i, k.freie_zelle(L.zelle + Vector2i(randi_range(-4, 4), randi_range(2, 5)), L.zelle), i + "_nacht")
		f.ist_begleiter = true; r.append(f)
		k.schwebetext(f.position, {"bolle": "Ick bin da!", "wachmann": "Ich auch. Glaube ich.", "wanda": "Finger weg von meinem Platz!", "jupp": "Und in der blauen Ecke!"}[i], Stil.SENF, 26)
	return r
