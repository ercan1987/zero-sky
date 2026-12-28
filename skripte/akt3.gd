class_name Akt3 extends RefCounted
## Akt 3: das Rauschen, Anselm in der Glocke, der Abholer zum zweiten Mal, das Angebot der Intendantin.
## Merker: angesteckt (rs_stemmen, rs_reden, rs_geheim, rs_offen, daempfer), anselm_vorbei (anselm_mit, anselm_dort, anselm_tot, anselm_gegangen, anselm_verraten, anselm_gedeckt),
## ab2_vorbei (lore_frei, ab2_besiegt, ab2_getaeuscht, ab2_geholt), angebot_nein, angebot_ja, angebot_luege

const NAMEN := {"rauschen": ["Ein Kratzen", "Irgendwo hinter der Lunge"], "f_glocke": ["Taucherglocke Nummer zwei", "Unter der Spree, Kanal 9"], "oben2": ["Auf dem Wrack", "Etwas Weißes steht am Bug"], "angebot": ["Kanal 1", "Jemand spricht sehr deutlich"], "heimkehr": ["Der letzte Bus", "Endstation Alexanderplatz"], "ada_brief": ["Bordrechner", "Eine Nachricht, die noch nicht gelesen war"]}
const SPRECHER := {"anselm": ["Anselm", "Steuermann der Kranich"], "zwei": ["Der Abholer", "Zwei von elf"], "krause": ["Opa Krause", "Letzter Busfahrer Berlins"], "abholer": ["Der Abholer", "Eins von elf"], "ada": ["Ada Lindow", "Tiefhall, aufgezeichnet"]}
const GEGENSTAENDE := {
	"daempfer": {"n": "Dämpfer von Dr. Voss", "art": "quest", "wert": 0, "ico": "chip", "txt": "Klemmt hinter dem Ohr. Macht aus zweihundert Stimmen ein Meer. Mit dem Daumen stellt man ihn leiser oder lauter."},
	"band9": {"n": "Tonband, Kanal 9", "art": "quest", "wert": 0, "ico": "folie", "txt": "Zehn Namen, immer im Kreis, in Anselms Stimme. Zwischen dem siebten und dem achten holt er jedes Mal Luft."},
	"liste": {"n": "Die Liste", "art": "quest", "wert": 0, "ico": "protokoll", "txt": "Elf Namen, Gewicht, Blutgruppe. Dahinter in kleiner, ordentlicher Schrift, wovor jeder Angst hat. Bei dir steht: davor, dass keiner kommt."}}
const QUESTS := {
	"rauschen": ["Das Rauschen", {
		1: "Du hast dich angesteckt. Silberne Fäden in der Lunge, und dahinter Stimmen. Wer angesteckt ist, kann nicht nach Tiefhall zurück. Dr. Voss am Alex weiß vielleicht, wie man damit lebt.",
		9: "Du hörst sie alle. Das ist keine Krankheit mehr. Es ist nur sehr laut."}],
	"kanal9": ["Zehn Namen im Kreis", {
		1: "Auf Kanal 9 liest jemand eure Namen vor, immer im Kreis: »Hier ist es sicher. Komm zum Licht.« Es ist Anselms Stimme. Sie kommt aus einer zweiten Taucherglocke, südlich der Siegessäule, tief unter der Spree.",
		2: "Anselm hat die Liste geschrieben. Und er hat die Kapseln vier Sekunden zu früh gelöst. Entscheide, was er für dich ist.",
		9: "Anselms Stimme ist aus dem Netz verschwunden."}]}
const FIGUREN := Alexander.AKTLEUTE
const START := {"anselm": [[[], "alex"]], "krause": [[["lore_frei", "!krause_lore"], "zuhause"]]}

const NACHKLANG := [
	[["lore_frei", "!krause_tot"], "Der letzte Bus steht noch am Alex, aber er fährt jetzt jeden Abend: einmal im Kreis, zwei Fahrgäste, sie vorn rechts, er am Steuer. Sie schläft meistens. Er sagt die Haltestellen trotzdem an.", "Der letzte Bus steht noch am Alex, aber er fährt jetzt jeden Abend: einmal im Kreis, zwei Fahrgäste, sie vorn rechts, er am Steuer. Sie schläft meistens. Er sagt die Haltestellen trotzdem an."],
	[["anselm_mit", "anselm_verraten"], "Anselm wohnt am Alex, in einem Container ohne Fenster. Er hat selbst darum gebeten. Die Kinder bringen ihm Suppe und fragen, was er getan hat. Er sagt es ihnen jedes Mal.", "Anselm wohnt am Alex, in einem Container ohne Fenster. Er hat selbst darum gebeten. Die Kinder bringen ihm Suppe und fragen, was er getan hat. Er sagt es ihnen jedes Mal."],
	[["anselm_mit", "anselm_gedeckt"], "Anselm repariert am Alex Funkgeräte. Alle mögen ihn. Nachts schaltet er Kanal 9 ein und hört zu, wie niemand spricht.", "Anselm repariert am Alex Funkgeräte. Alle mögen ihn. Nachts schaltet er Kanal 9 ein und hört zu, wie niemand spricht."],
	[["anselm_dort"], "Unter der Spree liest jemand zehn Namen vor. Du weißt, wo. Du hast die Luke wieder geschlossen.", "Unter der Spree liest jemand zehn Namen vor. Du weißt, wo. Du hast die Luke wieder geschlossen."],
	[["angebot_ja"], "In Tiefhall trägt jemand deinen Namen in eine Liste ein, unter »Rückkehrer«. Zehn Zeilen darunter bleiben leer.", "In Tiefhall trägt jemand deinen Namen in eine Liste ein, unter »Rückkehrer«. Zehn Zeilen darunter bleiben leer."]]

const FRAGEN := {
"linh": {"an": {"wieder": [
		{"t": "Ich huste, Doktor.", "wenn": ["quest:rauschen:1", "!linh_rs"], "zu": "rs"},
		{"t": "Hier sind Schaltkreise und Draht für den Dämpfer. (3 Schaltkreise, 4 Draht)", "wenn": ["linh_rs", "!hat:daempfer:1", "hat:schaltung:3", "hat:draht:4"], "zu": "rs_fertig", "do": ["nimm:schaltung:3", "nimm:draht:4"]}]},
	"neu": {
	"rs": {"t": "Zeig den Ärmel. … Ja. Willkommen in Berlin. Drei bis vier Wochen kratzt es, dann hörst du andere, und dann musst du dich entscheiden, ob du zuhörst. Ich habe bei elf Leuten gesehen, wie das ist, wenn man es nicht tut. Sie werden sehr müde.", "do": ["set:linh_rs"], "a": [
		{"t": "Kann ich damit nach Hause?", "zu": "rs_heim"}, {"t": "Kann man es leiser machen?", "zu": "rs_bau"}]},
	"rs_heim": {"t": "In ein geschlossenes Loch mit zweitausendvierhundert Leuten, die noch nie eine Erkältung hatten? Du weißt die Antwort. Du wolltest nur, dass sie jemand anderes sagt. … Es tut mir leid. Setz dich. Der Stuhl ist sauber.", "do": ["set:weiss_schleuse", "xp:40"], "a": [{"t": "(Sich setzen.)", "zu": "rs_bau"}, {"t": "(Stehen bleiben.)", "zu": ""}]},
	"rs_bau": {"t": "Leiser geht. Drei Schaltkreise, vier Stück Draht, und ich baue dir einen Regler hinters Ohr. Weg geht es davon nicht. Aber du bestimmst, wann du die Tür aufmachst.", "a": [{"t": "Ich besorge die Teile.", "zu": ""}]},
	"rs_fertig": {"t": "Halt still. Gleich hörst du mich doppelt. … Und jetzt nur noch einmal? Gut. Daumen nach vorn ist leise, Daumen nach hinten ist alles. Dreh ihn nie ganz zu. Wer eine Weile nichts gehört hat, vergisst, dass die anderen noch da sind.", "do": ["gib:daempfer:1", "quest:rauschen:9", "xp:140"], "a": [{"t": "Danke, Linh.", "zu": ""}]}}},
"krause": {"an": {}, "neu": {
	"zuhause": {"t": "Se sitzt vorn rechts. Se hat jefragt, ob ick noch immer so ruckartich anfahre. Ick hab jesacht, Lore, der Motor is seit achtundvierzig Jahren aus. Da hat se jelacht. … Dr. Voss sacht, 'n paar Wochen. Ick hab sechsundvierzig Jahre jewartet, da nehm ick doch 'n paar Wochen. Wat glaubst'n du.", "do": ["set:krause_lore", "set:krause_weiss", "gib:tran:3", "xp:260"], "a": [{"t": "Fahren Sie vorsichtig, Herr Krause.", "zu": ""}]}}},
"hatice": {"an": {"wieder": [
		{"t": "Auf Kanal 9 liest jemand die Namen meiner Leute vor.", "wenn": ["quest:kanal9:1", "!hatice_k9"], "zu": "k9"}]},
	"neu": {"k9": {"t": "Das hören wir seit deinem Absturz. Ich dachte, es ist eine Aufzeichnung. Eine Aufzeichnung holt keine Luft. … Bolle hat es angepeilt: südlich der Siegessäule, wo die Spree am tiefsten ist. Fahr nicht hin, wollte ich sagen. Dann habe ich mir überlegt, was ich täte.", "do": ["set:hatice_k9", "sicht:1040:985:180", "xp:40"], "a": [{"t": "Danke, Hatice.", "zu": ""}]}}}}

const D := {
"rauschen": {
	"erst": {"t": "Es fängt mit einem Kratzen an. Du hustest in den Ärmel, und auf dem Ärmel glänzt etwas: ein Faden, silbern, dünn wie ein Haar. Er bewegt sich. Dann, sehr leise, hörst du jemanden atmen, der nicht im Raum ist.", "do": ["set:angesteckt", "quest:rauschen:1"], "a": [
		{"t": "(Die Zähne zusammenbeißen und dagegenhalten.)", "probe": ["kraft", 6], "zu": "stemmen", "nein": "offen"},
		{"t": "Wer ist da?", "zu": "reden"},
		{"t": "(Den Ärmel umkrempeln. Das darf niemand sehen.)", "zu": "geheim"},
		{"t": "(Nichts tun. Zuhören.)", "zu": "offen"}]},
	"stemmen": {"t": "Du presst alles zusammen, was sich zusammenpressen lässt. Das Atmen wird leiser, das Kratzen auch. Es ist wie eine Tür, gegen die jemand lehnt. Nicht böse. Nur schwer. Solange du dich dagegenstemmst, bleibt sie zu. Du wirst dich ab jetzt immer ein bisschen dagegenstemmen.", "do": ["set:rs_stemmen", "rausch:20", "xp:120"], "a": [{"t": "(Weitergehen.)", "zu": "heim"}]},
	"reden": {"t": "Stille. Dann eine Frau, erschrocken: »Du hörst mich?« Dann ein Mann, der im Schlaf redet. Ein Kind, das zählt. Jemand, der weint und nicht will, dass man es merkt. Es sind keine Geister. Es sind die Nachbarn. »Entschuldigung«, sagst du. »Falsche Wohnung.« Jemand lacht.", "do": ["set:rs_reden", "rausch:50", "xp:160"], "a": [{"t": "(Langsam ausatmen.)", "zu": "heim"}]},
	"geheim": {"t": "Du krempelst den Ärmel um, wischst dir den Mund ab und lächelst jemandem zu, der dich nicht gefragt hat. Es geht erstaunlich gut. Tiefhall hat dich dein ganzes Leben lang darauf vorbereitet, dass man Husten nicht zeigt.", "do": ["set:rs_geheim", "rausch:40", "xp:120"], "a": [{"t": "(Weitergehen.)", "zu": "heim"}]},
	"offen": {"t": "Du tust nichts. Es kommt herein wie Wasser unter einer Tür, erst wenig, dann überall. Zweihundert Leute, jeder mit einem Satz, den er seit Jahren nicht laut gesagt hat. Du sitzt auf dem Boden und hältst dir die Ohren zu. Es hilft nicht. Nach einer Stunde hörst du auf, es zu versuchen, und da wird es besser.", "do": ["set:rs_offen", "rausch:60", "xp:160"], "a": [{"t": "(Aufstehen.)", "zu": "heim"}]},
	"heim": {"t": "Und erst dann, viel zu spät, fällt dir die Schleuse ein. Tiefhall. Zweitausendvierhundert Leute, die noch nie jemand angehustet hat. Tove, die wissen will, ob Regen laut ist. Du hast einen Weg nach Hause gesucht. Jetzt bist du das, was nicht hineindarf.", "a": [{"t": "(Sehr lange nichts sagen.)", "zu": "namen"}]},
	"namen": {"t": "In der Stille, die danach kommt, hörst du etwas anderes. Es ist nicht im Kopf, es ist im Funk. Kanal 9. Eine Männerstimme liest: »Cass. Ivo. Sanne. Hier ist es sicher. Kommt zum Licht.« Du kennst diese Stimme. Sie hat dir das Steuern beigebracht.", "do": ["quest:kanal9:1", "set:kanal9_nah", "sicht:1040:985:180"], "a": [{"t": "Anselm.", "zu": ""}]}},
"ada_brief": {
	"erst": {"wer": "ada", "bild": "-", "t": "»Diese hier spielt der Rechner erst ab, wenn du huste… wenn deine Werte sich ändern. Dann weißt du jetzt etwas, das ich dir hätte sagen müssen. Ich habe zwölf Jahre lang am Empfänger gesessen. Es war nicht still. Jede Nacht um neun hat ein Mann gesprochen. Er hat meinen Namen nicht gewusst. Ich habe seinen gewusst.«", "a": [{"t": "(Weiterhören.)", "zu": "zwei"}]},
	"zwei": {"wer": "ada", "bild": "-", "t": "»Der Rat hat gesagt: Wenn wir antworten, wollen sie zu uns. Alle. Ich habe das aufgeschrieben und abgeheftet. Und dann habe ich dich großgezogen und dir vom Alex erzählt, als stünde er noch. Er stand ja noch. Das war das Einzige, was ich mich getraut habe: dir die Wahrheit zu sagen und es Märchen zu nennen.«", "do": ["set:weiss_stille", "set:ada_brief", "xp:160"], "a": [{"t": "(Noch einmal abspielen.)", "zu": "erst"}, {"t": "(Ausschalten.)", "zu": ""}]}},
"f_glocke": {
	"erst": {"t": "Vierzehn Meter Wasser, dann Stahl, dann eine Luke, die von innen offen ist. Dieselbe Kugel wie damals, dieselben elf Haken, dasselbe weiße Licht ohne Quelle. An einem Tisch sitzt ein Mann mit einer Decke um die Schultern und liest in ein Mikrofon. »Elim. Nuri. Hier ist es sicher.« Er dreht sich nicht um.", "do": ["quest:kanal9:1", "set:glocke_gefunden"], "a": [
		{"t": "Anselm.", "zu": "a1"}, {"t": "(Zuhören, bis er Luft holt.)", "zu": "luft"}]},
	"luft": {"t": "»Ragna. Jaro. Wen.« Zwischen dem siebten und dem achten Namen holt er Luft, und seine Hand macht eine kleine Bewegung, als wollte sie einen Hebel ziehen, der nicht da ist. »Mika.« Dann sagt er deinen Namen. Dann sagt er ihn noch einmal, anders.", "a": [{"t": "Ich bin hier.", "zu": "a1"}]},
	"a1": {"wer": "anselm", "bild": "anselm", "t": "Geh weg. Geh weg, geh weg, geh sofort weg, das Licht ist an, siehst du nicht, dass das Licht … Du bist dünn geworden. Du solltest nicht hier sein. Ich lese das vor, damit sie kommen. Und jeden Tag hoffe ich, dass mich keiner von euch mehr mag.", "do": ["set:anselm_getroffen"], "a": [
		{"t": "Woher wussten sie von uns, Anselm?", "zu": "a2"},
		{"t": "»Jemand hat neben jeden Namen geschrieben, wovor wir Angst haben.« Warst du das?", "wenn": ["weiss_liste"], "zu": "a2b"},
		{"t": "Ich hole dich hier raus.", "zu": "a3"}]},
	"a2b": {"wer": "anselm", "bild": "anselm", "t": "Damit sie es vermeiden. Neben Jaro habe ich geschrieben: enge Räume. Neben Mika: Dunkelheit. Neben dich … (Er schiebt dir ein Blatt hin, vielfach gefaltet.) Verstehst du, wie freundlich ich mir dabei vorkam?", "do": ["gib:liste:1", "xp:60"], "a": [{"t": "Du hast unterschrieben.", "zu": "a2"}]},
	"a2": {"wer": "anselm", "bild": "anselm", "t": "Der Rat hat gefragt, wer unterschreibt. Elf gegen zweitausendvierhundert. Die Erde in den Kisten roch nach nichts mehr, und meine Enkelin wog weniger als ihr Mantel. Ich dachte: Wenn es einer tun muss, dann einer, der euch mag. Das ist der dümmste Satz, den ich je gedacht habe, und ich habe ihn neun Jahre lang gedacht.", "do": ["set:weiss_verkauf", "quest:kanal9:2", "xp:160"], "a": [
		{"t": "Und warum bin ich dann nicht in Haus Stille?", "zu": "a4"}, {"t": "Ich sollte dich hier sitzen lassen.", "zu": "a4"}]},
	"a3": {"wer": "anselm", "bild": "anselm", "t": "Nein. Du weißt nicht, wen du da herausholst. Frag erst. Frag mich, woher sie eure Blutgruppen haben.", "a": [{"t": "Woher?", "zu": "a2"}]},
	"a4": {"wer": "anselm", "bild": "anselm", "t": "Weil ich euch habe fallen sehen, auf dem Schirm, elf Punkte, alle auf dieselbe Stelle zu. Und dann hat Mika im Funk gesungen, um keine Angst zu haben. Da habe ich den Hebel gezogen. Vier Sekunden zu früh. Statt an einen Ort seid ihr an elf gefallen. Vier Sekunden. Mehr Gutes kriegst du aus mir nicht heraus, ich habe nachgesehen.", "do": ["set:weiss_vier", "xp:120"], "a": [{"t": "(Überlegen.)", "zu": "wahl"}]},
	"wahl": {"wer": "anselm", "bild": "anselm", "t": "Es kommt gleich wieder. Es kommt immer, wenn einer durch die Luke ist. Du hast vielleicht zehn Minuten. Mach damit, was du willst. Ich bin geübt darin, dass andere entscheiden.", "a": [
		{"t": "Du kommst mit. Und die anderen erfahren, was du getan hast. Von dir.", "zu": "mit_wahr"},
		{"t": "Du kommst mit. Das mit der Liste bleibt zwischen uns.", "zu": "mit_still"},
		{"t": "Lies weiter. Aber lies ab jetzt falsche Namen vor.", "probe": ["reden", 42], "zu": "falsch", "nein": "falsch_nein"},
		{"t": "(Das Tonband mitnehmen und die Luke hinter dir schließen.)", "zu": "dort"},
		{"t": "(Den Schlauch der Glocke durchtrennen.)", "zu": "sicher"}]},
	"mit_wahr": {"wer": "anselm", "bild": "anselm", "t": "Von mir. Allen zehn. … Das ist schlimmer als die Glocke. Gut. Ja. Dann hat das wenigstens die richtige Größe.", "do": ["set:anselm_mit", "set:anselm_verraten", "set:anselm_vorbei", "gib:band9:1", "quest:kanal9:9", "xp:240"], "a": [{"t": "Halt die Luft an.", "zu": "auf"}]},
	"mit_still": {"wer": "anselm", "bild": "anselm", "t": "Zwischen uns. Das ist sehr freundlich. (Er sieht dich lange an.) Du weißt, dass so etwas nie dort bleibt, wo man es hinlegt? Aber ich bin zu müde, um dich zu überreden. Ich nehme es.", "do": ["set:anselm_mit", "set:anselm_gedeckt", "set:anselm_vorbei", "gib:band9:1", "quest:kanal9:9", "xp:200"], "a": [{"t": "Halt die Luft an.", "zu": "auf"}]},
	"falsch": {"wer": "anselm", "bild": "anselm", "t": "Falsche Namen. Zehn Leute, die es nicht gibt, an zehn Orten, an denen nichts ist. (Zum ersten Mal lächelt er, und man sieht, wer er einmal war.) Ich fange mit meinem Mathelehrer an. Geh jetzt. Und wenn du sie findest, sag ihnen … nein. Sag ihnen nichts. Oder alles.", "do": ["set:anselm_dort", "set:anselm_falsch", "set:anselm_vorbei", "quest:kanal9:9", "xp:280"], "a": [{"t": "(Auftauchen.)", "zu": "", "do": ["akt:3:oben"]}]},
	"falsch_nein": {"wer": "anselm", "bild": "anselm", "t": "Sie prüfen das. Sie kennen eure Stimmen, eure Schrittlänge, alles. Ich habe sehr gründlich gearbeitet.", "a": [{"t": "(Überlegen.)", "zu": "wahl"}]},
	"dort": {"t": "Er nickt, als hätte er genau das bestellt. Du drehst das Rad an der Luke zu. Durch den Stahl hörst du ihn von vorn anfangen: »Cass. Ivo. Sanne.« Er lässt jetzt einen Namen aus. Deinen.", "do": ["set:anselm_dort", "set:anselm_vorbei", "gib:band9:1", "quest:kanal9:9", "xp:160"], "a": [{"t": "(Auftauchen.)", "zu": "", "do": ["akt:3:oben"]}]},
	"sicher": {"wer": "anselm", "bild": "anselm", "t": "Den dicken, nicht den dünnen. Der dünne ist nur das Licht. … Ich sage das nicht, um dich umzustimmen. Ich möchte nur, dass es ordentlich gemacht wird.", "a": [{"t": "(Schneiden.)", "zu": "tot"}, {"t": "(Das Messer sinken lassen.)", "zu": "wahl"}]},
	"tot": {"t": "Es zischt. Er setzt sich gerade hin, legt die Hände auf den Tisch und schaltet das Mikrofon aus. Das ist das Letzte, was er tut: Er schaltet das Mikrofon aus, damit es niemand hören muss.", "do": ["set:anselm_tot", "set:anselm_vorbei", "gib:band9:1", "quest:kanal9:9", "xp:100"], "a": [{"t": "(Auftauchen.)", "zu": "", "do": ["akt:3:oben"]}]},
	"auf": {"t": "Vierzehn Meter mit einem Mann, der seit Wochen nicht mehr gelaufen ist. Oben ziehst du ihn auf das erste, was schwimmt: eine alte Fähre, die hier quer liegt. Er hustet, lacht, hustet. Dann hört er auf zu lachen. Er sieht an dir vorbei.", "a": [{"t": "(Sich umdrehen.)", "zu": "", "do": ["akt:3:oben"]}]}},
"oben2": {
	"erst": {"wer": "abholer", "bild": "abholer", "t": "Eins. Von elf. Drei Nächte sind vorbei. Bitte ruhig atmen.", "a": [
		{"t": "Lore? Du hast mir etwas gegeben, falls du fragst. (Den Handschuh hinhalten.)", "wenn": ["hat:handschuh:1", "lore_erkannt"], "zu": "handschuh"},
		{"t": "(B 7 summen. Morgen fährt der Hunderter ans Meer.)", "wenn": ["n_pakt"], "zu": "summen"},
		{"t": "Ich habe der Intendantin mein Wort gegeben. Der Abend ist noch nicht zu Ende.", "wenn": ["wort_gegeben"], "zu": "wort"},
		{"t": "(In den Laderaum gleiten und die Luft anhalten.)", "probe": ["schleichen", 46], "zu": "versteckt", "nein": "gehoert"},
		{"t": "(Das Nebelhorn der Fähre kurzschließen.)", "probe": ["mechanik", 44], "zu": "horn", "nein": "horn_nein"},
		{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:abholer2"]},
		{"t": "(Anselm steht auf.)", "wenn": ["anselm_mit"], "zu": "anselm"},
		{"t": "Ich komme mit.", "zu": "mit"}]},
	"zwei": {"wer": "zwei", "bild": "abholer", "t": "Zwei. Von elf. Der erste Anzug ist außer Betrieb. Wir haben daraus gelernt. Bitte machen Sie es sich leicht.", "a": [
		{"t": "Ich habe der Intendantin mein Wort gegeben. Der Abend ist noch nicht zu Ende.", "wenn": ["wort_gegeben"], "zu": "wort"},
		{"t": "(In den Laderaum gleiten und die Luft anhalten.)", "probe": ["schleichen", 46], "zu": "versteckt", "nein": "gehoert"},
		{"t": "(Das Nebelhorn der Fähre kurzschließen.)", "probe": ["mechanik", 44], "zu": "horn", "nein": "horn_nein"},
		{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:abholer2"]},
		{"t": "(Anselm steht auf.)", "wenn": ["anselm_mit"], "zu": "anselm"},
		{"t": "Ich komme mit.", "zu": "mit"}]},
	"handschuh": {"wer": "erz", "bild": "-", "t": "Er nimmt ihn. Er dreht ihn um. Das Licht läuft über das Stoffband, Buchstabe für Buchstabe, und bleibt am letzten hängen. Dann hebt sich eine Hand, die nicht vom Motor gehoben wird, und zieht den Handschuh über den anderen Handschuh.", "a": [{"t": "Heinz hat die Tür offen gelassen.", "wenn": ["!krause_tot"], "zu": "lore1"}, {"t": "Der Hunderter steht noch am Alex.", "zu": "lore1"}]},
	"summen": {"wer": "erz", "bild": "-", "t": "Du triffst keinen einzigen Ton. Es reicht trotzdem. Der Weiße bleibt stehen, mitten im Schritt, und aus dem Helm kommt der zweite Vers, dünn und ganz sauber.", "do": ["set:lore_erkannt"], "a": [{"t": "Lore. Der Bus wartet.", "zu": "lore1"}, {"t": "(Ihn stehen lassen und leise gehen.)", "zu": "gegangen"}]},
	"lore1": {"wer": "lore", "bild": "lore", "t": "Ich kenne dich nicht. Aber du sagst seinen Namen, als hättest du ihn gestern gesehen. … Der Anzug lässt mich nicht los, Kind. Am Rücken sind zwei Hebel. Ich habe sechsundvierzig Jahre lang gewusst, dass da zwei Hebel sind. Ich komme nur nicht hin.", "a": [
		{"t": "(Beide Hebel ziehen.)", "zu": "frei"}, {"t": "Ohne den Anzug wirst du sterben.", "zu": "lore2"}]},
	"lore2": {"wer": "lore", "bild": "lore", "t": "Ich bin neunundsiebzig. Ich habe nicht vor, daran etwas zu ändern. Ich möchte nur vorher noch einmal vorn sitzen.", "a": [{"t": "(Beide Hebel ziehen.)", "zu": "frei"}]},
	"frei": {"wer": "erz", "bild": "lore", "t": "Der Anzug geht auf wie ein Schrank. Sie wiegt fast nichts. Hinter ihr steht er noch einen Moment da, leer und offen, macht einen Schritt, sucht sie, macht noch einen und kippt über die Bordwand. Ihr hört ihm beide zu, bis er unten ist.", "do": ["set:lore_frei", "set:lore_erkannt", "set:ab2_vorbei", "nimm:handschuh:1", "xp:400"], "a": [{"t": "(Sie zum Boot tragen.)", "zu": "", "do": ["akt:3:heimkehr"]}]},
	"wort": {"wer": "abholer", "bild": "abholer", "t": "(Das Licht wird schwächer, als würde jemand weit weg nachsehen.) Vermerkt. Die Intendantin lässt fragen, ob Sie Ihre Angelegenheiten geordnet haben. Sie sagt, sie wartet gern. Sie sagt, sie hat noch nie erlebt, dass jemand darauf zurückkommt.", "do": ["set:wort_zwei", "set:ab2_vorbei", "set:ab2_getaeuscht", "xp:200"], "a": [{"t": "Richten Sie ihr aus, ich komme. Aber nicht heute.", "zu": "", "do": ["akt:3:angebot"]}]},
	"versteckt": {"wer": "erz", "bild": "-", "t": "Über dir gehen Schritte. Elf hin, elf zurück. Einmal bleibt er genau über deinem Gesicht stehen, und Wasser tropft durch die Planke auf deine Stirn. Du blinzelst nicht. Dann ein Platschen und lange nichts.", "do": ["set:ab2_vorbei", "set:ab2_getaeuscht", "xp:240"], "a": [{"t": "(Hinausklettern.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"gehoert": {"wer": "erz", "bild": "-", "t": "Du hältst die Luft an. Der Faden in deiner Lunge nicht. Er glitzert ein bisschen und sagt allen, wo du bist.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:abholer2"]}, {"t": "Ich komme mit.", "zu": "mit"}]},
	"horn": {"wer": "erz", "bild": "-", "t": "Das Horn der Fähre hat seit 2049 nicht mehr gerufen, und es hat sich einiges aufgestaut. In dem Helm muss es klingen wie das Ende der Welt. Der Weiße dreht sich zweimal um sich selbst, tritt ins Leere und ist weg. Halb Berlin sitzt jetzt senkrecht im Bett.", "do": ["set:ab2_vorbei", "set:ab2_getaeuscht", "xp:260"], "a": [{"t": "(Loslassen.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"horn_nein": {"wer": "erz", "bild": "-", "t": "Es macht ein kleines Geräusch, wie jemand, der sich entschuldigt.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:abholer2"]}, {"t": "Ich komme mit.", "zu": "mit"}]},
	"gegangen": {"wer": "erz", "bild": "-", "t": "Du gehst rückwärts, Schritt für Schritt, und summst dabei weiter. Als du im Boot sitzt, steht er noch immer da und singt den dritten Vers. Den hast du noch nie gehört. Er handelt vom Nachhausekommen.", "do": ["set:ab2_vorbei", "set:ab2_getaeuscht", "xp:240"], "a": [{"t": "(Ablegen.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"anselm": {"wer": "anselm", "bild": "anselm", "t": "Lass. Ich weiß, wie das Formular aussieht. Einer von elf, lebend, sauber genug. Da steht nicht, welcher. (Er legt dir kurz die Hand auf die Schulter.) Diesmal bin ich vier Sekunden zu spät. Das gleicht sich aus.", "a": [
		{"t": "Nein. Du bleibst.", "zu": "erst2"}, {"t": "(Ihn gehen lassen.)", "zu": "anselm2"}]},
	"erst2": {"wer": "erz", "bild": "-", "t": "Er setzt sich wieder, sehr langsam. Der Weiße hat gewartet. Er wartet gut.", "a": [{"t": "(Kämpfen.)", "zu": "", "do": ["kampf:abholer2"]}, {"t": "Ich komme mit.", "zu": "mit"}, {"t": "Doch. Geh.", "zu": "anselm2"}]},
	"anselm2": {"wer": "erz", "bild": "-", "t": "Er geht auf den Weißen zu, wie man auf einen Schalter zugeht, wenn man endlich dran ist. »Anselm Reuter«, sagt er. »Elf von elf. Ich habe die Liste geschrieben, ich kenne die Nummer.« Dann sind nur noch Ringe auf dem Wasser.", "do": ["los:anselm_mit", "set:anselm_gegangen", "set:ab2_vorbei", "xp:200"], "a": [{"t": "(Den Ringen nachsehen.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"mit": {"wer": "erz", "bild": "-", "t": "Der Ring schließt sich um deinen Knöchel, ganz sanft. Das Wasser ist wärmer, als du es in Erinnerung hast. Oder du bist kälter.", "a": [{"t": "(Die Augen schließen.)", "zu": "", "do": ["akt:3:geholt"]}]},
	"knie": {"wer": "erz", "bild": "-", "t": "Zum zweiten Mal geht er vor dir in die Knie. Diesmal kennst du das Geräusch. Die Hebel am Rücken liegen frei, zwei Stück, und sie sind genau so weit auseinander, dass ein einzelner Mensch sie nicht selbst erreicht.", "a": [
		{"t": "(Beide Hebel ziehen.)", "wenn": ["!lore_tot"], "zu": "frei"},
		{"t": "(Beide Hebel ziehen.)", "wenn": ["lore_tot"], "zu": "leer"},
		{"t": "(Die Flaschen zerschlagen.)", "zu": "ende"}]},
	"leer": {"wer": "erz", "bild": "-", "t": "Der Anzug geht auf wie ein Schrank. Drinnen ist niemand. Nur ein Kragen, elf Schläuche und eine Vertiefung, ungefähr so groß wie du. Er ist noch frei gewesen. Er hat dich nicht geholt. Er hat dich anprobiert.", "do": ["set:ab2_vorbei", "set:ab2_besiegt", "gib:zelle:6", "gib:schaltung:5", "xp:260"], "a": [{"t": "(Ihn über Bord treten.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"ende": {"wer": "erz", "bild": "-", "t": "Es wird weiß und dann still. Was auch immer noch darin war, es hat nicht geschrien.", "do": ["set:lore_tot", "set:ab2_vorbei", "set:ab2_besiegt", "gib:zelle:6", "gib:schaltung:5", "xp:200"], "a": [{"t": "(Dastehen.)", "zu": "", "do": ["akt:3:angebot"]}]}},
"heimkehr": {
	"erst": {"wer": "erz", "bild": "lore", "t": "Der Bus steht da wie immer. Die Tür ist offen wie immer. Krause sitzt auf dem Fahrersitz, die Mütze auf den Knien, und sieht nach vorn, weil er seit sechsundvierzig Jahren nach vorn sieht. Sie steigt ein. Die zweite Stufe knarrt.", "a": [{"t": "(Draußen bleiben.)", "zu": "zwei"}]},
	"zwei": {"wer": "krause", "bild": "krause", "t": "Der Bus fährt nich mehr, junge … (Er dreht sich um. Er setzt die Mütze auf. Er setzt sie ab.) … Vorn rechts is frei.", "a": [{"t": "(Leise gehen.)", "zu": "drei"}]},
	"drei": {"wer": "lore", "bild": "lore", "t": "Heinz. Du hast ja immer noch keinen Kaffee getrunken.", "do": ["xp:200"], "a": [{"t": "(Die Tür zumachen.)", "zu": "", "do": ["akt:3:angebot"]}]},
	"allein": {"wer": "erz", "bild": "lore", "t": "Der Bus steht da, die Tür offen. Auf dem Fahrersitz liegt nur noch die Mütze. Sie setzt sich vorn rechts hin, legt die Mütze auf den Schoß und sieht nach vorn. »Er hat Frühschicht«, sagt sie. »Er kommt gleich.« Du setzt dich eine Reihe dahinter. Ihr wartet eine Weile.", "do": ["xp:160"], "a": [{"t": "(Sitzen bleiben, bis sie schläft.)", "zu": "", "do": ["akt:3:angebot"]}]}},
"angebot": {
	"erst": {"wer": "intendantin", "bild": "intendantin", "t": "Guten Abend. Verzeihen Sie, dass ich über Ihr eigenes Funkgerät spreche. Ich möchte Ihnen etwas anbieten, und ich möchte, dass Sie dabei sitzen. In einem Hangar bei Kourou steht ein Schiff. Der Storch. Er ist als einziges Ihrer drei Schiffe heil heruntergekommen. Er fliegt.", "do": ["set:weiss_storch", "set:weiss_intendantin", "set:weiss_hausstille"], "a": [{"t": "(Zuhören.)", "zu": "zwei"}]},
	"geholt": {"wer": "intendantin", "bild": "intendantin", "t": "Da sind Sie wieder. Diesmal ohne Glocke, wir haben uns beim letzten Mal ein wenig geschämt. Trinken Sie. Ich halte Sie nicht fest. Ich möchte Ihnen nur etwas anbieten, und dazu wollte ich Ihr Gesicht sehen. In einem Hangar bei Kourou steht ein Schiff. Der Storch. Er fliegt.", "do": ["set:weiss_storch", "set:weiss_intendantin", "set:weiss_hausstille"], "a": [{"t": "(Zuhören.)", "zu": "zwei"}]},
	"zwei": {"wer": "intendantin", "bild": "intendantin", "t": "Ein Platz, ein Kasten lebende Erde, und Tiefhall lebt. Das war doch Ihr Auftrag? Die Ansteckung lässt sich behandeln, wir haben hier Mittel, die Berlin nicht hat. Ich brauche dafür nur, was Ihre Juno auf ihr Papier gezeichnet hat: zehn Kurven, zehn Orte. Ich finde sie ohnehin. Mit Ihnen geht es nur sanfter.", "a": [
		{"t": "Und was machen Sie mit ihnen?", "zu": "was"},
		{"t": "Nein.", "zu": "nein"},
		{"t": "(Zehn Orte nennen. Falsche.)", "probe": ["reden", 44], "zu": "luege", "nein": "luege_nein"},
		{"t": "(Zehn Orte nennen. Die richtigen.)", "zu": "ja_sicher"}]},
	"was": {"wer": "intendantin", "bild": "intendantin", "t": "Ich setze sie auf Stühle. Bequeme Stühle. Sie werden atmen, und dadurch leben achtzig Millionen. Sie dürfen mich dafür verachten, das tun alle, die ich je gemocht habe. Nur rechnen Sie es vorher bitte einmal nach.", "a": [{"t": "Nein.", "zu": "nein"}, {"t": "(Zehn Orte nennen. Falsche.)", "probe": ["reden", 44], "zu": "luege", "nein": "luege_nein"}, {"t": "(Zehn Orte nennen. Die richtigen.)", "zu": "ja_sicher"}]},
	"nein": {"wer": "intendantin", "bild": "intendantin", "t": "Das hatte ich gehofft. Und ich hatte gehofft, dass Sie es nicht sagen. Beides, seltsam. Dann also auf die lange Art. Schlafen Sie gut. Und ziehen Sie sich etwas über, auf dem Wasser wird es kühl.", "do": ["set:angebot_nein", "set:angebot_da", "xp:160"], "a": [{"t": "(Ausschalten.)", "zu": ""}]},
	"luege": {"wer": "intendantin", "bild": "intendantin", "t": "Reykjavík. Lima. Perth. … Danke. Ich schicke noch heute jemanden los. Sie klingen erleichtert, das ist verständlich. Das Schiff wartet auf Sie, sobald ich die ersten drei habe.", "do": ["set:angebot_luege", "set:angebot_da", "xp:240"], "a": [{"t": "(Ausschalten und sehr lange ausatmen.)", "zu": ""}]},
	"luege_nein": {"wer": "intendantin", "bild": "intendantin", "t": "Lima liegt seit 2049 unter Wasser. Das macht nichts. Man lügt für Menschen, die man mag, das spricht für Sie.", "a": [{"t": "Dann hören Sie es eben so: Nein.", "zu": "nein"}, {"t": "(Die richtigen Orte nennen.)", "zu": "ja_sicher"}]},
	"ja_sicher": {"wer": "erz", "bild": "-", "t": "Zehn Kurven auf Junos Papier. Du kennst die Handschrift jeder einzelnen: Cass fliegt gerade, Ivo macht Schlenker. Wenn du das jetzt sagst, sitzen sie auf Stühlen, bevor du sie findest. Nicht alle. Aber die, zu denen du zuletzt kommst.", "a": [
		{"t": "(Es sagen.)", "zu": "ja"}, {"t": "(Den Mund wieder zumachen.) Nein.", "zu": "nein"}]},
	"ja": {"wer": "intendantin", "bild": "intendantin", "t": "Danke. Ich weiß, was das gekostet hat, ich habe es selbst einmal bezahlt. Ihr Platz ist reserviert. Kommen Sie, wenn Sie so weit sind. Und grüßen Sie niemanden von mir, das wäre jetzt geschmacklos.", "do": ["set:angebot_ja", "set:angebot_da", "geld:200"], "a": [{"t": "(Das Funkgerät ausschalten.)", "zu": ""}]}},
"anselm": {
	"alex": {"t": "Ich habe drei Funkgeräte repariert. Ein Kind hat mir einen Keks geschenkt. Ich habe ihn noch nicht gegessen, ich weiß nicht, ob ich darf.", "a": [
		{"t": "Iss den Keks, Anselm.", "zu": "keks"}, {"t": "Wo sind die anderen gelandet?", "zu": "orte"}, {"t": "Bis später.", "zu": ""}]},
	"keks": {"t": "(Er isst ihn, in sehr kleinen Stücken.) Zimt. Ich hatte vergessen, dass man für so etwas auch hätte herfliegen können.", "a": [{"t": "(Gehen.)", "zu": ""}]},
	"orte": {"t": "Elf Stationen, elf Sender. Jede Kapsel hat sich den nächsten gesucht. Meine war für Paris eingestellt, sie ist leer dort heruntergekommen. Darin liegt noch mein Handbuch. Falls dir jemand nicht glaubt, dass ich es war: Es steht alles darin, mit Datum. Ich bin ein sehr ordentlicher Verräter.", "do": ["set:weiss_paris", "xp:40"], "a": [{"t": "Ich sehe es mir an.", "zu": ""}]}}}

# --- Ablauf --------------------------------------------------------------------------------
## Zwei Pruefungen bestanden, oder schon auf dem Teufelsberg: Dann hat man genug Berliner Luft geatmet
static func steckt_an(ort: String) -> bool: return Spiel.kapitel == 1 and not Spiel.f("angesteckt") and (Akt2.zahl() >= 2 or ort == "teufelsberg") and not Spiel.f("nacht_an")
static func ada_wartet() -> bool: return Spiel.f("angesteckt") and not Spiel.f("ada_brief")

static func tu(h: Node, was: String) -> void:
	match was:
		"oben":
			if Spiel.f("ab2_vorbei"): return
			await h._zu(.8); await h._braucht("see"); Spiel.see = "abholer"; Spiel.tote.erase("see"); Spiel.leichen.erase("see"); for k in Reise.TRUHE: Spiel.kisten["see/" + k] = true
			h.reise_an("see"); await h.get_tree().create_timer(1.4).timeout
			var k: Karte = h.karte; if k == null or k.ort != "see": return
			var zwei: bool = Spiel.f("lore_tot"); var f := Bosse.stelle(k, "abholer_zwei" if zwei else "abholer", k.strippe.zelle + Vector2i(4, -5)); f.blicke(k.strippe.zelle); k.strippe.blicke(f.zelle); Ton.fx("sonar", -4)
			if Spiel.f("anselm_mit"): Bosse.stelle(k, "anselm", k.strippe.zelle + Vector2i(-1, 1))
			var d := Dialogfenster.new(); d.haupt = h; d.anfang = "zwei" if zwei else "erst"; d.setup("oben2", null); h.oeffne(d); d.vorbei.connect(func(): h.schliesse(); h._erledige())
		"heimkehr":
			Spiel.see = ""; await h._zu(1.0); await h._braucht("alex"); h.reise_an("alex", h.karte.marken.get("krause", Vector2i(-1, -1)) if h.karte.ort == "alex" else Vector2i(-1, -1)); h.springe("krause"); await h.get_tree().create_timer(1.2).timeout
			await Akt2._knoten(h, "heimkehr", "allein" if Spiel.f("krause_tot") else "erst")
		"angebot":
			if h.karte.ort == "see": await _heim(h)
			if not Spiel.f("angebot_da"): await h.get_tree().create_timer(1.0).timeout; await Akt2._knoten(h, "angebot", "erst")
		"geholt":
			Spiel.wirke(["set:ab2_vorbei", "set:ab2_geholt"]); await h._zu(1.0); h._auf(1.0); await Akt2._knoten(h, "angebot", "geholt"); await _heim(h)

static func _heim(h: Node) -> void:
	Spiel.see = ""; await h._zu(.8); Spiel.hp = maxi(Spiel.hp, Spiel.max_hp() / 2); h.reise_an("quadriga"); h.fahre(); h._auf(.6)

static func nach_kampf(h: Node, sieg: bool) -> void:
	if not sieg: await h.get_tree().create_timer(1.4).timeout; h.karte.strippe.steh_auf() if h.karte.strippe.tot else null; await tu(h, "geholt"); return
	Spiel.wirke(["xp:260", "gib:zelle:4", "gib:schaltung:3"]); await Akt2._knoten(h, "oben2", "knie")
