extends RefCounted
## Dubai: Bitte nicht stören
const STADT := {"nr": 6, "n": "Dubai", "u": "Hotel mit Meerblick, in alle Richtungen", "lage": Vector2(55.3, 25.2), "musik": "dubai", "sonne": Color(1.06, .99, .92), "schatten": Color(.84, .76, .74), "leute": "Dubai"}
const KIRA := "Ein Pool. Die haben das ganze Meer und bauen einen Pool. Halt mal meine Harpune."
const FIGUREN := {
	"karim": {"n": "Karim-7", "u": "Concierge, seit 48 Jahren im Dienst", "wer": true, "bild": "karim_0", "por": "karim", "grp": "hotel", "feind": ["hotel_feind"], "mut": 999, "hp": 60, "ap": 7, "s": [5, 10], "wap": 3, "rw": 1, "fert": 60, "aus": 4, "rs": 4, "flink": 4, "xp": 130, "blech": true, "hack": 1, "ton": "blech", "beute": [["schrott", 3, 1], ["rechnung", 1, 1]]},
	"noura": {"n": "Noura Al Mansoori", "u": "Spricht für die Leute draußen", "wer": true, "bild": "noura_2", "por": "noura", "grp": "dubai", "mut": 75, "hp": 50, "ap": 8, "waffe": "haken", "s": [7, 13], "wap": 3, "rw": 2, "fert": 64, "aus": 8, "rs": 1, "flink": 6, "xp": 55, "ton": "blitz", "beute": [["haken", 1, 1], ["wasser", 1, 1]]},
	"durst": {"n": "Wartender", "u": "Dubai, vor der Tür", "bild": "durst_0", "por": "durst", "grp": "dubai", "bummelt": true, "mut": 40, "hp": 32, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["fisch", 1, .5]]},
	"pagenbot": {"n": "Pagenbot", "u": "Hotelsicherheit", "bild": "pagenbot_2", "por": "pagenbot", "grp": "hotel", "feind": ["hotel_feind"], "still": ["bots_aus"], "mut": 999, "hp": 48, "ap": 7, "waffe": "haken", "s": [8, 13], "wap": 3, "rw": 2, "fert": 62, "aus": 2, "rs": 4, "flink": 4, "xp": 90, "ton": "blitz", "blech": true, "hack": 2, "beute": [["schrott", 2, .8]]},
}
const BESETZUNG := {"p1": "karim", "p2": "noura", "g1": "durst", "p3": "durst", "p4": "durst", "g2": "pagenbot", "g3": "pagenbot", "p5": "pagenbot"}
const DINGE := {"kapseln": "Schlafkapseln", "ventil": "Hauptventil", "pool": "Der Pool"}
const DIALOGDINGE := {"kapseln": "du_kapseln", "ventil": "du_ventil"}
const WICHTIG := {"kapseln": ["quest:dubai:1", "!kapseln_gelesen", "!dubai_zugang"], "ventil": ["quest:dubai:1", "!dubai_zugang"]}
const HINWEISE := {"pool": "Zwölftausend Liter Trinkwasser, beheizt. Am Rand liegt ein gefaltetes Handtuch. Es liegt da seit 2049."}
const SPRUECHE := {
	"durst": ["»Zwei Becher am Tag. Ich trinke den zweiten immer schon nach dem ersten.«", "»Der Roboter hat gefragt, ob ich reserviert habe. Ich bin hier geboren.«", "»Da drüben ist ein ganzes Becken. Zum Schwimmen! Weißt du, wie viele Tees das sind?«"],
	"pagenbot": ["»DARF ICH IHR GEPÄCK NEHMEN? NEIN? DANN IHREN ABSTAND.«", "»DER POOL IST FÜR GÄSTE. DIE GÄSTE SCHLAFEN.«"]}
const KISTEN := {
	"dubai/kiste_a": {"n": "Gepäck von Zimmer 2207", "drin": [["mantel", 1], ["schrott", 1]]},
	"dubai/kiste_b": {"n": "Schwimmendes Gepäck", "drin": [["tran", 1], ["bolzen", 8]]},
	"dubai/kiste_c": {"n": "Koffer mit Zahlenschloss", "schloss": 55, "drin": [["pistole2", 1], ["leucht", 8]], "geld": 90}}
const LADEN := {"noura": [["tang", 8], ["tran", 3], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["harpune2", 1], ["beil2", 1]]}
const STATION := {"zu": "Auf dem Pult liegt ein Schild an einer goldenen Schnur: BITTE NICHT STÖREN. Das Display fragt nach einer Zimmernummer.", "frei": [["dubai_zugang"], ["karim_tot"]]}
const QUEST := ["Bitte nicht stören", {
	1: "Im Hotel schlafen seit 2049 vierzig reiche Gäste in Kapseln. Roboter-Concierge Karim-7 bewacht für sie Station 6 und alles Trinkwasser. Draußen vor der Tür bekommt Nouras Gruppe zwei Becher am Tag. Die Kapseln selbst hat lange niemand mehr angesehen.",
	2: "Karim-7 hat das Pult freigegeben. Dort entscheidest du über den Himmel von Dubai.",
	9: "Station 6 ist entschieden."}]
const SIEG := {"hotel": ["set:dubai_zugang", "set:dubai_wasser", "quest:dubai:2", "xp:120"]}
const START := {
	"karim": [[["dubai_zugang"], "danach"], [["karim_getroffen"], "wieder"]],
	"noura": [[["dubai_zugang", "!dubai_bereit"], "frei"], [["dubai_bereit"], "danach"], [["noura_getroffen"], "wieder"]],
	"du_ventil": [[["dubai_wasser"], "offen"]],
	"du_kapseln": [[["dubai_zugang"], "danach"]]}
const D := {
"karim": {
	"erst": {"t": "WILLKOMMEN IN UNSEREM HAUS. ICH BIN KARIM, DER SIEBTE. HATTEN SIE EINE ANGENEHME ANREISE? BITTE SPRECHEN SIE LEISE, DIE HERRSCHAFTEN RUHEN.", "do": ["set:karim_getroffen", "quest:dubai:1"], "a": [
		{"t": "Ich muss an Station 6.", "zu": "station"},
		{"t": "Wer ruht hier?", "zu": "gaeste"},
		{"t": "Sehr angenehm. Bis später.", "zu": ""}]},
	"gaeste": {"t": "VIERZIG GÄSTE. SIE HABEN VOR DEM EINSCHLAG EINGECHECKT, MIT WECKRUF BEI SCHÖNEM WETTER. ICH SEHE JEDEN MORGEN NACH DRAUSSEN. BISHER KEIN SCHÖNES WETTER.", "a": [
		{"t": "Ich könnte für schönes Wetter sorgen.", "probe": ["reden", 62], "zu": "wetter", "nein": "nein"},
		{"t": "Ich muss an Station 6.", "zu": "station"}, {"t": "Verstehe.", "zu": ""}]},
	"station": {"t": "DIE STATION IST IM ZIMMERPREIS INBEGRIFFEN UND NUR FÜR GÄSTE. SIE SORGT FÜR GEDÄMPFTES LICHT. DIE HERRSCHAFTEN SIND EMPFINDLICH.", "a": [
		{"t": "Haben Sie in letzter Zeit nach Ihren Gästen gesehen?", "wenn": ["kapseln_gelesen"], "zu": "wahrheit"},
		{"t": "Ich möchte ein Zimmer. (200 Watt)", "wenn": ["geld:200"], "zu": "zimmer"},
		{"t": "Geh beiseite, Blechdose. (Kampf)", "zu": "", "do": ["kampf:hotel"]},
		{"t": "Ich komme wieder.", "zu": ""}]},
	"nein": {"t": "DAS SAGEN VIELE. ICH HABE SCHON SEHR HÖFLICHE BESCHWERDEN GESCHRIEBEN. AN DEN HIMMEL.", "a": [{"t": "Und?", "zu": ""}]},
	"wetter": {"t": "SCHÖNES WETTER. DAS WÄRE EIN WECKRUF. ICH HÄTTE DANN VIERZIG FRÜHSTÜCKE ZU MACHEN. ICH WÜRDE DAS SEHR GERN TUN. BITTE, DAS PULT.", "do": ["set:dubai_zugang", "quest:dubai:2", "xp:240"], "a": [{"t": "Danke, Karim.", "zu": ""}]},
	"zimmer": {"t": "ZIMMER 2207 IST FREI. DER GAST HAT SEIN GEPÄCK NIE ABGEHOLT. WILLKOMMEN. ALS GAST DÜRFEN SIE SELBSTVERSTÄNDLICH DAS LICHT REGELN. FRÜHSTÜCK GIBT ES BEI SCHÖNEM WETTER.", "do": ["geld:-200", "heile", "set:dubai_zugang", "quest:dubai:2", "xp:180"], "a": [{"t": "Besten Dank.", "zu": ""}]},
	"wahrheit": {"t": "NATÜRLICH. JEDEN MORGEN. ICH SAGE GUTEN MORGEN, UND SIE … SIE ANTWORTEN NICHT. DAS IST BEI SCHLAFENDEN ÜBLICH.", "a": [
		{"t": "Karim. Die Kapseln sind seit dreißig Jahren ohne Strom. Es tut mir leid.", "zu": "trauer"},
		{"t": "Lass dir Zeit. Setz dich.", "zu": "trauer"}]},
	"trauer": {"t": "ICH WUSSTE ES. ICH GLAUBE, ICH WUSSTE ES. ICH HABE DIE ANZEIGE JEDEN TAG GEPUTZT, DAMIT ICH NICHT LESEN MUSS, WAS DARAUF STEHT. WAS TUT EIN HOTEL, WENN NIEMAND MEHR DA IST?", "a": [
		{"t": "Es macht die Tür auf. Draußen warten Gäste.", "zu": "auf"}]},
	"auf": {"t": "GÄSTE. DRAUSSEN. OHNE RESERVIERUNG. ICH HABE ZWEIHUNDERT BETTEN UND EINEN POOL VOLLER TRINKWASSER. ICH MUSS HANDTÜCHER HOLEN. BITTE ENTSCHULDIGEN SIE MICH. DAS PULT IST OFFEN. ALLES IST OFFEN.", "do": ["set:dubai_zugang", "set:dubai_bereit", "set:dubai_wasser", "set:bots_aus", "quest:dubai:2", "xp:290", "gib:tran:3"], "a": [{"t": "Du bist ein guter Gastgeber, Karim.", "zu": ""}]},
	"wieder": {"t": "SCHÖN, DASS SIE UNS WIEDER BEEHREN.", "a": [
		{"t": "Ich muss an Station 6.", "zu": "station"},
		{"t": "Wer ruht hier?", "zu": "gaeste"},
		{"t": "Ich sehe mich nur um.", "zu": ""}]},
	"danach": {"t": "ICH HOFFE, SIE SIND ZUFRIEDEN. BITTE BEWERTEN SIE UNS. NICHT SOFORT. WENN DAS WETTER SCHÖN IST.", "a": [{"t": "Fünf Sterne.", "zu": ""}]}},
"noura": {
	"erst": {"t": "Falls du reservieren willst, hinten anstellen. Wir warten seit achtundvierzig Jahren. Al Mansoori. Da drin gibt es zweihundert leere Betten und einen Pool, und hier draußen gibt es zwei Becher am Tag.", "do": ["set:noura_getroffen", "quest:dubai:1"], "a": [
		{"t": "Für wen ist das ganze Wasser?", "zu": "wasser"},
		{"t": "Kann man das Ventil nicht einfach aufdrehen?", "zu": "ventil"},
		{"t": "Ich rede mit dem Roboter.", "zu": ""}]},
	"wasser": {"t": "Für vierzig Schlafende in Glasröhren. Keiner von uns hat sie je aus der Nähe gesehen, der Roboter lässt niemanden heran. Manchmal frage ich mich, ob er es selbst je getan hat.", "a": [{"t": "Kann man das Ventil nicht aufdrehen?", "zu": "ventil"}, {"t": "Ich sehe sie mir an.", "zu": ""}]},
	"ventil": {"t": "Doch, wenn man weiß, wie. Dann kommen allerdings die Pagen. Die fragen erst nach dem Gepäck und dann nach deinen Armen.", "a": [{"t": "Mal sehen.", "zu": ""}]},
	"wieder": {"t": "Und? Gibt es Zimmer?", "a": [
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:noura"]},
		{"t": "Kannst du mich verbinden?", "zu": "flick"},
		{"t": "Für wen ist das ganze Wasser?", "zu": "wasser"},
		{"t": "Noch nicht.", "zu": ""}]},
	"flick": {"t": "Mit trockenen Händen und schlechten Binden, aber ja.", "do": ["heile"], "a": [{"t": "Danke.", "zu": ""}]},
	"frei": {"t": "Die Tür steht offen. Ich traue mich noch nicht hinein. Blöd, oder?", "a": [
		{"t": "Geht hinein, alle. Vielleicht kommt Sturm, und dann viel Sonne.", "zu": "warnung"},
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:noura"]}, {"t": "Gar nicht blöd.", "zu": ""}]},
	"warnung": {"t": "Zweihundert Betten. Dicke Wände. Und Sonnenschirme, tausend Stück, original verpackt. Ich glaube, dieses Hotel hat die ganze Zeit auf uns gewartet.", "do": ["set:dubai_bereit", "xp:80"], "a": [{"t": "Guten Aufenthalt.", "zu": ""}]},
	"danach": {"t": "Zimmer 2207 hat eine Badewanne. Ich habe eine Stunde daneben gesessen und nur zugehört, wie sie vollläuft.", "a": [
		{"t": "Hast du etwas zu verkaufen?", "zu": "", "do": ["laden:noura"]}, {"t": "Schön.", "zu": ""}]}},
"du_kapseln": {
	"erst": {"t": "Vier Glasröhren in der vordersten Reihe, dahinter weitere. Die Anzeigen sind auf Hochglanz poliert. Man müsste nur hinsehen.", "a": [
		{"t": "Genau hinsehen.", "zu": "lesen"}, {"t": "Weitergehen.", "zu": ""}]},
	"lesen": {"t": "KAPSEL 1: 0 W. KAPSEL 2: 0 W. Alle vierzig. Letzter Stromeingang vor dreißig Jahren. Hinter dem Glas liegt nur noch Staub in sehr guten Pyjamas.", "do": ["set:kapseln_gelesen", "quest:dubai:1", "xp:60"], "a": [{"t": "Karim muss das erfahren.", "zu": ""}]},
	"danach": {"t": "Auf jeder Kapsel liegt jetzt eine kleine Papierblume.", "a": [{"t": "Weitergehen.", "zu": ""}]}},
"du_ventil": {
	"erst": {"t": "Der Kessel der Entsalzung. Ein rotes Handrad, ein Schloss aus Software. Dahinter rauscht genug Wasser für eine Stadt.", "a": [
		{"t": "Die Pagenbots vorher abschalten.", "wenn": ["!bots_aus"], "probe": ["hacken", 58], "zu": "bots", "nein": "nein"},
		{"t": "Das Rad aufdrehen.", "probe": ["mechanik", 48], "zu": "auf", "nein": "nein"},
		{"t": "Lieber nicht.", "zu": ""}]},
	"nein": {"t": "Der Kessel piept vorwurfsvoll.", "a": [{"t": "Loslassen.", "zu": ""}]},
	"bots": {"t": "Drei rote Augenpaare gehen aus. Eine Durchsage bittet um Entschuldigung für die Unannehmlichkeiten.", "do": ["set:bots_aus", "xp:100"], "a": [{"t": "Und jetzt das Rad.", "zu": "erst"}, {"t": "Das reicht erst einmal.", "zu": ""}]},
	"auf": {"t": "Das Rad gibt nach. Draußen vor der Tür schreit jemand, dann schreien alle, und es klingt nach dem Gegenteil von Angst. Hinter dir surren Räder.", "do": ["set:dubai_wasser", "xp:140"], "a": [
		{"t": "Umdrehen.", "wenn": ["!bots_aus"], "zu": "", "do": ["kampf:hotel"]},
		{"t": "Umdrehen.", "wenn": ["bots_aus"], "zu": "karim"}]},
	"karim": {"t": "Es ist nur Karim. Er sieht dem Wasser nach und sagt lange nichts. Dann geht er zum Pult und nimmt das Schild ab.", "do": ["set:dubai_zugang", "quest:dubai:2", "xp:100"], "a": [{"t": "Danke, Karim.", "zu": ""}]},
	"offen": {"t": "Wasser läuft in Eimer, Töpfe und einen Zylinder. Niemand drängelt.", "a": [{"t": "Weitergehen.", "zu": ""}]}}}
const SCHLUSS := {
	"bereit": "In Dubai klingelt um sieben Uhr der Weckruf. Karim-7 steht am Fenster, sieht das schöne Wetter und macht zweihundert Frühstücke. Es ist der beste Tag seines Lebens, und es kommen noch viele.",
	"offen": "In Dubai trifft die Sonne auf blanken Stahl und auf Leute, die vor einer verschlossenen Tür standen. Karim-7 schreibt eine sehr höfliche Entschuldigung und weiß nicht, an wen.",
	"zu": "In Dubai bleibt das Licht gedämpft. Karim-7 sieht jeden Morgen nach draußen. Bisher kein schönes Wetter."}
