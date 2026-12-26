extends RefCounted
## Tijuca: Der letzte Wald haelt den Hang, und der Bass schuettelt ihn
const FIGUREN := {
	"ivone": {"n": "Professora Ivone Prado", "u": "Hüterin des letzten Waldes", "wer": true, "bild": "ivone_0", "por": "ivone", "grp": "rio", "mut": 90, "hp": 38, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 54, "aus": 4, "rs": 0, "flink": 4, "xp": 20, "beute": [["tran", 1, 1]]},
	"caua": {"n": "Cauã Prado", "u": "Köhler, Lichttechniker, Enkel", "wer": true, "bild": "caua_0", "por": "caua", "grp": "rio", "mut": 65, "hp": 52, "ap": 8, "waffe": "axt", "s": [8, 14], "wap": 4, "rw": 1, "fert": 60, "aus": 8, "rs": 1, "flink": 6, "xp": 40, "ton": "blech", "beute": [["axt", 1, 1]]},
	"waldleute": {"n": "Holzträgerin", "u": "Oben friert man zuerst", "bild": "taenzerin_0", "por": "taenzerin", "grp": "rio", "bummelt": true, "mut": 38, "hp": 34, "ap": 8, "s": [3, 7], "wap": 3, "rw": 1, "fert": 52, "aus": 10, "rs": 0, "flink": 7, "xp": 15, "beute": [["wasser", 1, .5]]},
}
const DINGE := {"zum_wald": "In den Wald von Tijuca"}
const VIERTEL := {"rio_wald": {"n": "Tijuca", "u": "Elf Bäume, hundert Pilze, ein Hang", "musik": "rio", "sonne": Color(.96, 1.03, .96), "schatten": Color(.70, .82, .76),
	"BESETZUNG": {"p1": "ivone", "p2": "caua", "p3": "waldleute", "p5": "waldleute", "p6": "waldleute", "g1": "waldleute", "g4": "waldleute"},
	"DINGE": {"pegel": "Hangpegel", "setzlinge": "Setzlinge unter UV-Licht", "meiler": "Kohlenmeiler", "seile": "Seilwinde", "zum_haupt": "Zur Seilbahn"}}}
const DIALOGDINGE := {"pegel": "ri_pegel", "setzlinge": "ri_setzlinge", "meiler": "ri_meiler", "seile": "ri_seile"}
const WICHTIG := {"pegel": ["quest:ri_hang:1"], "seile": ["quest:ri_hang:1", "!hang_seile"], "setzlinge": ["hat:samen:1", "!samen_rio"]}
const HINWEISE := {}
const SPRUECHE := {
	"waldleute": [[["wald_haelt"], "»Drei Uhr nachts, und es ist still. Man hört die Bäume. Die knarren im Takt, ich schwöre es.«"], [["wald_rutsch"], "»Gestern stand da noch ein Hang. Da wohnte mein Bruder drunter. Er wohnt jetzt bei mir. Er redet nicht.«"], "»Kohle für elf Familien. Ein Baum hält zwei Wochen. Rechne es nicht aus, ich habe es ausgerechnet.«", "»Die Pilze leuchten heller, wenn unten der Bass geht. Die Professora sagt, das ist Stress.«", "»Mein Zahnputzbecher wandert nachts übers Regal. Immer zum Beat.«"],
	"taenzerin": [[["!ivone_getroffen"], "»Oben in der Tijuca gibt es noch Bäume. Elf! Durch das grüne Tor, und nicht auf den Farn treten.«"], [["hang_bass"], "»Ab Mitternacht tanzen wir jetzt barfuß und ohne Bass. Man spürt sein eigenes Herz. Erst peinlich, dann fantastisch.«"], [["wald_rutsch"], "»Wir haben getanzt, als der Hang kam. Es hat sich angefühlt wie ein besonders guter Drop.«"]]}
const KISTEN := {
	"rio_wald/kiste_a": {"n": "Botanisiertrommel", "drin": [["buch_ri", 1], ["wasser", 2]]},
	"rio_wald/kiste_b": {"n": "Kiste der Forstverwaltung", "schloss": 50, "drin": [["beil2", 1]], "geld": 40},
	"rio_wald/kiste_c": {"n": "Alter Rucksack", "drin": [["tran", 1], ["bolzen", 8]]}}
const NEBEN := {"ri_hang": ["Elf Bäume", {
	1: "Über Rio stehen die letzten elf Bäume der Tijuca. Ihre Wurzeln halten einen Hang, unter dem eine halbe Favela schläft. Der Hang rutscht, jede Nacht ein bisschen. Schuld sind drei Dinge: Onças Bass schüttelt ihn, Cauã schlägt Holz, weil oben alle frieren, und es hält ihn nichts außer Wurzeln. Mindestens zwei davon müssten sich ändern, dann hält er. Der Pegel zeigt, wie es steht.",
	9: "Der Hang über Rio hat sich entschieden."}]}
const NEBEN_PERSON := {"ri_hang": "ivone"}
const TATEN := {
	"ri_wald": {"t": "Über Rio stehen noch elf Bäume, und der Hang darunter schläft.", "s": "»Onça hat den Bass leiser gedreht. ONÇA. Für BÄUME. Ich muss mich setzen.«", "w": 8},
	"ri_rutsch": {"t": "In Rio ist ein Hang abgerutscht. Die meisten waren draußen, weil du geschrien hast.", "s": "»Der Hang ist runter, hast du gehört? Man sagt, eine Fremde ist von Tür zu Tür gerannt. Warst du das?«", "w": 1},
	"ri_still": {"t": "In Rio ist nachts ein Hang gekommen. Du hattest den Pegel gelesen.", "s": "»Er ging über drei Straßen. Mitten im Lied. Ich höre seitdem keine Musik.«", "w": -10}}
const MEINUNG := {
	"ri_wald": {"kira": [2, "Elf Stück. Ich habe jeden angefasst. Ist jetzt so ein Ding von mir."], "zehn": [2, "EIN BAUM STEHT SEIT ZWEIHUNDERT JAHREN. ICH HABE IHM VON MIR ERZÄHLT."], "pip": [1, "Ein Wald! Mit Moos! Ich habe mich hingelegt und wurde für einen Pilz gehalten."]},
	"ri_rutsch": {"kira": [1, "Du hast an jede Tür gehämmert. Ich habe die Kinder gezählt. Alle."], "zehn": [0, "DIE BÄUME SIND MITGEGANGEN. SIE HABEN BIS ZULETZT FESTGEHALTEN."]},
	"ri_still": {"kira": [-5, "Du hast es gewusst und bist tanzen gegangen."], "zehn": [-5, "DER PEGEL HAT DIE GANZE NACHT GEPIEPT."], "pip": [-4, "Ich mach heute keinen Witz."]}}
const NACHKLANG := [
	[["wald_haelt", "samen_rio"], "In der Tijuca wächst neuerdings Weizen zwischen den Pilzen. Ivone behauptet, sie habe ihn nicht bestellt, und gießt ihn zuerst."],
	[["wald_haelt"], "In der Tijuca stehen elf Bäume und ein zwölfter, kniehoch. Cauã hat einen Zaun darum gebaut und ein Schild: »Oma, nicht reden, gießen.«"],
	[["wald_rutsch"], "Über Rio ist jetzt eine helle Stelle im Berg. Ivone sitzt oft davor. Sie sagt, da wächst etwas. Man sieht noch nichts."],
	[["wald_still"], "Unter dem Hang in Rio hat Onça die Boxen aufgestellt, mit dem Gesicht zum Berg. Sie sind nicht angeschlossen."]]
const START := {
	"ivone": [[["wald_haelt"], "froh"], [["wald_fertig"], "danach"], [["ivone_getroffen"], "wieder"]],
	"caua": [[["wald_haelt"], "froh"], [["wald_fertig"], "danach"], [["caua_getroffen"], "wieder"]],
	"ri_pegel": [[["wald_fertig"], "danach"]],
	"ri_seile": [[["hang_seile"], "danach"]],
	"ri_meiler": [[["hang_holz"], "danach"]],
	"ri_setzlinge": [[["samen_rio"], "danach"]]}
const FRAGEN := {
	"onca": {"an": {
		"wieder": [{"t": "Dein Bass reißt den Hang über der Stadt herunter.", "wenn": ["quest:ri_hang:1", "!hang_bass"], "zu": "hang"}],
		"danach": [{"t": "Dein Bass reißt den Hang über der Stadt herunter.", "wenn": ["quest:ri_hang:1", "!hang_bass"], "zu": "hang"}]},
		"neu": {
			"hang": {"t": "Mein Bass macht gar nichts. Mein Bass macht glücklich. Wer sagt das? Die alte Prado? Die hat schon 2040 die Polizei gerufen, da war ich gar nicht geboren.", "a": [
				{"t": "Komm mit hoch und leg die Hand auf den Hang. Zum Takt.", "zu": "hang_hoch"},
				{"t": "Ab Mitternacht nur noch die Höhen. Das wird die erste stille Party der Welt.", "probe": ["reden", 54], "zu": "hang_ja", "nein": "hang_nein"},
				{"t": "Dreh die Boxen um, zum Meer. Dann bekommt Afrika endlich seinen Bass.", "probe": ["mechanik", 50], "zu": "hang_afrika", "nein": "hang_nein"},
				{"t": "Vergiss es.", "zu": ""}]},
			"hang_nein": {"t": "Leiser. Du kommst in mein Haus und sagst das Wort leiser.", "a": [{"t": "Verzeihung.", "zu": ""}]},
			"hang_hoch": {"t": "Sie geht tatsächlich mit. Oben legt sie die Hand auf den Fels, unten läuft ihr eigener Beat. Nach acht Takten nimmt sie die Hand weg und sieht sie an. »Der zittert«, sagt sie. »Der zittert ja im TAKT.« Sie sagt lange nichts. »Unter dem wohnt meine Schwester.«", "a": [
				{"t": "Zwischen Mitternacht und Morgen. Mehr braucht er nicht.", "zu": "hang_ja"}]},
			"hang_ja": {"t": "Mitternacht bis sechs. Nur Höhen, nur Trommeln, barfuß. RIO! NEUE REGEL! WIR FLÜSTERN DEN BERG IN DEN SCHLAF! … Wenn das jemand lächerlich findet, soll er herkommen und es mir ins Ohr sagen. Leise.", "do": ["set:hang_bass", "xp:130", "ruf:3"], "a": [{"t": "(Flüstern.)", "zu": ""}]},
			"hang_afrika": {"t": "UMDREHEN. Zum Meer. Dass ich da nicht selbst … Alle ans Kabel, die Dinger kommen auf die Mole! In Dakar fallen heute Nacht die Tassen aus dem Schrank! Und der Berg hat Ruhe, meinetwegen.", "do": ["set:hang_bass", "xp:140", "ruf:4"], "a": [{"t": "Afrika sagt danke.", "zu": ""}]}}},
	"luana": {"an": {
		"wieder": [{"t": "Hast du ein Seil übrig, das einen Berg hält?", "wenn": ["quest:ri_hang:1", "!luana_seil", "!hang_seile"], "zu": "seil"}],
		"frei": [{"t": "Hast du ein Seil übrig, das einen Berg hält?", "wenn": ["quest:ri_hang:1", "!luana_seil", "!hang_seile"], "zu": "seil"}],
		"danach": [{"t": "Hast du ein Seil übrig, das einen Berg hält?", "wenn": ["quest:ri_hang:1", "!luana_seil", "!hang_seile"], "zu": "seil"}]},
		"neu": {"seil": {"t": "Vierhundert Meter Tragseil, zweite Wahl, erste Liebe. Das hat dreißig Jahre lang Touristen gehalten, da schafft es auch Felsen. Ich komme heute Abend hoch und spanne es mit dir. Du drehst, ich schimpfe.", "do": ["set:luana_seil", "xp:50"], "a": [{"t": "So machen wir es.", "zu": ""}]}}}}
const D := {
"ivone": {
	"erst": {"t": "Stehen bleiben. Du trittst auf einen Farn, der älter ist als das Internet. Prado. Professora, falls das noch etwas heißt. Das hier sind die letzten elf. Zweiunddreißig Quadratkilometer Regenwald, und übrig sind elf Bäume und ich.", "do": ["set:ivone_getroffen", "quest:ri_hang:1"], "a": [
		{"t": "Was ist mit dem Hang?", "zu": "hang"},
		{"t": "Wovon leben die Bäume?", "zu": "leben"},
		{"t": "(Vom Farn steigen.)", "zu": ""}]},
	"leben": {"t": "Von den Pilzen. Die geben ihnen, was sonst die Sonne gäbe. Seit vierzig Jahren, auf Kredit. Kein Mensch hat ihnen das beigebracht. Ich habe drei Aufsätze darüber geschrieben, und es ist keiner mehr da, der sie ablehnen könnte.", "a": [{"t": "Und der Hang?", "zu": "hang"}, {"t": "Ich lehne sie nicht ab.", "zu": ""}]},
	"hang": {"t": "Der rutscht. Elf Millimeter pro Nacht, seit dem Karneval. Darunter wohnen vierhundert Leute, die mich für eine Hexe halten. Drei Gründe: Der Krach da unten schüttelt ihn. Mein Enkel fällt mir das Holz weg. Und außer Wurzeln hält ihn nichts.", "a": [
		{"t": "Dein Enkel?", "zu": "enkel"},
		{"t": "Was würde reichen?", "zu": "reichen"},
		{"t": "Ich sehe es mir an.", "zu": ""}]},
	"reichen": {"t": "Zwei von dreien. Ruhe in der Nacht, kein Schlag mehr mit der Axt, oder etwas, das hält, während die Wurzeln sich erholen. Schau auf den Pegel, der lügt nicht. Ich habe es ihnen allen gesagt. Ich habe Zettel geschrieben. Mit Fußnoten.", "a": [{"t": "Vielleicht lag es an den Fußnoten.", "zu": "fuss"}, {"t": "Zwei von dreien.", "zu": ""}]},
	"fuss": {"t": "Ohne Quellen glaubt einem doch keiner!", "a": [{"t": "Natürlich.", "zu": ""}]},
	"enkel": {"t": "Cauã. Er hat hier laufen gelernt, zwischen dem dritten und dem vierten. Jetzt macht er Kohle daraus. Er sagt, oben am Hang erfrieren sie sonst. Ich sage, ohne Hang gibt es kein Oben. Seitdem reden wir über das Wetter. Das Wetter ist immer gleich, du kannst dir denken, wie die Gespräche sind.", "a": [
		{"t": "Kann man anders heizen als mit Holz?", "zu": "heizen"}, {"t": "Ich rede mit ihm.", "zu": ""}]},
	"heizen": {"t": "Natürlich. Ein Haufen Laub mit dem richtigen Pilz darin hat sechzig Grad, monatelang. Man legt ein Rohr hindurch, fertig. Habe ich ihm das gesagt? Ich habe es geschrieben. In Fußnote siebzehn.", "do": ["set:ivone_rezept", "xp:50"], "a": [{"t": "Ich lese ihm Fußnote siebzehn vor.", "zu": ""}]},
	"wieder": {"t": "Links am Farn vorbei. Dein anderes Links.", "a": [
		{"t": "Was würde den Hang halten?", "wenn": ["quest:ri_hang:1"], "zu": "reichen"},
		{"t": "Kann man anders heizen als mit Holz?", "wenn": ["!ivone_rezept"], "zu": "heizen"},
		{"t": "Hast du etwas gegen Wunden? (heilt vollständig)", "zu": "ruhe"},
		{"t": "(Links vorbei.)", "zu": ""}]},
	"ruhe": {"t": "Leg dich ins Moos und halt den Pilz da nicht für ein Kissen. In drei Stunden bist du wie neu und leuchtest ein bisschen.", "do": ["ruhe"], "a": [{"t": "Danke, Professora.", "zu": ""}]},
	"froh": {"t": "Null Millimeter. Seit elf Nächten. Und weißt du, was der Junge gemacht hat? Er hat gefragt, wie die Bäume heißen. Alle elf. Er hat es sich AUFGESCHRIEBEN.", "a": [
		{"t": "Mit Fußnoten?", "zu": "froh2"},
		{"t": "Hast du etwas gegen Wunden? (heilt vollständig)", "zu": "ruhe"}]},
	"froh2": {"t": "Mit EINER. Ich habe geweint. Es war eine sehr gute Fußnote.", "a": [{"t": "Bis bald.", "zu": ""}]},
	"danach": {"t": "Vier stehen noch. Sie haben bis zuletzt festgehalten, man sieht es an den Wurzeln. Ich pflanze nach. Ich bin achtundsiebzig, ich habe Zeit.", "a": [
		{"t": "Hast du etwas gegen Wunden? (heilt vollständig)", "zu": "ruhe"}, {"t": "(Eine Weile mitgraben.)", "zu": ""}]}},
"caua": {
	"erst": {"t": "Falls du von meiner Großmutter kommst: Ich weiß. Falls nicht: Cauã. Tagsüber Kohle, nachts Licht für die Baile. Eins davon macht warm, das andere auch, irgendwie. Pass auf die Axt auf, die ist Familie.", "do": ["set:caua_getroffen", "quest:ri_hang:1"], "a": [
		{"t": "Du fällst die letzten Bäume von Rio.", "zu": "baeume"},
		{"t": "Für wen ist die Kohle?", "zu": "kohle"},
		{"t": "Ich passe auf.", "zu": ""}]},
	"kohle": {"t": "Elf Familien ganz oben. Bei denen zieht es durch die Wände, da hat es nachts vier Grad. Letzten Winter ist ein Baby nicht mehr warm geworden. Seitdem habe ich keine Lust mehr auf Fußnoten.", "a": [{"t": "Du fällst die letzten Bäume.", "zu": "baeume"}, {"t": "Das wusste ich nicht.", "zu": ""}]},
	"baeume": {"t": "Ich weiß, wie sie heißen. Denkst du, ich weiß das nicht? Der da ist Seu Jorge, der hat eine Narbe von meinem Fahrrad. Gib mir etwas anderes, das brennt, und ich fasse nie wieder einen an.", "a": [
		{"t": "Laub, der richtige Pilz und ein Rohr. Sechzig Grad, monatelang. Fußnote siebzehn.", "wenn": ["ivone_rezept"], "zu": "rezept"},
		{"t": "Noch habe ich nichts.", "zu": ""}]},
	"rezept": {"t": "Sechzig … Moment. Ohne Feuer? Der Haufen heizt sich SELBST? Und das hat sie … in Fußnote siebzehn. Natürlich hat sie das. Sie hätte es mir auch einfach sagen können!", "a": [
		{"t": "Du hättest auch einfach lesen können.", "zu": "rezept2"}]},
	"rezept2": {"t": "… Ja. Gut. Das ist fair. Komm, hilf mir, den Meiler umzubauen. Das wird ein sehr, sehr warmer Komposthaufen. Und sag ihr nichts. Ich will es ihr selbst sagen. Mit Quellenangabe.", "do": ["set:hang_holz", "xp:140", "ruf:4"], "a": [{"t": "(Laub schaufeln.)", "zu": ""}]},
	"wieder": {"t": "Kommst du von ihr? Wie geht es ihr? Nein, sag nichts. Wie geht es ihr?", "a": [
		{"t": "Reden wir über die Bäume.", "wenn": ["!hang_holz"], "zu": "baeume"},
		{"t": "Sie redet über dich. Nicht nur übers Wetter.", "wenn": ["ivone_getroffen"], "zu": "redet"},
		{"t": "Gut.", "zu": ""}]},
	"redet": {"t": "Echt? Was? … Zwischen dem dritten und dem vierten? Das weiß sie noch? Ich bin da jeden Tag hingefallen.", "do": ["einmal:caua_redet:xp:30"], "a": [{"t": "Das weiß sie auch noch.", "zu": ""}]},
	"froh": {"t": "Zweiundsechzig Grad! Ich habe ein Rohr bis ganz nach oben gelegt. Die Kleine von Dona Rita hat gestern im Hemd geschlafen. Im HEMD! Und Oma hat meine Fußnote korrigiert.", "a": [{"t": "Ein Liebesbeweis.", "zu": ""}]},
	"danach": {"t": "Ich habe die Axt in den Schlamm geworfen. Ich weiß nicht, ob das jemandem hilft. Ich pflanze jetzt mit ihr. Wir reden immer noch über das Wetter. Aber anders.", "a": [{"t": "(Nicken.)", "zu": ""}]}},
"ri_pegel": {
	"erst": {"t": "Eine rot-weiße Stange im Fels, daneben ein Kasten, der piept. Durch den Hang läuft ein Riss, in dem es rot glimmt, wenn unten der Bass kommt. Auf der Skala fehlen noch zwei Fingerbreit bis zu einem Strich, neben den jemand »NEIN« geschrieben hat.", "do": ["quest:ri_hang:1"], "a": [
		{"t": "Prüfen, ob es reicht.", "wenn": ["viele:hang_:2"], "zu": "haelt"},
		{"t": "Es reicht nicht. Von Tür zu Tür gehen und alle herausholen.", "wenn": ["!viele:hang_:2"], "zu": "tuer"},
		{"t": "Er hält schon. Bisher hat er gehalten.", "wenn": ["!viele:hang_:2"], "zu": "egal"},
		{"t": "Noch einmal losgehen.", "zu": ""}]},
	"haelt": {"t": "Du setzt dich neben den Kasten und wartest. Unten geht die Musik aus, oder sie dreht sich weg, oder jemand schläft einfach. Piep. Pause. Längere Pause. Irgendwann merkst du, dass es seit einer Stunde nicht mehr gepiept hat. Über dir knarrt Seu Jorge, ganz entspannt, wie ein alter Mann, der sich im Bett umdreht.", "do": ["set:wald_haelt", "set:wald_fertig", "quest:ri_hang:9", "tat:ri_wald", "ruf:15", "xp:350", "zeit:8"], "a": [{"t": "(Bis zum Morgen sitzen bleiben.)", "zu": ""}]},
	"tuer": {"t": "Vierhundert Leute, elf Gassen, eine Stunde. Es wird laut. Manche schimpfen, einer holt erst seine Gitarre.", "a": [
		{"t": "Rennen und hämmern.", "zu": "tuer2"}, {"t": "Warten. Vielleicht finde ich noch etwas, das hält.", "zu": ""}]},
	"tuer2": {"t": "Um vier Uhr früh kommt er. Er kommt leise, das ist das Schlimmste. Ein Seufzen, dann ist da, wo elf Gassen waren, nur noch braune Erde, und sieben Bäume liegen darin wie umgefallene Säulen. Auf der Mole stehen vierhundert Leute in Decken. Einer hat eine Gitarre dabei. Er spielt nicht. Aber er hat sie dabei.", "do": ["set:wald_rutsch", "set:wald_fertig", "quest:ri_hang:9", "tat:ri_rutsch", "ruf:6", "xp:190", "zeit:8"], "a": [{"t": "(Zählen, ob alle da sind.)", "zu": ""}]},
	"egal": {"t": "Bisher. Das Wort hängt noch in der Luft, als der Kasten wieder piept.", "a": [
		{"t": "Gehen.", "zu": "egal2"}, {"t": "Nein. Moment.", "zu": "erst"}]},
	"egal2": {"t": "In der dritten Nacht hörst du es, mitten in einem Lied. Alle halten es für den Drop. Es ist kein Drop.", "do": ["set:wald_still", "set:wald_fertig", "quest:ri_hang:9", "tat:ri_still", "ruf:-14", "xp:40", "zeit:60"], "a": [{"t": "(Zu spät rennen.)", "zu": ""}]},
	"danach": {"t": "Der Kasten piept nicht mehr.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ri_seile": {
	"erst": {"t": "Eine Handwinde, vier Felsanker, ein Rest Seil. Jemand hat vor Jahren angefangen, den Hang festzubinden, und ist dann gestorben oder hat es sich anders überlegt.", "a": [
		{"t": "Mit Luanas Tragseil den Hang verspannen.", "wenn": ["luana_seil"], "zu": "spannen"},
		{"t": "Aus dem Rest und deinen eigenen Kabeln ein Netz knüpfen.", "probe": ["mechanik", 60], "zu": "netz", "nein": "nein"},
		{"t": "Mit bloßen Händen kurbeln, bis es hält.", "probe": ["kraft", 9], "zu": "spannen", "nein": "nein"},
		{"t": "Weitergehen.", "zu": ""}]},
	"nein": {"t": "Der erste Anker hält. Der zweite hält. Beim dritten hält nur noch dein Rücken. Du brauchst ein richtiges Seil.", "a": [{"t": "Die Seilbahn hatte doch eins.", "zu": ""}]},
	"netz": {"t": "Seile spannen. In Tiefhall kann das jedes Kind, nur nicht im Regen. Nach sechs Stunden liegt ein Netz über dem Fels, ein bisschen schief, mit einer Schleife am Rand, weil noch ein Ende übrig war.", "do": ["set:hang_seile", "xp:170"], "a": [{"t": "Am Netz zupfen. Es hält.", "zu": ""}]},
	"spannen": {"t": "Du drehst, jemand schimpft, das Seil singt immer höher, und dann, bei einem Ton, den man eher in den Zähnen hört, steht der Hang still. Nur für einen Moment. Aber er steht.", "do": ["set:hang_seile", "xp:130"], "a": [{"t": "Den Ton merken.", "zu": ""}]},
	"danach": {"t": "Das Seil ist straff. Ein Vogel sitzt darauf und benimmt sich, als wäre es für ihn.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"ri_meiler": {
	"erst": {"t": "Ein Hügel aus Erde, in dem es glüht. Es riecht nach Lagerfeuer und nach etwas, das zweihundert Jahre gebraucht hat.", "a": [{"t": "Die Hände kurz wärmen.", "zu": ""}]},
	"danach": {"t": "Der Hügel glüht nicht mehr. Er dampft. Wenn man die Hand auflegt, ist er warm wie ein schlafendes Tier. Ein Rohr führt den Berg hinauf.", "a": [{"t": "Die Hände lange wärmen.", "zu": ""}]}},
"ri_setzlinge": {
	"erst": {"t": "Unter violettem Licht stehen Setzlinge in Konservendosen. An jeder klebt ein Zettel mit einem lateinischen Namen und einem Datum, das noch weit weg ist.", "a": [
		{"t": "Das Tütchen aus Versailles aussäen.", "wenn": ["hat:samen:1", "!samen_kairo"], "zu": "samen1"},
		{"t": "Das Tütchen aus Versailles aussäen.", "wenn": ["hat:samen:1", "samen_kairo"], "zu": "samen2"},
		{"t": "Weitergehen.", "zu": ""}]},
	"samen1": {"t": "Ivone steht plötzlich neben dir und liest jedes Schild auf dem Tütchen zweimal. »Unbekannt, bitte abwarten«, liest sie. »Das ist unwissenschaftlich.« Dann nimmt sie die größte Dose, die sie hat.", "do": ["nimm:samen:1", "set:samen_rio", "quest:ps_samen:2", "xp:110", "ruf:6"], "a": [{"t": "(Angießen.)", "zu": ""}]},
	"samen2": {"t": "Ivone liest das Tütchen. »Und in Kairo keimt es schon? In SAND?« Sie ist sehr empört. Dann gießt sie, dreimal so viel wie nötig, und schreibt auf den Zettel: »Kairo nicht gewinnen lassen.«", "do": ["nimm:samen:1", "set:samen_rio", "quest:ps_samen:9", "tat:ps_samen", "xp:200", "ruf:6"], "a": [{"t": "Solange wird sich freuen.", "zu": ""}]},
	"danach": {"t": "In der größten Dose steht etwas Grünes. Es ist noch nicht zu erkennen, was es werden will. Es hat Zeit.", "a": [{"t": "Abwarten.", "zu": ""}]}}}
