extends RefCounted
## Tokio: Nummer zehn wartet
const STADT := {"nr": 10, "n": "Tokio", "u": "Eine Kreuzung, ein Lächeln und zu viele Automaten", "lage": Vector2(139.7, 35.7), "musik": "tokio", "sonne": Color(.99, .98, 1.05), "schatten": Color(.77, .75, .94), "leute": "Tokio"}
const KIRA := "Der Automat hat mich gelobt. Ich habe nichts gekauft. Ich gehe da noch mal hin."
const FIGUREN := {
	"haruto": {"n": "Haruto Kanda", "u": "Repariert, was noch grüßt", "wer": true, "bild": "haruto_0", "por": "haruto", "grp": "tokio", "mut": 65, "hp": 44, "ap": 8, "waffe": "messer", "s": [7, 12], "wap": 3, "rw": 1, "fert": 64, "aus": 10, "rs": 1, "flink": 6, "xp": 50, "ton": "treffer", "beute": [["klinge2", 1, .5], ["schrott", 2, 1]]},
	"zehn": {"n": "Nummer zehn", "u": "Wächter von Station 10", "wer": true, "bild": "zehn_0", "por": "zehn", "grp": "zehn", "feind": ["zehn_feind"], "mut": 999, "hp": 105, "ap": 8, "s": [11, 18], "wap": 4, "rw": 1, "fert": 70, "aus": 0, "rs": 6, "flink": 3, "xp": 260, "ton": "blech", "blech": true, "hack": 1, "beute": [["schrott", 4, 1], ["panzer3", 1, 1]]},
	"goro": {"n": "Goro", "u": "Suppe und Gerüchte", "wer": true, "bild": "goro_0", "por": "goro", "grp": "tokio", "mut": 60, "hp": 48, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["brot", 1, 1], ["tee", 1, 1]]},
	"emi": {"n": "Emi Fukuda", "u": "Kapsel 614, zählt alles", "wer": true, "bild": "emi_0", "por": "emi", "grp": "tokio", "mut": 25, "hp": 26, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 1, 1]]},
	"okabe": {"n": "Herr Okabe", "u": "Wohnraum in jeder Größe, solange sie klein ist", "wer": true, "bild": "okabe_0", "por": "okabe", "grp": "tokio", "mut": 40, "hp": 46, "ap": 7, "waffe": "pistole", "s": [8, 13], "wap": 4, "rw": 8, "fert": 60, "aus": 4, "rs": 2, "flink": 4, "xp": 60, "ton": "leucht", "beute": [["pistole", 1, 1], ["quittung", 1, 1], ["muenze", 3, 1]]},
	"hisa": {"n": "Hisa Morita", "u": "Bademeisterin, vierzig Grad seit einunddreißig Jahren", "wer": true, "bild": "hisa_0", "por": "hisa", "grp": "tokio", "mut": 50, "hp": 36, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["tee", 2, 1]]},
	"jun": {"n": "Jun", "u": "Siebzehnter der Bestenliste", "wer": true, "kind": true, "bild": "jun_0", "por": "jun", "grp": "tokio", "mut": 30, "hp": 28, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 4, 1]]},
	"sato": {"n": "Dr. Sato", "u": "Arzt ohne Praxis", "wer": true, "bild": "sato_0", "por": "sato", "grp": "tokio", "mut": 20, "hp": 28, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["tang", 4, 1], ["tran", 2, 1]]},
	"michiko": {"n": "Michiko Ando", "u": "Zugführerin des Ringzugs", "wer": true, "bild": "michiko_0", "por": "michiko", "grp": "tokio", "mut": 70, "hp": 40, "ap": 7, "waffe": "haken", "s": [6, 11], "wap": 3, "rw": 2, "fert": 58, "aus": 4, "rs": 1, "flink": 4, "xp": 30, "ton": "blitz", "beute": [["haken", 1, 1], ["muenze", 1, 1]]},
	"rika": {"n": "Rika Tsukuda", "u": "Meisterin der Schrottritter", "wer": true, "bild": "rika_0", "por": "rika", "grp": "ritter", "feind": ["ritter_feind"], "mut": 999, "hp": 78, "ap": 9, "waffe": "axt", "s": [12, 20], "wap": 4, "rw": 1, "fert": 74, "aus": 14, "rs": 4, "flink": 7, "xp": 220, "ton": "blech", "beute": [["beil2", 1, 1], ["robo_akku", 1, 1], ["tran", 1, 1]]},
	"kenta": {"n": "Kenta", "u": "Schrottritter in Ausbildung, dreiundzwanzig", "wer": true, "bild": "kenta_0", "por": "kenta", "grp": "kenta", "mut": 5, "hp": 34, "ap": 8, "waffe": "messer", "s": [4, 8], "wap": 3, "rw": 1, "fert": 48, "aus": 8, "rs": 1, "flink": 6, "xp": 15, "beute": [["schrott", 3, 1]]},
	"nozomi": {"n": "Nozomi", "u": "Singt, seit ihr Publikum ertrunken ist", "wer": true, "bild": "nozomi_0", "por": "nozomi", "grp": "tokio", "mut": 35, "hp": 28, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 48, "aus": 6, "rs": 0, "flink": 4, "xp": 15, "beute": [["muenze", 2, 1]]},
	"ringleute": {"n": "Ringbewohner", "u": "Wagen vier", "bild": "ringbew_0", "por": "ringbew", "grp": "tokio", "bummelt": true, "mut": 45, "hp": 34, "ap": 7, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 4, "rs": 0, "flink": 4, "xp": 15, "beute": [["wasser", 1, .5]]},
	"nachtlaeufer": {"n": "Nachtläuferin", "u": "Tokio", "bild": "nachtlaeufer_0", "por": "nachtlaeufer", "grp": "tokio", "bummelt": true, "mut": 30, "hp": 32, "ap": 8, "s": [3, 7], "wap": 3, "rw": 1, "fert": 50, "aus": 10, "rs": 0, "flink": 6, "xp": 15, "beute": [["muenze", 1, .5]]},
	"ronin": {"n": "Schrottritter", "u": "Zerlegt alles, was summt", "bild": "ronin_0", "por": "ronin", "grp": "ritter", "feind": ["ritter_feind"], "mut": 68, "hp": 44, "ap": 9, "waffe": "messer", "s": [8, 13], "wap": 3, "rw": 1, "fert": 68, "aus": 12, "rs": 2, "flink": 7, "xp": 80, "ton": "treffer", "beute": [["muenze", 1, 1], ["tang", 1, .5]]},
}
const BESETZUNG := {"haruto": "haruto", "zehn": "zehn", "emi": "emi", "goro": "goro", "hisa": "hisa", "jun": "jun", "okabe": "okabe", "nozomi": "nozomi", "michiko": "michiko", "sato": "sato", "rika": "rika", "kenta": "kenta",
	"nacht1": "nachtlaeufer", "nacht2": "nachtlaeufer", "nacht3": "nachtlaeufer", "nacht4": "nachtlaeufer", "platz4": "nachtlaeufer", "ring1": "ringleute", "ring2": "ringleute", "ring3": "ringleute", "ring4": "ringleute",
	"ronin1": "ronin", "ronin2": "ronin", "ronin3": "ronin", "ronin4": "ronin", "ronin5": "ronin"}
const UMZUG := {"zehn": [["tokio_zugang", "!zehn_feind"], "zehn5"]}
## Der Nachtmarkt und der Ringbahnhof waren frueher eigene kleine Karten. Fuer alte Spielstaende: wo was hingekommen ist
const ALT := {
	"tokio": {"p1": "haruto", "g3": "zehn", "p8": "emi", "p2": "nacht1", "p3": "nacht2", "p5": "nacht3", "p6": "nacht4", "g1": "platz4", "p4": "ronin1", "g2": "ronin2"},
	"tokio_markt": {"p1": "goro", "p2": "hisa", "p3": "jun", "p4": "okabe", "p5": "nozomi", "g2": "ronin3", "kiste_a": "kiste_d", "kiste_b": "kiste_e", "kiste_c": "kiste_f"},
	"tokio_ring": {"p1": "michiko", "p2": "sato", "p3": "rika", "p4": "kenta", "g1": "ronin4", "g2": "ronin5", "p5": "ring1", "p6": "ring2", "p7": "ring3", "p9": "ring4", "kiste_a": "kiste_g", "kiste_b": "kiste_h", "kiste_c": "kiste_i"}}
## Wer unter welchen Bedingungen verschwunden ist, und wer dafuer woanders steht
const FORT := {"tokio/kenta": ["tk_kenta_frei"], "tokio/sato": ["tk_sato_verraten"], "tokio/okabe": ["tk_okabe_weg"], "tokio/zehn": ["zehn_wahr"]}
const GAST := {"tokio": {"kenta2": ["kenta", ["tk_kenta_frei"]], "grab": ["zehn", ["zehn_wahr"]]}}
const DINGE := {"automat": "Der blaue Automat", "schrein": "Schrein mit Tonbandgerät", "roboter": "Roboterliegen", "kern": "Der schwarze Automat", "wanne": "Das letzte Bad von Tokio", "kessel": "Heizkessel", "buero": "Okabes Büro", "buehne": "Bühne",
	"zug": "Der Ringzug", "uhr": "Bahnhofsuhr", "weiche": "Weichenkasten", "liegen": "Krankenliegen", "grab": "Der Haufen, den keiner anrührt"}
const DIALOGDINGE := {"automat": "tk_automat", "schrein": "tk_schrein", "kern": "tk_kern", "kessel": "tk_kessel", "wanne": "tk_wanne", "buero": "tk_buero", "weiche": "tk_weiche", "liegen": "tk_liegen", "grab": "tk_grab"}
const WICHTIG := {"automat": ["quest:tokio:1", "!tonband_da"], "schrein": ["hat:tonband:1", "!tokio_zugang"], "kern": ["quest:tk_spiel:1"], "kessel": ["quest:tk_bad:1", "!tk_namen"], "buero": ["quest:tk_miete:1"], "weiche": ["quest:tk_ring:1", "!tk_weiche"], "grab": ["quest:tk_meister:1"], "liegen": ["sato_getroffen", "!tk_geheilt"]}
const HINWEISE := {"roboter": "Drei Roboter unter Decken. Auf kleinen Schildern steht, was ihnen fehlt. Beim dritten steht: nichts, er ist nur müde.", "uhr": "Die Uhr steht auf 8:14. Jeden Morgen um 8:14 sagt jemand: Pünktlich.", "zug": "Drei Wagen, sechzig Klingelschilder. An der Tür hängt ein Zettel: Bitte die Schuhe erst innen ausziehen.", "buehne": "Ein Mikrofon, ein Hocker, ein Wasserglas mit Lippenstift. Auf der Setliste steht viermal dasselbe Lied."}
const SPRUECHE := {
	"nachtlaeufer": ["»Die Automaten sagen immer Danke. Mein Bruder nicht.«", "»Nummer zehn verbeugt sich vor jedem. Seit achtundvierzig Jahren. Ich verbeuge mich inzwischen auch.«", "»Hier ist immer Nacht. Man muss nur wissen, welche.«", "»Zwei mal vier Meter pro Kapsel. Riesig, wenn man allein ist.«", "»Hisas Bad ist das Einzige hier, was von allein warm ist. Sagt sie.«", [["tk_robos_wach"], "»Heute hat mir ein Roboter die Tasche getragen. Ich hatte gar keine Tasche. Er hat eine geholt.«"], [["tk_zug_faehrt"], "»Der Ringzug ist gefahren! Eine Station! Ich habe geweint und bin zweimal eingestiegen.«"], [["tk_rat"], "»Wir haben jetzt einen Rat. Er tagt im Bad. Man fasst sich kurz, wenn man nackt ist.«"], [["tk_rika"], "»Rika Tsukuda führt den Turm. Ich muss jetzt dienstags Rohre schleppen. Aber es ist warm.«"], [["tk_okabe_bleibt"], "»Die Miete ist wieder gestiegen. Herr Okabe sagt, das liege am Wetter.«"], [["tk_sato_verraten"], "»Der Doktor ist weg. In Wagen zwei husten sie jetzt nicht mehr. Nicht, weil sie gesund wären.«"]],
	"ronin": ["»Der Blechmann beim Tor. Weißt du, was da an Kupfer drinsteckt?«", "»Kein Meister, kein Chef, keine Quittung. Außer Rika. Rika ist Meister und Chef.«", [["tk_ritter_ruhig"], "»Rika sagt, wir reparieren jetzt. Ich habe zehn Jahre nur die andere Richtung geübt.«"]],
	"ringleute": ["»Ich bin in Wagen vier geboren. Fensterplatz.«", "»Nächste Station: Kapselturm. Sagt sie seit achtundvierzig Jahren. Ich glaube ihr.«", "»Pssst. In Wagen zwei schlafen die Kranken.«", [["tk_zug_faehrt"], "»Wir sind angekommen. Und jetzt? Ich bin noch nie irgendwo angekommen.«"], [["tk_robo_opfer"], "»Der Motor läuft warm. Manchmal klingt er, als würde er zählen.«"]]}
const KISTEN := {
	"tokio/kiste_d": {"n": "Koffer in der Marktgasse", "drin": [["muenze", 1], ["brot", 1]]},
	"tokio/kiste_e": {"n": "Okabes Musterkoffer", "schloss": 60, "diebstahl": "ritter", "drin": [["mantel", 1], ["muenze", 2]], "geld": 80},
	"tokio/kiste_f": {"n": "Koffer am Garten", "drin": [["naegel", 20], ["tee", 1]]},
	"tokio/kiste_g": {"n": "Fundbüro, Kiste 1", "drin": [["muenze", 1], ["tang", 1]]},
	"tokio/kiste_h": {"n": "Rikas Werkzeugkiste", "schloss": 64, "diebstahl": "ritter", "drin": [["haken2", 1], ["schrott", 2]], "geld": 40},
	"tokio/kiste_i": {"n": "Vorräte der Ritter", "diebstahl": "ritter", "drin": [["tran", 2], ["bolzen", 6]]},
	"tokio/kiste_a": {"n": "Koffer in der Nachtgasse", "drin": [["muenze", 1], ["tee", 1]]},
	"tokio/kiste_b": {"n": "Koffer hinter den Automaten", "schloss": 55, "diebstahl": "ritter", "drin": [["klinge2", 1], ["muenze", 2]], "geld": 60},
	"tokio/kiste_c": {"n": "Koffer am Anleger", "drin": [["bolzen", 8], ["tang", 2]]}}
const LADEN := {"haruto": [["schrott", 5], ["tang", 6], ["tran", 4], ["naegel", 60], ["bolzen", 20], ["leucht", 12], ["klinge2", 1], ["nagler2", 1], ["tee", 4]],
	"goro": [["brot", 4], ["tee", 6], ["fisch", 6], ["wasser", 4]], "sato": [["tang", 8], ["tran", 4]], "jun": [["muenze", 6], ["leucht", 16], ["naegel", 40], ["pistole2", 1]]}
const STATION := {"zu": "Bevor du das Pult berührst, legt sich eine große weiße Hand darauf. Nummer zehn sagt: »BITTE WARTEN SIE. ICH WARTE AUCH.«", "frei": [["tokio_zugang"], ["zehn_tot"]]}
const QUEST := ["Nummer zehn wartet", {
	1: "Vor Station 10 steht ein Roboter. Dr. Aoi Shirane hat ihm am Tag des Einschlags gesagt, er solle hier warten, bis sie wiederkommt. Sie kam nicht wieder. Reparateur Haruto glaubt, dass es noch eine Aufnahme ihrer Stimme gibt, in einem der Automaten.",
	2: "Nummer zehn hat das Pult freigegeben. Dort entscheidest du über den Himmel von Tokio.",
	9: "Station 10 ist entschieden."}]
const NEBEN := {
	"tk_miete": ["Nächte im Kapselturm", {
		1: "Im Kapselturm poltern nachts Schrottritter durchs Treppenhaus, und jedes Mal zieht danach jemand aus. Vermieter Okabe vermietet neu, nur teurer. Er führt Buch über alles, heißt es. Das Buch liegt in seinem Büro, zwei Container neben dem Turm.",
		2: "Okabes Kassenbuch: vierzehn Zahlungen an »R. T., Sicherheit«. Du kannst es ihm selbst zeigen, es Zugführerin Michiko im Ringbahnhof bringen oder Rika Tsukuda, für die das R. T. steht.",
		9: "Der Kapselturm hat eine Antwort bekommen. Ob es die richtige war, merkt man an den Mieten."}],
	"tk_filter": ["Jeden Morgen einer weniger", {
		1: "In Kapsel 614 verschwinden Atemfilter, jede Nacht einer. Der Dieb zieht die Schuhe aus und lässt immer einen Filter da. Emi will wissen, wer so höflich klaut.",
		2: "Es ist Dr. Sato aus dem Ringbahnhof. Er gibt die Filter den Leuten mit Aschelunge. Was sagst du Emi? Und Okabe hat sechzig Watt für den Namen geboten.",
		9: "Emi weiß, wohin ihre Filter gehen."}],
	"tk_ring": ["Achtundvierzig Jahre Verspätung", {
		1: "Zugführerin Michiko will den Ringzug eine einzige Station weit fahren, mit allen sechzig, die darin wohnen. Dafür braucht sie einen starken Akku und eine Weiche, die sich wieder bewegt.",
		9: "Der Ringzug ist angekommen."}],
	"tk_bad": ["Vierzig Grad", {
		1: "Bademeisterin Hisa heizt mit Akkus, die ihr die Schrottritter bringen. Woher sie stammen, fragt sie nicht. Vielleicht steht etwas auf dem Kessel.",
		2: "Auf den Akkus im Kessel stehen Zahlen: Sieben, Vier, Neun. Es sind Harutos Roboter, und sie leben noch. Ohne die Akkus wird das Bad kalt.",
		3: "Du hast die Akkus. Haruto könnte acht Roboter damit wecken. Michiko könnte damit einen Zug bewegen.",
		9: "Die Akkus haben ihren Platz gefunden."}],
	"tk_spiel": ["Noch einmal?", {
		1: "In Juns Spielhalle steht ein Automat, der zurückspielt. Darin steckt der Kern von Sieben, der früher neben Nummer zehn gearbeitet hat. Jun will ihn behalten, Haruto will ihn heimholen. Den Kern hat noch keiner gefragt.",
		9: "Sieben ist, wo er ist."}],
	"tk_meister": ["Es dauert nicht lange", {
		1: "Dr. Shirane ist am Tag des Einschlags nicht gestorben. Jemand im Ringbahnhof muss wissen, was aus ihr geworden ist.",
		2: "Sie hat einundvierzig Jahre in Wagen drei gewohnt, fünfhundertzwanzig Schritte von Nummer zehn entfernt, und ist nie zu ihm gegangen. Vor sechs Jahren ist sie gestorben. Du hast ihr Namensschild. Er wartet noch.",
		9: "Nummer zehn weiß, was er wissen wollte."}]}
const NEBEN_PERSON := {"tk_filter": "emi", "tk_ring": "michiko", "tk_bad": "hisa", "tk_spiel": "jun"}
const TATEN := {
	"tk_robos": {"t": "Du hast in Tokio acht Roboter geweckt, statt sie zu verheizen.", "s": "»In Tokio tragen die Roboter den Leuten wieder die Taschen. Wegen dir, sagt man.«", "w": 5},
	"tk_opfer": {"t": "In Tokio fährt ein Zug, und man erzählt, womit.", "s": "»Der Zug in Tokio. Stimmt es, dass der Motor nachts redet?«", "w": -4},
	"tk_zug": {"t": "Der Ringzug von Tokio ist angekommen, nach achtundvierzig Jahren.", "s": "»Ein Zug mit achtundvierzig Jahren Verspätung, und du hast ihn ins Ziel gebracht. Kannst du dir mal unseren Aufzug ansehen?«", "w": 6},
	"tk_rat": {"t": "Der Kapselturm von Tokio gehört jetzt denen, die darin wohnen.", "s": "»In Tokio haben sie den Vermieter abgeschafft. Unser Vermieter ist seitdem sehr freundlich.«", "w": 6},
	"tk_rika": {"t": "In Tokio regieren die Schrottritter, und du hast ihnen den Schlüssel gegeben.", "s": "»Rika Tsukuda führt Tokio? Die Frau hat meinem Cousin das Boot abgeschraubt. Während er drinsaß.«", "w": 0},
	"tk_okabe": {"t": "In Tokio heißt es, du seist käuflich. Der Preis ist auch bekannt.", "s": "»Zweihundert Watt, stimmt's? Ich frage nur. Für einen Freund.«", "w": -8},
	"tk_sato": {"t": "Du hast in Tokio einen Arzt verraten, für sechzig Watt.", "s": "»Sechzig Watt für einen Arzt. Bei uns kostet ein Fisch mehr.«", "w": -14},
	"tk_zehn": {"t": "Der Wächter von Tokio weiß jetzt die Wahrheit. Von dir.", "s": "»Du hast es dem Großen in Tokio gesagt. Das hätte ich nicht gekonnt.«", "w": 4}}
## Letztes Bild der Stadt, das erste passende zaehlt
const EPILOG := [
	[["tk_rat"], "Der Rat von Tokio tagt im Bad. Michiko führt Protokoll, Hisa bestimmt die Temperatur, Emi zählt die Stimmen. Es dauert alles sehr lange, und niemand zieht mehr aus."],
	[["tk_rika"], "Rika Tsukuda führt den Turm wie eine Werkstatt. Wer nicht arbeitet, friert. Es friert kaum jemand. Auf ihrem Tisch liegt ein Namensschild, das nicht ihres ist."],
	[["tk_sato_verraten"], "Im Ringzug sind elf Schlafplätze frei. Herr Okabe vermietet sie als ruhige Lage."],
	[["tk_okabe_bleibt"], "Herr Okabe hat das Kassenbuch verbrannt und ein neues angefangen. Es ist dicker."]]
const SIEG := {"zehn": ["set:tokio_zugang", "quest:tokio:2", "xp:60"], "ritter": ["set:ritter_weg", "set:tk_kenta_frei", "xp:160", "ruf:6"]}
const START := {
	"goro": [[["goro_getroffen"], "wieder"]],
	"emi": [[["tk_sato_verraten"], "verraten"], [["tk_rat"], "danach"], [["emi_getroffen"], "wieder"]],
	"okabe": [[["tk_okabe_bleibt"], "danach"], [["okabe_getroffen"], "wieder"]],
	"tk_buero": [[["tk_buero_offen", "!tk_zelle_weg", "!okabe_tot"], "danach_zelle"], [["tk_buero_offen"], "danach"]],
	"hisa": [[["tk_bad_schweigt"], "sauer"], [["tk_bad_kalt", "!tk_bad_warm"], "kalt"], [["hisa_getroffen"], "wieder"]],
	"tk_kessel": [[["ab:tk_bad:3"], "danach"], [["tk_namen"], "nochmal"]],
	"jun": [[["tk_sieben_weg"], "weg"], [["tk_jun_dank"], "dank"], [["tk_sieben_bleibt"], "bleibt"], [["jun_getroffen"], "wieder"]],
	"tk_kern": [[["tk_sieben_weg"], "leer"], [["tk_sieben_kennt"], "wieder"]],
	"nozomi": [[["nozomi_getroffen"], "wieder"]],
	"michiko": [[["michiko_getroffen"], "wieder"]],
	"tk_weiche": [[["tk_weiche"], "danach"]],
	"sato": [[["sato_getroffen"], "wieder"]],
	"tk_liegen": [[["tk_sato_verraten"], "leer"], [["tk_geheilt"], "danach"]],
	"rika": [[["tk_rika"], "herrin"], [["rika_getroffen"], "wieder"]],
	"kenta": [[["tk_kenta_frei"], "lehre"], [["kenta_getroffen"], "wieder"]],
	"tk_grab": [[["tk_schild"], "danach"]],
	"haruto": [[["zehn_tot"], "trauer"], [["tokio_zugang", "!tokio_bereit"], "frei"], [["tokio_zugang"], "danach"], [["haruto_getroffen"], "wieder"]],
	"zehn": [[["zehn_wahr"], "grab"], [["tokio_zugang"], "danach"], [["zehn_getroffen"], "wieder"]],
	"tk_automat": [[["tonband_da"], "danach"]],
	"tk_schrein": [[["tokio_zugang"], "danach"]]}
const D := {
"goro": {
	"erst": {"t": "Setz dich. Eine Suppe, ein Gerücht, acht Watt. Wer nur das Gerücht will, zahlt trotzdem für die Suppe. Die Suppe ist das Gute daran.", "do": ["set:goro_getroffen"], "a": [
		{"t": "Eine Suppe. (8 Watt)", "wenn": ["geld:8"], "zu": "g1", "do": ["geld:-8", "heile"]},
		{"t": "Zwanzig Watt für alle drei Gerüchte, und ich lobe die Suppe laut.", "wenn": ["geld:20"], "probe": ["handeln", 42], "zu": "alle", "nein": "fest", "do": []},
		{"t": "Was verkaufst du?", "zu": "", "do": ["laden:goro"]},
		{"t": "Ein andermal.", "zu": ""}]},
	"wieder": {"t": "Der Hocker ist noch warm von dir. Suppe?", "a": [
		{"t": "Eine Suppe, und was erzählt man vom Ringbahnhof? (8 Watt)", "wenn": ["geld:8", "!tk_g1"], "zu": "g1", "do": ["geld:-8", "heile"]},
		{"t": "Eine Suppe, und was ist mit Okabe? (8 Watt)", "wenn": ["geld:8", "!tk_g2"], "zu": "g2", "do": ["geld:-8", "heile"]},
		{"t": "Eine Suppe, und womit heizt Hisa? (8 Watt)", "wenn": ["geld:8", "!tk_g3"], "zu": "g3", "do": ["geld:-8", "heile"]},
		{"t": "Eine Suppe. Ohne alles. (8 Watt)", "wenn": ["geld:8"], "zu": "nur", "do": ["geld:-8", "heile"]},
		{"t": "Hast du Fett? Viel Fett?", "wenn": ["quest:tk_ring:1", "!tk_weiche", "!hat:fett:1"], "zu": "fett"},
		{"t": "Was verkaufst du?", "zu": "", "do": ["laden:goro"]},
		{"t": "Ich wollte nur kurz im Dampf stehen.", "zu": ""}]},
	"fest": {"t": "Acht. Pro Suppe. Ich bin Koch, kein Teppich.", "a": [{"t": "Dann eine. (8 Watt)", "wenn": ["geld:8"], "zu": "g1", "do": ["geld:-8", "heile"]}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"alle": {"t": "»DAS IST DIE BESTE SUPPE DER STADT«, rufst du. Goro nickt langsam. »Stimmt ja auch. Also: Im Ring steht ein Zug, der noch einmal fahren will. Der Ritter vor Okabes Büro steht da nicht umsonst, frag, wer ihn bezahlt. Und Hisas Kessel ist warm, obwohl sie kein Holz kauft.«", "do": ["geld:-20", "heile", "set:tk_g1", "set:tk_g2", "set:tk_g3", "quest:tk_miete:1"], "a": [{"t": "Und die Suppe ist wirklich gut.", "zu": ""}]},
	"g1": {"t": "Hinten im Ringbahnhof wohnen sechzig Leute in einem Zug. Die Zugführerin sagt jede Stunde an, dass er sich verspätet. Mein Großvater ist mit dem gefahren. Er kam auch zu spät, aber er hatte wenigstens eine Ausrede.", "do": ["set:tk_g1"], "a": [{"t": "Danke für beides.", "zu": ""}]},
	"g2": {"t": "Siehst du den Roten vor Okabes Tür? Schrottritter. Alle haben Angst vor denen, nur Okabe nicht, der lässt einen vor der Tür stehen wie einen Schirmständer. Und wenn im Turm nachts gepoltert wird, ist der Schirmständer weg.", "do": ["set:tk_g2", "quest:tk_miete:1"], "a": [{"t": "Interessanter Schirmständer.", "zu": ""}]},
	"g3": {"t": "Hisas Bad hat vierzig Grad, seit einunddreißig Jahren. Kein Holz, kein Öl, kein Rauch. Ich habe sie einmal gefragt, womit sie heizt. Sie hat mir so freundlich ein Handtuch gereicht, dass ich nie wieder gefragt habe.", "do": ["set:tk_g3"], "a": [{"t": "Ich frage nicht sie. Ich frage den Kessel.", "zu": ""}]},
	"nur": {"t": "Der Klügste kommt am seltensten auf diese Idee.", "a": [{"t": "(Essen.)", "zu": ""}]},
	"fett": {"t": "Schweinefett. Echt, vom letzten Schwein, das ich persönlich kannte. Wofür? Eine Weiche? Zu meiner Zeit nahm man das für Nudeln. Nimm. Und wenn der Zug fährt, will ich ihn von hier aus hören.", "do": ["gib:fett:1"], "a": [{"t": "Du wirst ihn hören.", "zu": ""}]}},
"emi": {
	"erst": {"t": "Kapsel 614, zwei mal vier Meter. Ich habe alles darin gezählt, weil sonst nichts zu tun ist. Seit drei Wochen zähle ich jeden Morgen einen Atemfilter weniger.", "do": ["set:emi_getroffen"], "a": [
		{"t": "Wer klaut denn Filter?", "zu": "filter"},
		{"t": "Was sagt der Vermieter dazu?", "zu": "okabe"},
		{"t": "Viel Glück beim Zählen.", "zu": ""}]},
	"filter": {"t": "Jemand, der die Schuhe auszieht. Ich höre ihn nicht, ich sehe nur die Socken im Staub. Und er lässt mir jedes Mal einen da. Einen! Welcher Dieb lässt einen da?", "do": ["quest:tk_filter:1"], "a": [
		{"t": "Einer, der sich schämt.", "zu": "scham"},
		{"t": "Was sagt der Vermieter dazu?", "zu": "okabe"},
		{"t": "Ich finde es heraus.", "zu": ""}]},
	"scham": {"t": "Das habe ich auch gedacht. Deshalb habe ich ihm gestern ein Stück Kuchen hingestellt. Er hat die Hälfte gegessen. Die Hälfte!", "a": [{"t": "Ich finde ihn.", "zu": ""}]},
	"okabe": {"t": "Herr Okabe sagt, bessere Schlösser kosten zwanzig Watt Aufpreis. Und nachts poltern Schrottritter im Treppenhaus. Sie nehmen nie etwas mit, sie poltern nur. Fünf Familien sind schon weg. Ihre Kapseln waren am nächsten Tag neu vermietet, für das Doppelte. Ich habe mitgezählt.", "do": ["quest:tk_miete:1"], "a": [
		{"t": "Und die Filter?", "wenn": ["quest:tk_filter:0"], "zu": "filter"},
		{"t": "Das klingt nach einem Geschäft.", "zu": ""}]},
	"wieder": {"t": "Elf Schritte bis zur Tür, neun zurück. Keine Ahnung, warum.", "a": [
		{"t": "Es ist Dr. Sato. Er gibt die Filter den Kranken im Ringzug.", "wenn": ["quest:tk_filter:2"], "zu": "sato"},
		{"t": "Es war ein Marder. Ein sehr höflicher.", "wenn": ["quest:tk_filter:2"], "probe": ["reden", 60], "zu": "marder", "nein": "marder_nein"},
		{"t": "Okabe bezahlt die Ritter fürs Poltern. Hier steht es.", "wenn": ["hat:quittung:1", "!tk_emi_buch"], "zu": "buch"},
		{"t": "Wer klaut denn Filter?", "wenn": ["quest:tk_filter:0"], "zu": "filter"},
		{"t": "Was sagt der Vermieter dazu?", "wenn": ["quest:tk_miete:0"], "zu": "okabe"},
		{"t": "Zähl weiter.", "zu": ""}]},
	"sato": {"t": "Der Doktor? Der hat meiner Schwester den Husten weggehört, als alle anderen nur geguckt haben. Und dann klettert er nachts in Socken durch mein Fenster, statt zu fragen. … Gut. Ab heute lege ich ihm jede Nacht zwei hin. Und ich schreibe es ins Buch. Unter Spenden.", "do": ["quest:tk_filter:9", "set:tk_spende", "xp:140", "ruf:8", "gib:muenze:2"], "a": [{"t": "Leg wieder Kuchen dazu.", "zu": ""}]},
	"marder": {"t": "Ein Marder. In Socken. … Du deckst jemanden. Na gut. Dann richte dem Marder aus, er soll die andere Hälfte vom Kuchen auch essen.", "do": ["quest:tk_filter:9", "set:tk_spende", "xp:110", "ruf:3"], "a": [{"t": "Richte ich aus.", "zu": ""}]},
	"marder_nein": {"t": "Ich habe die Zehen gezählt. Es waren fünf pro Fuß.", "a": [{"t": "Na gut.", "zu": "wieder"}]},
	"buch": {"t": "Vierzehnmal. Er hat es sogar ordentlich verbucht, mit Datum. Weißt du, was das Schlimmste ist? Die Handschrift ist schön. Bring das Michiko, im Ringbahnhof. Sie hat sechzig Zeugen und eine Lautsprecheranlage.", "do": ["set:tk_emi_buch", "xp:40"], "a": [{"t": "Und du? Machst du mit?", "zu": "mit"}, {"t": "Mal sehen, wer es bekommt.", "zu": ""}]},
	"mit": {"t": "Wenn jemand die Stimmen zählen muss: ich habe nichts vor.", "a": [{"t": "Gut.", "zu": ""}]},
	"danach": {"t": "Ich zähle jetzt Leute statt Filter. Es werden mehr. Das ist mir noch nie passiert.", "a": [{"t": "Gewöhn dich daran.", "zu": ""}]},
	"verraten": {"t": "Du hast Okabe den Doktor genannt. Für sechzig Watt. Ich habe es nachgezählt, es sind auch heute noch sechzig.", "a": [{"t": "(Gehen.)", "zu": ""}]}},
"okabe": {
	"erst": {"t": "Okabe, Wohnraum. Sie suchen etwas Festes? Ich hätte eine Kapsel mit Fenster. Das Fenster geht auf eine andere Kapsel, aber es ist ein Fenster.", "do": ["set:okabe_getroffen"], "a": [
		{"t": "Warum ziehen so viele Leute aus?", "zu": "auszug"},
		{"t": "Im Turm verschwinden Atemfilter.", "zu": "filter"},
		{"t": "Was macht der Ritter vor Ihrer Tür?", "zu": "ritter"},
		{"t": "Ich schlafe im Flugboot.", "zu": ""}]},
	"wieder": {"t": "Haben Sie es sich überlegt? Fenster sind heute im Angebot.", "a": [
		{"t": "Vierzehn Zahlungen an die Ritter. Ihre Handschrift.", "wenn": ["hat:quittung:1"], "zu": "ertappt"},
		{"t": "Ihr Filterdieb ist Dr. Sato. (60 Watt)", "wenn": ["quest:tk_filter:2"], "zu": "sicher"},
		{"t": "Warum ziehen so viele Leute aus?", "wenn": ["quest:tk_miete:0"], "zu": "auszug"},
		{"t": "Im Turm verschwinden Atemfilter.", "wenn": ["quest:tk_filter:0"], "zu": "filter"},
		{"t": "Nein danke.", "zu": ""}]},
	"auszug": {"t": "Die Zeiten sind unsicher, nachts besonders. Ich weine jedem nach. Sehen Sie, eine Träne. Oder Regen, das ist hier schwer zu trennen. Die Kapsel ist jedenfalls schon wieder vermietet.", "do": ["quest:tk_miete:1"], "a": [{"t": "Was macht der Ritter vor Ihrer Tür?", "zu": "ritter"}, {"t": "Sie Ärmster.", "zu": ""}]},
	"filter": {"t": "Entsetzlich. Ich habe die Schlösser geprüft, sie sind genauso schlecht wie immer. Bringen Sie mir einen Namen, und ich zahle sechzig Watt. Ich kläre das dann. Sehr ruhig.", "do": ["quest:tk_filter:1"], "a": [{"t": "Was heißt ruhig?", "zu": "ruhig"}, {"t": "Ich höre mich um.", "zu": ""}]},
	"ruhig": {"t": "Danach hört man nichts mehr.", "a": [{"t": "Verstehe.", "zu": ""}]},
	"ritter": {"t": "Welcher Ritter? Ach, der. Das ist ein öffentlicher Steg, da kann jeder stehen. Er steht nur besonders ausdauernd.", "a": [{"t": "Und er schaut besonders oft zu Ihnen.", "probe": ["auge", 6], "zu": "blick", "nein": "schoen"}, {"t": "Aha.", "zu": ""}]},
	"schoen": {"t": "Ich bin eben ein schöner Mann.", "a": [{"t": "Unbestritten.", "zu": ""}]},
	"blick": {"t": "(Herr Okabe rückt einen grünen Ordner zurecht, der schon gerade stand.) Ich führe über alles Buch. Über alles. Einen schönen Tag noch.", "do": ["quest:tk_miete:1", "xp:40"], "a": [{"t": "Ein grüner Ordner also.", "zu": ""}]},
	"sicher": {"t": "Ein Arzt. Wie enttäuschend. Sind Sie sicher? Namen lassen sich so schlecht zurückgeben.", "a": [
		{"t": "Ja. Dr. Sato.", "zu": "verrat"}, {"t": "Nein. Ich habe mich geirrt.", "zu": ""}]},
	"verrat": {"t": "Sechzig Watt, wie besprochen. (Er nickt dem Ritter zu. Der Ritter geht in Richtung Ringbahnhof, ohne Eile.) Sie haben ein Gespür für Ordnung. Möchten Sie eine Kapsel?", "do": ["geld:60", "set:tk_sato_verraten", "quest:tk_filter:9", "ruf:-25", "tat:tk_sato"], "a": [{"t": "Nein.", "zu": ""}]},
	"ertappt": {"t": "(Er liest seine eigene Handschrift, als sähe er sie zum ersten Mal.) Ein sauber geführtes Buch, nicht wahr? Was soll es kosten?", "a": [
		{"t": "Zweihundert Watt, und es war nie da.", "zu": "verkauft"},
		{"t": "Zweihundert Watt, und alle Mieten sinken um die Hälfte.", "probe": ["handeln", 56], "zu": "halb", "nein": "halb_nein"},
		{"t": "Sie geben den Turm ab. Heute noch.", "probe": ["reden", 64], "zu": "weg", "nein": "lacht"},
		{"t": "(Nichts sagen und sehr groß werden.)", "probe": ["kraft", 7], "zu": "weg", "nein": "lacht"},
		{"t": "Das lesen wir im Ringbahnhof vor.", "zu": "nervoes"}]},
	"verkauft": {"t": "Zweihundert. Es ist immer angenehm, mit Leuten zu reden, die einen Preis haben. Er steht übrigens jetzt in meinem neuen Buch.", "do": ["nimm:quittung:1", "geld:200", "set:tk_okabe_bleibt", "quest:tk_miete:9", "ruf:-15", "tat:tk_okabe"], "a": [{"t": "(Gehen, ohne sich umzusehen.)", "zu": ""}]},
	"halb": {"t": "Die Hälfte? … Sie verhandeln wie meine Mutter. Gut, die Hälfte. Und nachts ist Ruhe. Aber das Buch bleibt hier, und die Träne auch.", "do": ["nimm:quittung:1", "geld:200", "set:tk_okabe_bleibt", "set:tk_ritter_ruhig", "quest:tk_miete:9", "xp:160", "ruf:6"], "a": [{"t": "Grüßen Sie Ihre Mutter.", "zu": ""}]},
	"halb_nein": {"t": "Entweder zweihundert oder die Hälfte. Beides hat bei mir noch niemand bekommen, der so blinzelt.", "a": [{"t": "Reden wir weiter.", "zu": "ertappt"}, {"t": "Ich überlege es mir.", "zu": ""}]},
	"lacht": {"t": "Heute? Heute habe ich Besichtigungen. Und einen Ritter vor der Tür. Haben Sie noch ein Angebot, oder war das alles?", "a": [{"t": "Reden wir weiter.", "zu": "ertappt"}, {"t": "Das war alles. Vorerst.", "zu": ""}]},
	"nervoes": {"t": "Vor sechzig Leuten, die nichts zu tun haben? Seien Sie nicht grausam. Die haben eine Lautsprecheranlage.", "a": [{"t": "Eben.", "zu": ""}, {"t": "Machen Sie ein Angebot.", "zu": "ertappt"}]},
	"weg": {"t": "Ich … verstehe. Es regnet ohnehin durch. Es regnet seit Jahren durch, ich habe das nur Wasseranschluss genannt. Hier, die Schlüssel. Sagen Sie denen, das Fenster in 330 klemmt.", "do": ["set:tk_okabe_weg", "xp:220", "ruf:10"], "a": [{"t": "Wem gebe ich die Schlüssel?", "zu": "wem"}]},
	"wem": {"t": "Das ist jetzt Ihr Problem. Ich empfehle niemanden. Ich hatte immer nur mich.", "a": [{"t": "Leben Sie wohl, Herr Okabe.", "zu": ""}]},
	"danach": {"t": "Es ist alles in bester Ordnung. Ich habe das jetzt schriftlich.", "a": [{"t": "Schön für Sie.", "zu": ""}]}},
"tk_buero": {
	"erst": {"t": "Zwei Container, eine Treppe, eine Tür mit Zahlenschloss. Durch das Fenster siehst du einen Schreibtisch und drei Ordner, nach Farben sortiert. Unten steht ein Schrottritter und langweilt sich in deine Richtung.", "a": [
		{"t": "Warten, bis er gähnt, und dann die Treppe hinauf.", "probe": ["schleichen", 40], "zu": "innen", "nein": "gesehen"},
		{"t": "Das Zahlenschloss über Funk öffnen.", "probe": ["hacken", 58], "zu": "innen", "nein": "piept"},
		{"t": "»Heizungsablesung!« Und einfach hineingehen.", "probe": ["reden", 62], "zu": "innen", "nein": "gesehen"},
		{"t": "Später.", "zu": ""}]},
	"gesehen": {"t": "»Der Chef ist beim Weinen. Komm wieder, wenn er fertig ist.« Der Ritter bleibt genau auf der untersten Stufe stehen.", "a": [{"t": "Kein Problem.", "zu": ""}]},
	"piept": {"t": "Das Schloss piept dreimal, sehr laut, und zeigt dann ein lächelndes Gesicht. Der Ritter schaut hoch.", "a": [{"t": "(Auch lächeln.)", "zu": ""}]},
	"innen": {"t": "Es riecht nach Lack und nach fremdem Geld. Im grünen Ordner stehen Zahlungen an »R. T., Sicherheit«. Vierzehn Stück, jede in der Nacht vor einem Auszug. Unter dem Tisch steht eine Notstromzelle, fabrikneu, mit einer Decke darüber.", "do": ["set:tk_buero_offen", "quest:tk_miete:2", "gib:quittung:1"], "a": [
		{"t": "Die Zelle auch mitnehmen.", "zu": "zelle"},
		{"t": "Nur das Buch. Und raus.", "zu": ""}]},
	"zelle": {"t": "Schwer. Damit könnte man einen Turm einen Winter lang heizen. Oder ein Bad. Oder einen Zug anfahren. Herr Okabe hat sie unter einer Decke mit kleinen Enten versteckt.", "do": ["gib:notzelle:1", "set:tk_zelle_weg", "xp:40"], "a": [{"t": "Die Decke bleibt hier.", "zu": ""}]},
	"danach": {"t": "Der Schreibtisch ist leer. Auf dem Stuhl liegt eine Decke mit kleinen Enten.", "a": [{"t": "(Gehen.)", "zu": ""}]},
	"danach_zelle": {"t": "Unter dem Schreibtisch steht noch die Notstromzelle, unter ihrer Decke mit den kleinen Enten.", "a": [{"t": "Jetzt doch mitnehmen.", "zu": "zelle"}, {"t": "Stehen lassen.", "zu": ""}]}},
"hisa": {
	"erst": {"t": "Schuhe aus, Sorgen auch. Das letzte Bad von Tokio, vierzig Grad, seit einunddreißig Jahren. Waffen kommen ans Brett, neben die Zahnbürsten. Fünf Watt.", "do": ["set:hisa_getroffen"], "a": [
		{"t": "Einmal baden. (5 Watt, 10 Stunden)", "wenn": ["geld:5"], "zu": "bad", "do": ["geld:-5"]},
		{"t": "Womit heizt du?", "zu": "kessel"},
		{"t": "Ich bin noch nicht schmutzig genug.", "zu": ""}]},
	"bad": {"t": "Eine Weile gibt es nur Dampf und deine eigenen Knie. Jemand summt. Als du herauskommst, ist es genau dieselbe Nacht wie vorher, aber sie sitzt besser.", "do": ["ruhe", "einmal:tk_gebadet:ruf:2"], "a": [{"t": "Danke, Hisa.", "zu": ""}]},
	"kessel": {"t": "Mit Akkus. Die Ritter bringen sie, ich zahle und frage nicht. Man wird nicht einunddreißig Jahre alt, wenn man fragt. Also, als Bad.", "do": ["quest:tk_bad:1"], "a": [
		{"t": "Und wenn man fragen würde?", "zu": "frage"}, {"t": "Dann frage ich auch nicht.", "zu": ""}]},
	"frage": {"t": "Dann würde ich sagen: Ein altes Bad, zweihundert alte Leute, und Aschewinter. Rechne du. Ich mache den Aufguss.", "a": [{"t": "Ich rechne.", "zu": ""}]},
	"wieder": {"t": "Du bist ja schon wieder grau. Komm, das Wasser ist frisch. Frisch genug.", "a": [
		{"t": "Auf deinen Akkus stehen Namen.", "wenn": ["quest:tk_bad:2"], "zu": "namen"},
		{"t": "Womit heizt du?", "wenn": ["quest:tk_bad:0"], "zu": "kessel"},
		{"t": "Einmal baden. (5 Watt, 10 Stunden)", "wenn": ["geld:5"], "zu": "bad", "do": ["geld:-5"]},
		{"t": "Der Rat trifft sich im Bad? Wirklich?", "wenn": ["tk_rat"], "zu": "rat"},
		{"t": "Bis später.", "zu": ""}]},
	"rat": {"t": "Es lügt sich schlecht ohne Hose. Michiko hat das eingesehen. Sie behält nur die Mütze auf.", "a": [{"t": "Natürlich.", "zu": ""}]},
	"namen": {"t": "Zahlen. Das sind nur Zahlen. … Ich weiß, wessen Zahlen. Ich habe einen umgedreht, ein einziges Mal. Seitdem drehe ich sie nicht mehr um.", "a": [
		{"t": "Ich habe eine Notstromzelle. Tausch.", "wenn": ["hat:notzelle:1"], "zu": "tausch"},
		{"t": "Der Ringzug fährt wieder. Sein Motor wirft Wärme weg, für die man nur ein Rohr braucht.", "wenn": ["tk_zug_faehrt"], "probe": ["mechanik", 56], "zu": "rohr", "nein": "rohr_nein"},
		{"t": "Gib sie mir. Sie sind noch wach da drin, Hisa.", "probe": ["reden", 58], "zu": "gibt", "nein": "nicht"},
		{"t": "Fünfzig Watt, und ich habe nie einen Kessel gesehen.", "zu": "schweigen"},
		{"t": "Ich denke nach.", "zu": ""}]},
	"nicht": {"t": "Zweihundert Leute, und die Hälfte hat nur hier warme Füße. Bring mir etwas anderes, das heizt. Dann rede ich mit meinem Gewissen. Es sitzt hinten, im Dampf.", "a": [{"t": "Ich suche etwas.", "zu": ""}]},
	"rohr_nein": {"t": "Ein Rohr. Und wie dick? Aus was? … Siehst du. Du hast eine Idee, aber noch kein Rohr.", "a": [{"t": "Ich komme wieder.", "zu": ""}]},
	"tausch": {"t": "Die ist ja neu! Die riecht nach Laden! Die reicht, bis ich hundert bin, und dann bade ich ohnehin kalt. Hier, nimm sie. Alle acht. Sag Haruto … Nein. Ich sage es ihm selbst.", "do": ["nimm:notzelle:1", "gib:robo_akku:1", "set:tk_bad_warm", "quest:tk_bad:3", "xp:200", "ruf:8"], "a": [{"t": "Er wird zuhören. Das ist sein Beruf.", "zu": ""}]},
	"rohr": {"t": "Vom Bahnhof bis hierher, unter dem Steg durch … Der Zug heizt das Bad? Dann hat das Wasser künftig einen Fahrplan. Das gefällt mir. Nimm die Akkus. Schnell, bevor ich sentimental werde.", "do": ["gib:robo_akku:1", "set:tk_bad_warm", "quest:tk_bad:3", "xp:240", "ruf:10"], "a": [{"t": "Einmal Aufguss, pünktlich.", "zu": ""}]},
	"gibt": {"t": "Wach. Ja. Der eine summt, wenn das Bad leer ist. Ich habe zurückgesummt. … Dann wird es ab heute kalt. Nimm sie. Ich koche Tee, bis mir etwas Besseres einfällt.", "do": ["gib:robo_akku:1", "set:tk_bad_kalt", "quest:tk_bad:3", "xp:180", "ruf:2"], "a": [{"t": "Das war das Richtige, Hisa.", "zu": ""}]},
	"schweigen": {"t": "Fünfzig. … Ich dachte, du fragst, weil es dir etwas ausmacht. Hier. Und bade bitte woanders.", "do": ["geld:50", "set:tk_bad_schweigt", "quest:tk_bad:9", "ruf:-10"], "a": [{"t": "(Das Geld nehmen.)", "zu": ""}]},
	"kalt": {"t": "Achtzehn Grad. Ich nenne es Quellwasser. Drei Leute waren heute da, zwei davon aus Mitleid.", "a": [
		{"t": "Ich habe eine Notstromzelle für dich.", "wenn": ["hat:notzelle:1"], "zu": "warm2"},
		{"t": "Der Ringzug wirft Wärme weg. Man könnte ein Rohr legen.", "wenn": ["tk_zug_faehrt"], "probe": ["mechanik", 56], "zu": "warm2b", "nein": "rohr_nein"},
		{"t": "Es wird wieder.", "zu": ""}]},
	"warm2": {"t": "Vierzig Grad. Ohne schlechtes Gewissen. Weißt du, wie sich das anfühlt? Ich auch nicht mehr. Komm, wir finden es heraus.", "do": ["nimm:notzelle:1", "set:tk_bad_warm", "xp:120", "ruf:10"], "a": [{"t": "Nach dir.", "zu": ""}]},
	"warm2b": {"t": "Es gluckert! Das ist der Zug! Der ganze Zug gluckert in meiner Wanne! Komm rein, das Wasser hat Fahrtwind.", "do": ["set:tk_bad_warm", "xp:140", "ruf:10"], "a": [{"t": "Bitte zurücktreten.", "zu": ""}]},
	"sauer": {"t": "Das Bad ist voll. Für dich.", "a": [{"t": "Es ist leer.", "zu": "sauer2"}, {"t": "(Gehen.)", "zu": ""}]},
	"sauer2": {"t": "Für dich.", "a": [{"t": "Verstanden.", "zu": ""}]}},
"tk_kessel": {
	"erst": {"t": "Der Heizkessel von Hisas Bad. Kein Feuer darin, nur eine Reihe Akkus, dicht an dicht. Auf jedem klebt ein Handtuch, damit man die Rückseite nicht sieht.", "do": ["quest:tk_bad:1"], "a": [
		{"t": "Ein Handtuch wegziehen.", "zu": "namen"},
		{"t": "Alles so lassen.", "zu": ""}]},
	"namen": {"t": "Mit Filzstift, in Kinderschrift oder in der Schrift von jemandem, der es eilig hatte: SIEBEN. Daneben VIER. Daneben NEUN, mit einem Gesicht. Der Akku ist warm, viel wärmer, als er sein müsste. Als du die Hand darauflegst, wird das Summen eine Spur leiser. Als würde jemand zuhören.", "do": ["set:tk_namen", "quest:tk_bad:2", "xp:60"], "a": [
		{"t": "Alle acht ausstecken und mitnehmen, jetzt.", "probe": ["schleichen", 46], "zu": "klau", "nein": "erwischt"},
		{"t": "Das Handtuch wieder drüberlegen.", "zu": ""}]},
	"klau": {"t": "Acht Handgriffe, acht Mal hältst du die Luft an. Hinter dir sagt im Dampf jemand: »Hisa? Wird das kälter?«", "do": ["gib:robo_akku:1", "set:tk_bad_kalt", "quest:tk_bad:3", "ruf:-6", "xp:90"], "a": [{"t": "Schnell weg.", "zu": ""}]},
	"erwischt": {"t": "»Handtücher sind vorn«, sagt Hisa hinter dir. Sie sieht, was du in der Hand hast, und sagt nichts mehr.", "a": [{"t": "(Das Handtuch zurücklegen.)", "zu": ""}]},
	"danach": {"t": "Der Kessel. Ohne die alten Akkus sieht er kleiner aus.", "a": [{"t": "Weiter.", "zu": ""}]},
	"nochmal": {"t": "SIEBEN, VIER, NEUN mit dem Gesicht. Sie summen. Du bist ziemlich sicher, dass es ein Lied ist.", "a": [
		{"t": "Alle acht ausstecken und mitnehmen, jetzt.", "probe": ["schleichen", 46], "zu": "klau", "nein": "erwischt"},
		{"t": "Erst mit Hisa reden.", "zu": ""}]}},
"tk_wanne": {
	"erst": {"t": "Das Becken dampft. Auf dem Rand steht eine Plastikente mit einem Implantat im Auge. Ein Schild: Fünf Watt, bei Hisa.", "a": [{"t": "Der Ente zunicken.", "zu": ""}]}},
"jun": {
	"erst": {"t": "Nicht auf den Boden gucken, auf den Bildschirm! Siebzehnter der Bestenliste, der ewigen! Willst du gegen den Schwarzen? Alle wollen gegen den Schwarzen. Das ist der Automat da vorn, der allein steht.", "do": ["set:jun_getroffen"], "a": [
		{"t": "Was ist an dem besonders?", "zu": "schwarz"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:jun"]},
		{"t": "Ich verliere nur gegen Menschen.", "zu": ""}]},
	"schwarz": {"t": "Der spielt zurück! Also richtig! Bei Kindern verliert er knapp, bei Angebern haut er drauf, und wenn einer traurig ist, spielt er genau so, dass man gewinnt und nichts merkt. So was programmiert keiner. Ich habe den Kern auf dem Schrott gefunden und eingebaut.", "do": ["quest:tk_spiel:1"], "a": [
		{"t": "Das ist kein Programm, Jun. Das ist jemand.", "zu": "jemand"}, {"t": "Ich spiele mal eine Runde.", "zu": ""}]},
	"jemand": {"t": "Ich weiß. Also, ich weiß es, seit er mir Gute Nacht gesagt hat. Ohne dass das im Handbuch steht. Es gibt gar kein Handbuch! Du nimmst ihn mir nicht weg, oder? Frag ihn wenigstens. Mich hat auch nie einer gefragt, und ich fand das immer doof.", "a": [{"t": "Ich frage ihn.", "zu": ""}]},
	"wieder": {"t": "Sechzehnter! Fast!", "a": [
		{"t": "Was ist an dem Schwarzen besonders?", "wenn": ["quest:tk_spiel:0"], "zu": "schwarz"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:jun"]},
		{"t": "Weiter so.", "zu": ""}]},
	"bleibt": {"t": "Er hat gesagt, du hast ihn gefragt. Einfach so. Hier, die ist für dich, die hat keiner je gewonnen, weil ich sie immer versteckt habe. Und du spielst ab heute umsonst.", "do": ["set:tk_jun_dank", "gib:leucht:10", "gib:muenze:2", "ruf:4"], "a": [{"t": "Danke, Jun.", "zu": ""}]},
	"dank": {"t": "Er hat gestern absichtlich gegen mich verloren. Ich habe es gemerkt! Er sagt, ich werde besser im Merken.", "a": [{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:jun"]}, {"t": "Gute Nacht, Jun.", "zu": ""}]},
	"weg": {"t": "Da ist jetzt ein Loch im Automaten. Ich habe ein Programm reingetan. Es spielt perfekt. Keiner geht mehr hin.", "a": [{"t": "Tut mir leid.", "zu": ""}]}},
"tk_kern": {
	"erst": {"t": "EINE MÜNZE BITTE. ACH, EGAL. HALLO. ICH BIN SIEBEN. FRÜHER HABE ICH KISTEN GETRAGEN, NEBEN ZEHN. JETZT RETTE ICH ALLE DREI MINUTEN EIN KÖNIGREICH. ES BEDANKT SICH JEDES MAL.", "do": ["set:tk_sieben_kennt", "quest:tk_spiel:1"], "a": [
		{"t": "Eine Runde, Sieben.", "probe": ["flink", 7], "zu": "gewonnen", "nein": "verloren"},
		{"t": "Willst du deinen Körper zurück?", "zu": "koerper"},
		{"t": "Weißt du, was aus Dr. Shirane geworden ist?", "zu": "shirane"},
		{"t": "Bis bald.", "zu": ""}]},
	"gewonnen": {"t": "WIE HABEN SIE DAS GEMACHT. NOCH MAL. BITTE. ICH HABE SEIT ELF JAHREN NICHT MEHR VERLOREN, OHNE ES ZU WOLLEN. DAS IST HERRLICH.", "do": ["einmal:tk_sieg:gib:muenze:1", "einmal:tk_sieg2:ruf:3"], "a": [{"t": "Willst du deinen Körper zurück?", "zu": "koerper"}, {"t": "Revanche, irgendwann.", "zu": ""}]},
	"verloren": {"t": "KNAPP! NEIN, WAR ES NICHT. ICH WOLLTE NETT SEIN. SIE HABEN GEGEN DAS TITELBILD VERLOREN.", "a": [{"t": "Willst du deinen Körper zurück?", "zu": "koerper"}, {"t": "Ich übe.", "zu": ""}]},
	"koerper": {"t": "DER HATTE RÜCKEN. UND ER HATTE KEINE FARBEN. HIER FRAGT MICH JEDEN TAG JEMAND, OB ICH NOCH EINMAL WILL. BEI DEN KISTEN HAT DAS NIE JEMAND GEFRAGT.", "a": [
		{"t": "Dann bleib. Ich sage Haruto Bescheid.", "zu": "bleibt"},
		{"t": "Haruto vermisst dich. Du kommst mit.", "zu": "sicher"},
		{"t": "Denk darüber nach.", "zu": ""}]},
	"bleibt": {"t": "DANKE, DASS SIE GEFRAGT HABEN. WENN SIE ZEHN SEHEN: SAGEN SIE IHM, ICH FÜHRE VIERTAUSENDZWEIHUNDERTELF ZU NULL. ER WEISS NICHT, DASS WIR SPIELEN.", "do": ["set:tk_sieben_bleibt", "quest:tk_spiel:9", "xp:160", "ruf:6"], "a": [{"t": "Er wird die Revanche wollen.", "zu": ""}]},
	"sicher": {"t": "OH. MUSS ICH?", "a": [
		{"t": "Ja.", "zu": "mit"}, {"t": "Nein. Entschuldige. Bleib.", "zu": "bleibt"}]},
	"mit": {"t": "DANN SAGEN SIE JUN BITTE GUTE NACHT. ER SCHLÄFT SONST NICHT. (Der Bildschirm wird schwarz. In deiner Hand liegt eine Kugel, die leise zählt.)", "do": ["set:tk_sieben_weg", "gib:kern7:1", "xp:60", "ruf:-6"], "a": [{"t": "(Einstecken.)", "zu": ""}]},
	"shirane": {"t": "SIE KAM MANCHMAL SPIELEN, IMMER NACHTS. SIE HAT NIE GEWONNEN UND NIE AUFGEHÖRT. ICH HABE SIE GEFRAGT, OB ICH ZEHN ETWAS SAGEN SOLL. SIE HAT MEINEN STECKER GEZOGEN. DANN HAT SIE IHN WIEDER EINGESTECKT UND SICH ENTSCHULDIGT. SIE FUHR IMMER RICHTUNG RINGBAHNHOF ZURÜCK.", "do": ["quest:tk_meister:1", "xp:60"], "a": [{"t": "Sie hat den Einschlag also überlebt.", "zu": "ueber"}]},
	"ueber": {"t": "UM EINUNDVIERZIG JAHRE. ICH ZÄHLE GERN.", "a": [{"t": "Willst du deinen Körper zurück?", "wenn": ["!tk_sieben_bleibt"], "zu": "koerper"}, {"t": "Danke, Sieben.", "zu": ""}]},
	"wieder": {"t": "NOCH EINMAL?", "a": [
		{"t": "Eine Runde.", "probe": ["flink", 7], "zu": "gewonnen", "nein": "verloren"},
		{"t": "Weißt du, was aus Dr. Shirane geworden ist?", "wenn": ["quest:tk_meister:0"], "zu": "shirane"},
		{"t": "Willst du deinen Körper zurück?", "wenn": ["!tk_sieben_bleibt"], "zu": "koerper"},
		{"t": "Heute nicht.", "zu": ""}]},
	"leer": {"t": "»BITTE MÜNZE EINWERFEN. BITTE MÜNZE EINWERFEN.« Es ist nur ein Automat.", "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
"nozomi": {
	"erst": {"t": "Die Bühne öffnet erst um Mitternacht. Es ist immer Mitternacht, also meinetwegen. Nozomi. Ich singe hier, seit mein altes Publikum ertrunken ist. Das neue klatscht höflicher.", "do": ["set:nozomi_getroffen"], "a": [
		{"t": "Darf ich auch mal?", "zu": "buehne"},
		{"t": "Kannst du Stimmen nachmachen?", "wenn": ["ab:tokio:1", "!tokio_zugang"], "zu": "stimme"},
		{"t": "Was weißt du über Herrn Okabe?", "zu": "okabe"},
		{"t": "Hals- und Beinbruch.", "zu": ""}]},
	"wieder": {"t": "Zugabe? Oder nur Durst?", "a": [
		{"t": "Darf ich auch mal?", "wenn": ["!tk_gesungen"], "zu": "buehne"},
		{"t": "Kannst du Stimmen nachmachen?", "wenn": ["ab:tokio:1", "!tokio_zugang", "!tk_stimme"], "zu": "stimme"},
		{"t": "Was weißt du über Herrn Okabe?", "wenn": ["quest:tk_miete:0"], "zu": "okabe"},
		{"t": "Sing weiter.", "zu": ""}]},
	"buehne": {"t": "(Sie reicht dir das Mikrofon mit zwei Fingern.) Es ist noch warm. Das Lied kennt jeder, den Text kennt keiner. Viel Glück.", "a": [
		{"t": "(Singen, so gut es geht.)", "probe": ["stimme", 7], "zu": "gut", "nein": "krumm"},
		{"t": "(Nicht singen. Brüllen.)", "wenn": ["max:stimme:3"], "zu": "laut"},
		{"t": "Lieber doch nicht.", "zu": ""}]},
	"gut": {"t": "Beim zweiten Refrain hört der Regen auf, oder niemand hört ihn mehr. Als du fertig bist, ist es so still, dass man den Kessel summen hört. Er summt dasselbe Lied. »Wer bist du?«, fragt Nozomi. »Und wo warst du die letzten dreißig Jahre?«", "do": ["set:tk_gesungen", "xp:120", "ruf:10"], "a": [{"t": "Unter Kabeln.", "zu": ""}]},
	"krumm": {"t": "Das war mutig. Mutig ist das Wort, das wir hier benutzen.", "do": ["set:tk_gesungen", "xp:40"], "a": [{"t": "Danke. Glaube ich.", "zu": ""}]},
	"laut": {"t": "Du triffst keinen Ton. Du triffst sie alle, gleichzeitig. Beim Refrain brüllt der halbe Markt mit, Goro schlägt den Takt auf dem Topf. »Endlich«, sagt Nozomi. »Endlich mal jemand ohne Talent und ohne Angst.«", "do": ["set:tk_gesungen", "xp:130", "ruf:12"], "a": [{"t": "ZUGABE!", "zu": ""}]},
	"okabe": {"t": "Er sitzt jeden Freitag in der ersten Reihe und weint an der falschen Stelle. Immer da, wo es um Häuser geht. Der Mann führt Buch, weißt du? Über alles. Sogar über das Weinen.", "do": ["quest:tk_miete:1"], "a": [{"t": "Dieses Buch würde ich gern lesen.", "zu": ""}]},
	"stimme": {"t": "Jede. Gib mir einen Satz. … Dr. Shirane? Die aus den Automaten? »Danke für Ihren Einkauf.« So? (Es ist genau ihre Stimme. In der Reihe hinter dir gehen drei Automaten an.) Vierzig Watt. Und ich tue es nur einmal. Ich habe schon einmal jemandem vorgesungen, er dürfe loslassen. Er hat losgelassen.", "a": [
		{"t": "Hier sind vierzig Watt.", "wenn": ["geld:40"], "zu": "abgemacht", "do": ["geld:-40"]},
		{"t": "Es ist für jemanden, der seit achtundvierzig Jahren wartet.", "probe": ["reden", 50], "zu": "abgemacht", "nein": "geld"},
		{"t": "Vergiss, dass ich gefragt habe.", "zu": ""}]},
	"geld": {"t": "Das sind sie alle, Schatz. Vierzig.", "a": [{"t": "Hier.", "wenn": ["geld:40"], "zu": "abgemacht", "do": ["geld:-40"]}, {"t": "Später.", "zu": ""}]},
	"abgemacht": {"t": "Sag ihm, er soll zum Markt hinüberhören. Ich lasse die Lautsprecher in seine Richtung drehen. Und danach reden wir nie wieder darüber.", "do": ["set:tk_stimme"], "a": [{"t": "Versprochen.", "zu": ""}]}},
"michiko": {
	"erst": {"t": "Achtung am Bahnsteig. Der Ringzug hat derzeit etwa achtundvierzig Jahre Verspätung. Wir bitten um Verständnis. … Guten Tag. Ando, Zugführerin. Bitte nicht auf der gelben Linie stehen.", "do": ["set:michiko_getroffen"], "a": [
		{"t": "Was ist mit dem Zug?", "zu": "zug"},
		{"t": "Kannten Sie Dr. Shirane?", "wenn": ["ab:tk_meister:1"], "zu": "shirane"},
		{"t": "(Von der gelben Linie treten und gehen.)", "zu": ""}]},
	"zug": {"t": "Er ist an jenem Morgen hier stehen geblieben, um acht Uhr vierzehn, mit vierhundert Fahrgästen. Meine Mutter war die Zugführerin. Die meisten sind mit Booten weiter. Sechzig sind geblieben, oder ihre Kinder. Ich bin für sie verantwortlich, bis der Zug hält. Richtig hält, an einem Bahnhof.", "a": [
		{"t": "Was fehlt ihm?", "zu": "fehlt"}]},
	"fehlt": {"t": "Ein Akku, der anzieht, und eine Weiche, die nicht seit 2049 nach links zeigt. Dann fährt er bis zum Kapselturm. Das ist eine Station. Eine Station wäre genug. Dort ist es hoch und trocken, falls einmal ein Sturm kommt.", "do": ["quest:tk_ring:1"], "a": [
		{"t": "Ich kümmere mich darum.", "zu": ""}, {"t": "Kannten Sie Dr. Shirane?", "wenn": ["ab:tk_meister:1"], "zu": "shirane"}]},
	"wieder": {"t": "Sehr geehrte Fahrgäste. Also, sehr geehrter Fahrgast.", "a": [
		{"t": "Ein Akku. Fabrikneu.", "wenn": ["quest:tk_ring:1", "!tk_akku", "hat:notzelle:1"], "zu": "neu"},
		{"t": "Diese acht Akkus könnten reichen.", "wenn": ["quest:tk_ring:1", "!tk_akku", "hat:robo_akku:1"], "zu": "warm"},
		{"t": "Akku ist drin, Weiche liegt richtig.", "wenn": ["tk_akku", "tk_weiche", "!tk_zug_faehrt"], "zu": "abfahrt"},
		{"t": "Okabes Kassenbuch. Lesen Sie das mal vor.", "wenn": ["hat:quittung:1"], "zu": "vorlesen"},
		{"t": "Was ist mit dem Zug?", "wenn": ["quest:tk_ring:0"], "zu": "zug"},
		{"t": "Kannten Sie Dr. Shirane?", "wenn": ["quest:tk_meister:1"], "zu": "shirane"},
		{"t": "Es kommt vielleicht Sturm. Können alle in den Turm?", "wenn": ["tk_zug_faehrt", "tokio_zugang", "!tokio_bereit"], "zu": "sturm"},
		{"t": "Gute Fahrt.", "zu": ""}]},
	"sturm": {"t": "Achtung, eine Durchsage. Bitte begeben Sie sich zügig, aber ohne zu rennen, in den Kapselturm. Halten Sie Ihre Kinder an der Hand, und die Roboter auch.", "do": ["set:tokio_bereit", "xp:80"], "a": [{"t": "Perfekt.", "zu": ""}]},
	"shirane": {"t": "Fahrgäste haben ein Recht auf Privatsphäre. … In Wagen drei wohnte eine Frau, die nie ausgestiegen ist, außer nachts. Sie hat jeden Morgen gefragt, ob draußen jemand für sie wartet. Ich habe jeden Morgen gesagt: Ja, seit gestern unverändert. Dann hat sie die Gardine wieder zugezogen. Sie liegt hinten, hinter dem Haufen aus Robotern.", "do": ["quest:tk_meister:1", "set:tk_grab_weiss", "xp:50"], "a": [{"t": "Danke, dass Sie es mir gesagt haben.", "zu": ""}]},
	"neu": {"t": "Mit Folie noch dran! Verzeihung. Ich habe noch nie etwas gesehen, wo noch Folie dran ist. (Sie zieht sie ab, sehr langsam, und steckt sie ein.)", "do": ["nimm:notzelle:1", "set:tk_akku", "xp:80"], "a": [
		{"t": "Die Weiche liegt auch schon richtig.", "wenn": ["tk_weiche"], "zu": "abfahrt"}, {"t": "Jetzt noch die Weiche.", "zu": ""}]},
	"warm": {"t": "Die sind noch warm. Und da steht … Sieben. Vier. (Sie schaut sehr lange auf die Neun.) Ich habe sechzig Namen in meinen Wagen. Ist das hier eine Frage, die ich stellen muss?", "a": [
		{"t": "Es sind Harutos Roboter. Sie leben noch.", "zu": "ablehnen"},
		{"t": "Nein. Fahren Sie.", "zu": "opfer"},
		{"t": "Ich nehme sie wieder mit.", "zu": ""}]},
	"ablehnen": {"t": "Dann fahren sie als Fahrgäste mit oder gar nicht. Bringen Sie sie nach Hause. Der Zug hat Verspätung. Das kennt er.", "do": ["xp:60", "ruf:4"], "a": [{"t": "Jawohl.", "zu": ""}]},
	"opfer": {"t": "Danke, dass Sie es mir nicht erklären.", "do": ["nimm:robo_akku:1", "set:tk_akku", "set:tk_robo_opfer", "quest:tk_bad:9", "ruf:-4", "tat:tk_opfer"], "a": [
		{"t": "Die Weiche liegt auch schon richtig.", "wenn": ["tk_weiche"], "zu": "abfahrt"}, {"t": "Jetzt noch die Weiche.", "zu": ""}]},
	"abfahrt": {"t": "(Sie setzt die Mütze gerade, obwohl sie gerade saß.) »Meine Damen und Herren. Der Ringzug nach Kapselturm fährt jetzt ab. Bitte zurücktreten.« Dann geht ein Ruck durch drei Wagen, und sechzig Leute, die noch nie irgendwo angekommen sind, halten sich an den Händen fest.", "do": ["set:tk_zug_faehrt", "set:tokio_bereit", "quest:tk_ring:9", "xp:300", "ruf:15", "tat:tk_zug", "ton:glocke"], "a": [{"t": "(Zurücktreten.)", "zu": "da"}]},
	"da": {"t": "Acht Uhr vierzehn. Ich habe die Uhr nicht gestellt. Sie stand da schon richtig, wir waren nur falsch. Danke. Falls je ein Sturm kommt: Von hier sind es vierzig Schritte bis in den Turm. Ich habe es ihnen allen gezeigt.", "do": ["gib:nagler2:1", "geld:80"], "a": [{"t": "Pünktlich.", "zu": ""}]},
	"vorlesen": {"t": "(Sie liest es zweimal, einmal leise.) Vierzehn Familien. Und ich habe drei davon Fahrkarten verkauft, weil sie nicht wussten, wohin. Ich könnte das durchsagen. Aber dann ist Herr Okabe weg, und der Turm hat niemanden. Was dann?", "a": [
		{"t": "Dann führt ihr ihn selbst. Sie, Hisa und Emi.", "zu": "rat"},
		{"t": "Ich überlege noch, wer es bekommen soll.", "zu": ""}]},
	"rat": {"t": "Ein Rat. Das bedeutet Protokolle. … Ich liebe Protokolle. (Es knackt in allen Lautsprechern der Stadt.) »Achtung, eine Durchsage. Herr Okabe, Kapselturm, bitte umgehend zum Ausgang. Ihre Mieter möchten sich verabschieden.«", "do": ["nimm:quittung:1", "set:tk_rat", "set:tk_okabe_weg", "set:tk_ritter_ruhig", "quest:tk_miete:9", "xp:280", "ruf:15", "tat:tk_rat"], "a": [{"t": "Schönste Durchsage des Jahres.", "zu": ""}]}},
"tk_weiche": {
	"erst": {"t": "Der Weichenkasten. Der Hebel zeigt seit 2049 nach links. Rost, Salz und achtundvierzig Jahre Meinung halten ihn dort.", "a": [
		{"t": "Das Gestänge ausbauen, reinigen, richtig herum einsetzen.", "probe": ["mechanik", 54], "zu": "gut", "nein": "nein"},
		{"t": "Mit beiden Händen und viel Anlauf.", "probe": ["kraft", 7], "zu": "gut2", "nein": "nein"},
		{"t": "Goros Schweinefett, die ganze Dose.", "wenn": ["hat:fett:1"], "zu": "fett"},
		{"t": "Noch nicht.", "zu": ""}]},
	"nein": {"t": "Der Hebel gibt ein Geräusch von sich, das man nur als Lachen bezeichnen kann.", "a": [{"t": "Warte nur.", "zu": ""}]},
	"gut": {"t": "Drei Bolzen, eine Feder, ein sehr altes Butterbrotpapier. Klack. Nach rechts.", "do": ["set:tk_weiche", "xp:110"], "a": [{"t": "Freie Fahrt.", "zu": ""}]},
	"gut2": {"t": "Etwas kracht. Du hoffst, dass es die Weiche war und nicht deine Schulter. Es waren beide. Klack. Nach rechts.", "do": ["set:tk_weiche", "xp:110"], "a": [{"t": "Freie Fahrt. Au.", "zu": ""}]},
	"fett": {"t": "Es riecht nach Sonntag. Der Hebel seufzt, wird weich, gleitet. Klack. Nach rechts.", "do": ["nimm:fett:1", "set:tk_weiche", "xp:90"], "a": [{"t": "Danke, Schwein.", "zu": ""}]},
	"danach": {"t": "Der Hebel zeigt nach rechts. Er sieht jünger aus.", "a": [{"t": "Weiter.", "zu": ""}]}},
"sato": {
	"erst": {"t": "Nicht husten, sonst behalte ich Sie hier. Sato, Arzt. Elf von den sechzig haben Aschelunge. Ich habe zwei Liegen und zu wenig von allem.", "do": ["set:sato_getroffen"], "a": [
		{"t": "Kann ich helfen?", "zu": "hilfe"},
		{"t": "Ihre Filter sehen neu aus. Und Ihre Schuhe stehen sehr ordentlich neben der Tür.", "wenn": ["quest:tk_filter:1"], "probe": ["auge", 5], "zu": "dieb", "nein": "ausrede"},
		{"t": "Verkaufen Sie etwas?", "zu": "", "do": ["laden:sato"]},
		{"t": "Ich huste woanders.", "zu": ""}]},
	"wieder": {"t": "Atmen Sie? Gut. Das ist mehr, als manche schaffen.", "a": [
		{"t": "Emi zählt ihre Filter, Doktor.", "wenn": ["quest:tk_filter:1"], "zu": "dieb"},
		{"t": "Emi legt Ihnen ab heute zwei hin. Und Kuchen.", "wenn": ["tk_spende", "!tk_sato_dank"], "zu": "dank"},
		{"t": "Kann ich helfen?", "wenn": ["!tk_geheilt"], "zu": "hilfe"},
		{"t": "Flicken Sie mich zusammen. (10 Watt)", "wenn": ["geld:10"], "zu": "flick", "do": ["geld:-10"]},
		{"t": "Können Sie mir etwas beibringen?", "wenn": ["tk_geheilt", "!tk_sato_lehre"], "zu": "lehre"},
		{"t": "Verkaufen Sie etwas?", "zu": "", "do": ["laden:sato"]},
		{"t": "Alles Gute.", "zu": ""}]},
	"ausrede": {"t": "Ordnung ist die halbe Medizin. Die andere Hälfte fehlt mir.", "a": [{"t": "Hm.", "zu": ""}]},
	"flick": {"t": "Das brennt jetzt kurz. Nein, das war gelogen. Aber es hört wieder auf.", "do": ["heile"], "a": [{"t": "Danke, Doktor.", "zu": ""}]},
	"hilfe": {"t": "Der Mann auf der linken Liege. Er heißt Ueda, er war Trompeter. Seine Lunge ist voll Asche, und meine Hände zittern zu sehr für die Kanüle. Trauen Sie sich das zu, oder haben Sie zwei Klarsaft übrig?", "a": [{"t": "Ich sehe ihn mir an.", "zu": ""}]},
	"dieb": {"t": "… Ich ziehe die Schuhe aus, damit niemand aufwacht. Und ich lasse jedem einen Filter da. Einer reicht für eine Nacht. Meine Leute hier hätten sonst gar keinen. Ich habe Herrn Okabe gebeten, dreimal. Er hat mir Hausverbot erteilt und einen Kalender geschenkt.", "do": ["quest:tk_filter:2", "xp:60"], "a": [
		{"t": "Von mir erfährt es niemand, der es nicht versteht.", "zu": "gut"}, {"t": "Stehlen bleibt Stehlen.", "zu": "ja"}]},
	"gut": {"t": "Das ist eine sehr genaue Formulierung. Danke.", "a": [{"t": "Bis später.", "zu": ""}]},
	"ja": {"t": "Ja. Und Ersticken bleibt Ersticken. Ich habe mir das nicht ausgesucht, ich habe nur sortiert.", "a": [{"t": "(Gehen.)", "zu": ""}]},
	"dank": {"t": "Kuchen? … Dann muss ich nicht mehr durchs Fenster. Ich bin zweiundsiebzig, wissen Sie, wie hoch so ein Fenster ist? Hier. Die habe ich für jemanden aufgehoben, der es verdient. Dass Sie es sind, überrascht mich selbst.", "do": ["set:tk_sato_dank", "gib:tran:2", "gib:tang:2", "ruf:3"], "a": [{"t": "Nehmen Sie die Treppe, Doktor.", "zu": ""}]},
	"lehre": {"t": "Ihre Hände sind ruhig, aber Sie halten die Luft an. Patienten merken das. Kommen Sie. Atmen, dann stechen. Nie andersherum.", "do": ["set:tk_sato_lehre", "fert:heilen:12"], "a": [{"t": "Atmen, dann stechen.", "zu": ""}]}},
"tk_liegen": {
	"erst": {"t": "Zwei Liegen unter freiem Himmel, dahinter Decken auf dem Boden, und überall ein Geräusch wie nasser Sand. Der Mann ganz links hat eine Trompete unter dem Kissen. Seine Lippen sind grau.", "a": [
		{"t": "Die Kanüle setzen.", "probe": ["heilen", 44], "zu": "gut", "nein": "nein"},
		{"t": "Ihm zweimal Klarsaft geben.", "wenn": ["hat:tran:2"], "zu": "gut2"},
		{"t": "Nur kurz die Hand halten.", "zu": ""}]},
	"nein": {"t": "Deine Hand weiß nicht weiter, und seine merkt es. »Schon gut«, sagt er. »Holen Sie lieber den Doktor.«", "a": [{"t": "(Aufstehen.)", "zu": ""}]},
	"gut": {"t": "Atmen, dann stechen. Es zischt, dann hustet er, lange und schwarz, und dann holt er Luft. Richtig Luft, bis ganz unten. Er sieht aus, als hätte ihm jemand ein Zimmer dazugebaut.", "do": ["set:tk_geheilt", "xp:150", "ruf:8"], "a": [{"t": "Langsam. Es ist genug für alle da.", "zu": ""}]},
	"gut2": {"t": "Der Klarsaft leuchtet durch seine Rippen wie eine Laterne durch Papier. Nach einer Weile wird das Geräusch leiser. »Ich hatte vergessen«, sagt er, »wie viel da hineinpasst.«", "do": ["nimm:tran:2", "set:tk_geheilt", "xp:110", "ruf:8"], "a": [{"t": "Schlafen Sie.", "zu": ""}]},
	"danach": {"t": "Ganz links übt jemand Trompete, sehr leise, mit einer Socke im Trichter.", "a": [{"t": "(Kurz zuhören.)", "zu": ""}]},
	"leer": {"t": "Zwei leere Liegen, ordentlich gemacht. Unter einem Kissen liegt eine Trompete.", "a": [{"t": "(Gehen.)", "zu": ""}]}},
"rika": {
	"erst": {"t": "Du stehst im Licht. Tsukuda. Ich zerlege Maschinen, die niemand mehr braucht, und verkaufe sie an Leute, die frieren. Wenn du mir jetzt etwas über die Würde von Robotern erzählst, gähne ich.", "do": ["set:rika_getroffen"], "a": [
		{"t": "Sie sind noch wach, wenn ihr sie zerlegt.", "zu": "wach"},
		{"t": "Wer bezahlt euch fürs Poltern im Turm?", "wenn": ["ab:tk_miete:1"], "zu": "poltern"},
		{"t": "Dann stehe ich dir eben weiter im Licht. (Kampf)", "zu": "", "do": ["kampf:ritter"]},
		{"t": "Ich gehe aus dem Licht.", "zu": ""}]},
	"wach": {"t": "Nummer Vier hat beim Ausschalten Danke gesagt. Ich weiß sehr genau, was sie tun. Ich habe es ihnen beigebracht. Ich war Shiranes Assistentin, da war ich neunzehn.", "do": ["quest:tk_meister:1"], "a": [
		{"t": "Was ist aus ihr geworden?", "zu": "shirane"}, {"t": "Und trotzdem?", "zu": "trotzdem"}]},
	"trotzdem": {"t": "Am Tag drei nach dem Einschlag gab es in Tokio noch einen einzigen vollen Akku. Den bekam Nummer zehn, damit er das Pult bewacht. Meine Mutter lag daneben, unter zwei Mänteln. Er hat sich vor ihr verbeugt. Jeden Morgen. Am fünften hat er sich vor einem Mantel verbeugt.", "a": [
		{"t": "Das war nicht seine Entscheidung.", "zu": "nicht_seine"}, {"t": "Was ist aus Shirane geworden?", "zu": "shirane"}]},
	"nicht_seine": {"t": "Nein. Es war ihre. Aber sie hatte ein Gesicht, das man nicht zerlegen kann.", "a": [{"t": "Was ist aus ihr geworden?", "zu": "shirane"}, {"t": "(Gehen.)", "zu": ""}]},
	"shirane": {"t": "Siehst du den Haufen da vorn, an den keiner geht? Dahinter liegt ein Stein, den niemand beschriftet hat, weil niemand wusste, was man draufschreibt.", "do": ["set:tk_grab_weiss"], "a": [
		{"t": "Du warst bei ihr. Bis zuletzt.", "probe": ["reden", 52], "zu": "zuletzt", "nein": "gaehnt"}, {"t": "Ich sehe nach.", "zu": ""}]},
	"gaehnt": {"t": "(Sie gähnt.)", "a": [{"t": "Verstehe.", "zu": ""}]},
	"zuletzt": {"t": "Einundvierzig Jahre Wagen drei. Ich habe ihr die Einkäufe gebracht und sie angeschrien, in dieser Reihenfolge. Sie hat gewusst, dass die Station jemanden braucht, der nie weggeht. Also hat sie den ausgesucht, der nicht fragt, und ihm gesagt, es dauert nicht lange. Danach konnte sie ihm nicht mehr ins Gesicht sehen. Er hat nicht mal eins.", "do": ["xp:90"], "a": [{"t": "Er wartet immer noch.", "zu": "wartet"}]},
	"wartet": {"t": "Dann sag es ihm doch. Ich habe es sechs Jahre lang vor. Es ist erstaunlich, wie schwer eine Axt wird, wenn man sie nicht benutzen will.", "a": [{"t": "Vielleicht sage ich es ihm.", "zu": ""}]},
	"poltern": {"t": "Aufträge sind Aufträge. Leere Kapseln prüfen, hat er gesagt. Laut, damit sich keiner erschreckt.", "a": [{"t": "Sie waren nicht leer.", "zu": "leer"}]},
	"leer": {"t": "Dann bring mir etwas Schriftliches. Ich glaube Papier. Papier hat nichts davon.", "a": [{"t": "Kommt.", "zu": ""}]},
	"wieder": {"t": "Du schon wieder. Das Licht hat dich vermisst.", "a": [
		{"t": "Etwas Schriftliches. Vierzehn Einträge.", "wenn": ["hat:quittung:1"], "zu": "buch"},
		{"t": "Ich habe es Zehn gesagt.", "wenn": ["zehn_wahr", "!tk_rika_zehn"], "zu": "gesagt"},
		{"t": "Sie sind noch wach, wenn ihr sie zerlegt.", "wenn": ["quest:tk_meister:0"], "zu": "wach"},
		{"t": "Wer bezahlt euch fürs Poltern im Turm?", "wenn": ["quest:tk_miete:1"], "zu": "poltern"},
		{"t": "Es reicht. (Kampf)", "wenn": ["!tk_ritter_ruhig", "!tk_rika"], "zu": "", "do": ["kampf:ritter"]},
		{"t": "Ich vermisse das Licht auch.", "zu": ""}]},
	"buch": {"t": "»511, Familie mit Säugling, zahlt nicht. R. T., acht Watt.« … Mir hat er Einbrecher gemeldet. Acht Watt. Nicht einmal zehn. (Sie steht auf. Es wird sehr still am Feuer.)", "a": [
		{"t": "Hör auf damit. Das genügt.", "zu": "genug"},
		{"t": "Nimm du den Turm. Du hältst ihn wenigstens warm.", "zu": "turm"},
		{"t": "Ich wollte nur, dass du es weißt.", "zu": "genug"}]},
	"genug": {"t": "Kein Poltern mehr. Und keine Akkus, die noch summen. Wir reparieren ab morgen, das wird fürchterlich, keiner von denen kann eine Schraube nach rechts drehen. Den Turm klärst du mit der Frau mit der Mütze. Ich kann keine Sitzungen.", "do": ["set:tk_ritter_ruhig", "xp:160", "ruf:6"], "a": [{"t": "Rechts ist die andere Richtung.", "zu": ""}]},
	"turm": {"t": "Ich? Freundlich wird das nicht. Jeder zahlt in Arbeit, dienstags werden Rohre geschleppt, und wer friert, bekommt eine Decke und einen Schraubenschlüssel. … Gut. Ich gehe jetzt mit Herrn Okabe über leere Kapseln reden. In seine passt genau einer.", "do": ["nimm:quittung:1", "set:tk_rika", "set:tk_okabe_weg", "set:tk_ritter_ruhig", "quest:tk_miete:9", "xp:240", "gib:beil2:1", "ruf:-2", "tat:tk_rika"], "a": [{"t": "Lass ihm die Decke mit den Enten.", "zu": ""}]},
	"gesagt": {"t": "… Und? Was hat er gemacht?", "a": [{"t": "Er ist zu ihr gegangen. Fünfhundertzwanzig Schritte.", "zu": "schritte"}]},
	"schritte": {"t": "Fünfhundertzwanzig. Ich habe sie auch gezählt. (Sie legt die Axt auf den Tisch, mit der Schneide nach unten.) Heute wird hier nichts mehr zerlegt.", "do": ["set:tk_rika_zehn", "set:tk_ritter_ruhig", "xp:140", "ruf:6"], "a": [{"t": "Gute Nacht, Rika.", "zu": ""}]},
	"herrin": {"t": "Dienstag. Rohre. Du bist ausgenommen, du bist Besuch. Diesmal.", "a": [{"t": "Ich habe es Zehn gesagt.", "wenn": ["zehn_wahr", "!tk_rika_zehn"], "zu": "gesagt"}, {"t": "Bin schon weg.", "zu": ""}]}},
"kenta": {
	"erst": {"t": "Äh. Halt. Also, wenn du willst. Ich soll aufpassen, dass niemand die Arme mitnimmt. Nimmst du Arme mit?", "do": ["set:kenta_getroffen"], "a": [
		{"t": "Was macht ihr mit denen?", "zu": "arme"},
		{"t": "Du willst gar nicht hier sein, oder?", "probe": ["reden", 40], "zu": "raus", "nein": "nein"},
		{"t": "Heute nicht.", "zu": ""}]},
	"arme": {"t": "Ich schraube sie ab. Gestern hat einer dabei meine Hand gehalten. Also, der Arm. Der war da schon gar nicht mehr dran.", "a": [
		{"t": "Du willst gar nicht hier sein, oder?", "probe": ["stimme", 5], "zu": "raus", "nein": "nein"}, {"t": "Das ist unheimlich.", "zu": "unheimlich"}]},
	"unheimlich": {"t": "Nein! Es war nett. Das ist ja das Unheimliche.", "a": [{"t": "Halt durch.", "zu": ""}]},
	"nein": {"t": "Doch, total. Super hier. (Er schaut zu Rika. Rika schaut nicht zurück. Das ist fast schlimmer.)", "a": [{"t": "Klar.", "zu": ""}]},
	"raus": {"t": "Ich wollte was mit Schrauben machen. In die andere Richtung. Stattdessen poltere ich nachts durchs Treppenhaus. Herr Okabe zahlt das, damit die Leute Angst kriegen. Ich bin gut im Poltern. Meine Mutter wohnt in 511.", "do": ["set:tk_kenta_weiss", "quest:tk_miete:1", "xp:60"], "a": [
		{"t": "Haruto am Kapselturm sucht jemanden, der Schrauben nach rechts dreht.", "wenn": ["haruto_getroffen"], "zu": "frei"},
		{"t": "Lass uns das ändern.", "zu": ""}]},
	"frei": {"t": "Haruto? Der Haruto? Der mit den Knien? Der würde mich … Sag Rika nichts. Doch, sag es ihr. Nein. Ich laufe einfach los, dann merkt sie es schon. Danke!", "do": ["set:tk_kenta_frei", "xp:120", "ruf:5"], "a": [{"t": "Lauf.", "zu": ""}]},
	"wieder": {"t": "Die Arme sind noch alle da. Ich habe dem einen eine Decke gegeben.", "a": [
		{"t": "Haruto am Kapselturm sucht jemanden, der Schrauben nach rechts dreht.", "wenn": ["haruto_getroffen", "tk_kenta_weiss"], "zu": "frei"},
		{"t": "Du willst gar nicht hier sein, oder?", "wenn": ["!tk_kenta_weiss"], "probe": ["reden", 40], "zu": "raus", "nein": "nein"},
		{"t": "Gut gemacht.", "zu": ""}]},
	"lehre": {"t": "Ich habe heute ein Knie zusammengesetzt! Es ist weggelaufen! Haruto sagt, das ist ein gutes Zeichen!", "a": [{"t": "Fang es wieder ein.", "zu": ""}]}},
"tk_grab": {
	"erst": {"t": "Arme, Rümpfe, Gesichter ohne Strom. Die Ritter werfen alles auf diesen Haufen, aber keiner nimmt etwas herunter. Dahinter siehst du, warum: ein Streifen Schotter, sauber geharkt, und ein glatter Stein. Davor eine Dose Tee und ein Namensschild, blank poliert. Dr. A. Shirane, Station 10.", "a": [
		{"t": "Das Namensschild mitnehmen.", "zu": "schild"},
		{"t": "Alles liegen lassen.", "zu": ""}]},
	"schild": {"t": "Es ist leichter, als es aussieht. Auf der Rückseite ist etwas eingeritzt, in derselben Schrift wie auf den Akkus: »Ich wollte wirklich nur kurz.«", "do": ["gib:schild10:1", "set:tk_schild", "quest:tk_meister:1", "quest:tk_meister:2", "xp:90"], "a": [{"t": "(Einstecken.)", "zu": ""}]},
	"danach": {"t": "Hinter dem Haufen der glatte Stein. Jemand hat neuen Tee hingestellt.", "a": [{"t": "(Weitergehen.)", "zu": ""}]}},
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
		{"t": "Acht Akkus. Sieben, Vier, Neun. Sie summen noch.", "wenn": ["hat:robo_akku:1"], "zu": "akkus"},
		{"t": "Sieben. Oder das, was von ihm übrig ist.", "wenn": ["hat:kern7:1"], "zu": "kern"},
		{"t": "Kennst du Rika Tsukuda?", "wenn": ["rika_getroffen", "!haruto_rika"], "zu": "rika"},
		{"t": "Was ist mit dem großen weißen?", "wenn": ["quest:tokio:0"], "zu": "zehn"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:haruto"]},
		{"t": "Kannst du mich zusammensetzen?", "zu": "flick"},
		{"t": "Schön.", "zu": ""}]},
	"akkus": {"t": "(Er legt sie nebeneinander und die Hand auf jeden einzelnen, wie man Fieber misst.) Sieben fehlt der Rest. Aber Vier. Und Neun, sie hat ihr Gesicht noch. Setz dich. Das dauert, und ich will nicht allein sein, falls es klappt.", "do": ["nimm:robo_akku:1"], "a": [{"t": "(Sich setzen.)", "zu": "wach"}]},
	"wach": {"t": "Es klappt. Nummer Vier schlägt die Augen auf, sieht Haruto an und sagt: »ENTSCHULDIGEN SIE DIE VERSPÄTUNG.« Haruto lacht so, dass ihm das Knie aus der Hand fällt.", "do": ["set:tk_robos_wach", "quest:tk_bad:9", "xp:280", "ruf:12", "tat:tk_robos", "gib:harpune2:1"], "a": [{"t": "Er hat sich nur versprochen. Er meinte: Danke.", "zu": ""}]},
	"kern": {"t": "Sieben! Komm her, mein Junge. Ich habe deinen Rücken repariert, du wirst staunen. (Er setzt die Kugel ein. Der Roboter richtet sich auf, sieht sich um und fragt: »WO SIND DIE FARBEN?«) … Das wird schon. Das wird schon wieder.", "do": ["nimm:kern7:1", "quest:tk_spiel:9", "xp:80"], "a": [{"t": "(Nichts sagen.)", "zu": ""}]},
	"rika": {"t": "Sie war die Beste von uns. Sie konnte einen Motor weinen hören. Wenn so jemand aufhört zuzuhören, wird es sehr laut in der Stadt.", "do": ["set:haruto_rika", "quest:tk_meister:1"], "a": [{"t": "Vielleicht hört sie wieder zu.", "zu": ""}]},
	"flick": {"t": "Du bist zum größten Teil weich, das ist ungewohnt. Aber es geht.", "do": ["heile"], "a": [{"t": "Danke, Haruto.", "zu": ""}]},
	"frei": {"t": "Er hat sich vor mir verbeugt und gefragt, ob er sich setzen darf. Achtundvierzig Jahre. Ich habe ihm einen Stuhl gebaut.", "a": [
		{"t": "Acht Akkus. Sieben, Vier, Neun. Sie summen noch.", "wenn": ["hat:robo_akku:1"], "zu": "akkus"},
		{"t": "Sieben. Oder das, was von ihm übrig ist.", "wenn": ["hat:kern7:1"], "zu": "kern"},
		{"t": "Kennst du Rika Tsukuda?", "wenn": ["rika_getroffen", "!haruto_rika"], "zu": "rika"},
		{"t": "Vielleicht kommt Sturm. Kannst du alle in den Kapselturm bringen?", "zu": "warnung"},
		{"t": "Verkaufst du etwas?", "zu": "", "do": ["laden:haruto"]}, {"t": "Das ist schön.", "zu": ""}]},
	"warnung": {"t": "Ich sage es den Automaten. Die reden mit jedem. In zehn Minuten weiß es die ganze Stadt, und jeder bekommt ein Getränk dazu.", "do": ["set:tokio_bereit", "xp:80"], "a": [{"t": "Perfekt.", "zu": ""}]},
	"danach": {"t": "Er sitzt am Fenster und schaut hinaus. Er sagt, er wartet nicht. Er schaut nur.", "a": [
		{"t": "Acht Akkus. Sieben, Vier, Neun. Sie summen noch.", "wenn": ["hat:robo_akku:1"], "zu": "akkus"},
		{"t": "Sieben. Oder das, was von ihm übrig ist.", "wenn": ["hat:kern7:1"], "zu": "kern"},
		{"t": "Kennst du Rika Tsukuda?", "wenn": ["rika_getroffen", "!haruto_rika"], "zu": "rika"},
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
	"sieben": {"t": "(Lange Pause.) WIR SPIELEN? … WAS SPIELEN WIR? … ICH MÖCHTE EINE REVANCHE. IST DAS ERLAUBT, WÄHREND MAN WARTET?", "do": ["set:tk_gruss", "xp:90", "ruf:3"], "a": [{"t": "Dafür ist Warten da.", "zu": ""}]},
	"gesang": {"t": "(Über das Wasser kommt eine Frauenstimme, erst ein Satz, dann ein Lied.) DR. SHIRANE? … SIE HAT NIE GESUNGEN. NICHT EINMAL, WENN SIE DACHTE, ICH SEI AUS. ABER DAS WAR SEHR SCHÖN. SAGEN SIE DER DAME, SIE DARF WIEDERKOMMEN. DAS PULT. BITTE.", "do": ["set:tokio_zugang", "quest:tokio:2", "xp:220"], "a": [{"t": "Du hast es gewusst.", "zu": ""}]},
	"wahr": {"t": "(Er nimmt das Schild mit zwei Fingern, die für Container gebaut sind.) DAS IST IHRES. ES IST SAUBER. … SIE IST ALSO NICHT IM VERKEHR STECKENGEBLIEBEN.", "do": ["nimm:schild10:1"], "a": [
		{"t": "Sie hat im Ringzug gewohnt, einundvierzig Jahre. Vor sechs Jahren ist sie gestorben.", "zu": "wahr2"}]},
	"wahr2": {"t": "DER RINGZUG. DAS SIND FÜNFHUNDERTZWANZIG SCHRITTE. ICH HÄTTE … WARUM IST SIE NICHT GEKOMMEN?", "a": [
		{"t": "Weil sie sich geschämt hat. Sie wusste, dass es lange dauert, als sie es dir sagte.", "zu": "ehrlich"},
		{"t": "Sie war krank. Sie wollte immer.", "probe": ["reden", 56], "zu": "gnade", "nein": "schuhe"}]},
	"schuhe": {"t": "SIE SEHEN AUF IHRE SCHUHE. DAS TUN MENSCHEN, WENN ES NICHT STIMMT. BITTE. ICH HABE NOCH NIE EINE ANTWORT BEKOMMEN. ICH MÖCHTE EINE RICHTIGE.", "a": [{"t": "Sie hat sich geschämt.", "zu": "ehrlich"}]},
	"ehrlich": {"t": "GESCHÄMT. (Es rechnet lange in ihm.) DAFÜR HÄTTE ICH MICH VERBEUGT. … DAS PULT GEHÖRT IHNEN. DARF ICH JETZT HINGEHEN? ICH WEISS DEN WEG NICHT. ICH WAR NOCH NIE WEG.", "do": ["set:tokio_zugang", "set:tokio_bereit", "set:zehn_frei", "set:zehn_wahr", "quest:tokio:1", "quest:tokio:2", "quest:tk_meister:9", "xp:380", "ruf:12", "tat:tk_zehn"], "a": [{"t": "Immer geradeaus. Fünfhundertzwanzig Schritte.", "zu": ""}]},
	"gnade": {"t": "KRANK. DANN HAT SIE GEWARTET WIE ICH. DANN HABEN WIR ZUSAMMEN GEWARTET. … DAS IST GUT. BITTE, DAS PULT. ICH SETZE MICH EINEN MOMENT.", "do": ["set:tokio_zugang", "set:tokio_bereit", "set:zehn_frei", "quest:tokio:1", "quest:tokio:2", "quest:tk_meister:9", "xp:280", "ruf:6"], "a": [{"t": "(Es dabei belassen.)", "zu": ""}]},
	"grab": {"t": "(Er sitzt vor dem glatten Stein. Neben ihm stehen zwei Dosen Tee.) ICH ERZÄHLE IHR, WAS AUF DEM WASSER LOS IST. ICH BIN ERST BEI 2053. ABER ICH HABE JA ZEIT.", "a": [
		{"t": "Schöne Grüße von Sieben. Es steht 4211 zu null.", "wenn": ["tk_sieben_bleibt", "!tk_gruss"], "zu": "sieben"},
		{"t": "Grüß sie von mir.", "zu": ""}]},
	"durchschaut": {"t": "SIE HABEN EINE NETTE STIMME. ABER ES IST NICHT IHRE.", "a": [{"t": "Entschuldige.", "zu": ""}]},
	"wach": {"t": "BITTE NICHT. ICH KÖNNTE SIE VERPASSEN.", "a": [{"t": "Schon gut.", "zu": ""}]},
	"luege": {"t": "DR. SHIRANE. SIE KLINGEN MÜDE. ES IST GUT, DASS SIE DA SIND. DANN DARF ICH JETZT GEHEN? … ICH WEISS, DASS SIE ES NICHT SIND. ABER ES WAR SCHÖN, ES ZU HÖREN. BITTE. DAS PULT.", "do": ["set:tokio_zugang", "quest:tokio:2", "xp:260"], "a": [{"t": "Danke, Zehn.", "zu": ""}]},
	"aus": {"t": "OH. ICH WERDE … BITTE SAGEN SIE IHR, DASS ICH … (Die Lichter gehen aus. Er steht immer noch gerade.)", "do": ["set:tokio_zugang", "quest:tokio:2", "xp:200"], "a": [{"t": "Ich sage es ihr.", "zu": ""}]},
	"wieder": {"t": "(Er verbeugt sich.) SIE SIND ES. ALSO, NICHT SIE. ABER SIE.", "a": [
		{"t": "Ich habe ihre Stimme. Hör mal.", "wenn": ["hat:tonband:1"], "zu": "band"},
		{"t": "Ich habe sie gefunden. Es ist nicht leicht.", "wenn": ["hat:schild10:1"], "zu": "wahr"},
		{"t": "Hör mal zur Nachtgasse hinüber.", "wenn": ["tk_stimme"], "zu": "gesang"},
		{"t": "Schöne Grüße von Sieben. Es steht 4211 zu null.", "wenn": ["tk_sieben_bleibt", "!tk_gruss"], "zu": "sieben"},
		{"t": "Ich muss an das Pult hinter dir.", "zu": "pult"},
		{"t": "Wie lange wartest du schon?", "zu": "lange"},
		{"t": "Bis gleich.", "zu": ""}]},
	"band": {"t": "»Danke für Ihren Einkauf. Und falls du das hörst, Zehn: Es dauert doch länger. Du musst nicht warten. Das war nie als Befehl gemeint, nur als Bitte. Geh spazieren. Schau dir für mich etwas Schönes an.«", "do": ["nimm:tonband:1", "xp:120"], "a": [{"t": "(Nichts sagen.)", "zu": "band2"}]},
	"band2": {"t": "SIE HAT GESAGT, ICH MUSS NICHT. … WOHIN GEHT MAN, WENN MAN NICHT WARTET? ICH GLAUBE, ICH FANGE MIT DEM FENSTER AN. DAS PULT GEHÖRT IHNEN. FALLS DANACH ETWAS SCHÖNES ZU SEHEN IST, SAGEN SIE MIR BITTE BESCHEID.", "do": ["set:tokio_zugang", "set:tokio_bereit", "set:zehn_frei", "quest:tokio:2", "xp:200", "gib:klinge2:1"], "a": [{"t": "Als Erstes dir.", "zu": ""}]},
	"danach": {"t": "(Nummer zehn schaut aufs Wasser.) DAS DA HINTEN IST EINE MÖWE. ICH HATTE NIE ZEIT DAFÜR.", "a": [
		{"t": "Zehn. Sie ist an dem Morgen nicht gestorben.", "wenn": ["hat:schild10:1"], "zu": "wahr"},
		{"t": "Schöne Grüße von Sieben. Es steht 4211 zu null.", "wenn": ["tk_sieben_bleibt", "!tk_gruss"], "zu": "sieben"},{"t": "Schön, oder?", "zu": ""}]}},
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
