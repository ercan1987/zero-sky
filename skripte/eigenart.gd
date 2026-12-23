class_name Eigenart extends RefCounted
## Antworten, die nur bestimmte Figuren haben: sehr kluge, sehr schlichte, sehr starke, geschickte. Werden in die Gespraeche eingesetzt.
## {person: {"an": {knoten: [antworten]}, "neu": {knoten: {...}}}}
const DAZU := {
	"hatice": {"an": {"himmel": [
			{"t": "Himmel auf. Viel hell. Viel heiß. Kugel gut.", "wenn": ["max:kopf:2"], "zu": "schlicht"}]},
		"neu": {"schlicht": {"t": "… Weißt du, wie viele Leute mir das heute schon erklären wollten? Mit Diagrammen? Das ist die erste Fassung, die ich weitersagen kann.", "a": [{"t": "Kugel gut.", "zu": "ueberzeugt"}]}}},
	"wache": {"an": {"erst": [
			{"t": "(Am Posten vorbeigehen, als wäre man ein Stück Nebel.)", "probe": ["schleichen", 46], "zu": "nebel", "nein": "nein"}]},
		"neu": {"nebel": {"t": "Hab ich was gehört? Nee. Nur Nebel. Dicker Nebel, mit Stiefeln. (Er dreht sich wieder um.)", "do": ["set:bruecke_frei", "xp:70"], "a": [{"t": "(Weiter Nebel sein.)", "zu": ""}]}}},
	"vesna": {"an": {"juno": [
			{"t": "(Zum Käfig gehen und die Stäbe auseinanderbiegen.)", "wenn": ["min:kraft:7"], "probe": ["kraft", 8], "zu": "biegen", "nein": "biegen_nein"},
			{"t": "Bei hundertzwanzig fehlt mir der Mengenrabatt. Sechzig, und du bist ein hungriges Maul los.", "wenn": ["geld:60"], "probe": ["handeln", 45], "zu": "frei", "nein": "glaubt_nicht", "do": []}]},
		"neu": {"biegen": {"t": "Das waren Brückenstäbe. Die haben einen Einschlag ausgehalten. … Nimm sie mit. Und wenn du je Arbeit suchst: Bei mir bekommt man Nudeln.", "do": ["set:juno_frei", "quest:juno:9", "xp:180"], "a": [{"t": "Danke, ich habe schon gegessen.", "zu": ""}]},
			"biegen_nein": {"t": "(Die Stäbe geben nicht nach. Deine Schulter gibt ein bisschen nach.) Hübsch. Machst du das noch mal für die da hinten? Die haben nicht hingesehen.", "a": [{"t": "Reden wir weiter.", "zu": "juno"}]}}},
	"linh": {"an": {"wieder": [
			{"t": "Ihre Naht am linken Arm ist entzündet. Darf ich?", "wenn": ["!linh_arm"], "probe": ["heilen", 38], "zu": "arm", "nein": "arm_nein"}]},
		"neu": {"arm": {"t": "Finger weg, das ist … Oh. Das zieht ja gar nicht. Wer hat Ihnen das gezeigt? Niemand hier sieht nach mir. Alle denken, Ärzte wachsen von allein wieder zu.", "do": ["set:linh_arm", "gib:tran:2", "xp:70"], "a": [{"t": "Tun sie nicht.", "zu": ""}]},
			"arm_nein": {"t": "Das ist keine Entzündung, das ist mein Ellbogen.", "a": [{"t": "Ah.", "zu": ""}]}}},
	"maeve": {"an": {"wieder": [
			{"t": "Wasser unten. Vance oben. Vance böse.", "wenn": ["max:kopf:2", "!maeve_schlicht"], "zu": "schlicht"},
			{"t": "Lass mich mal mit runter. Ich halte die Luft an.", "wenn": ["!maeve_tauch"], "probe": ["kraft", 7], "zu": "tauch", "nein": "tauch_nein"}]},
		"neu": {"schlicht": {"t": "Dafür habe ich vierzig Seiten Grundbuch gebraucht. Setz dich zu uns, wir haben Tee, und du bekommst das große Kissen.", "do": ["set:maeve_schlicht", "ruf:6", "gib:tee:2", "xp:60"], "a": [{"t": "Kissen gut.", "zu": ""}]},
			"tauch": {"t": "Vier Minuten zehn, ohne Flasche. Bist du sicher, dass du kein Pfeiler bist? Hier, das lag unten neben einem Schreibtisch. Wer es verloren hat, vermisst es seit 2049 nicht mehr.", "do": ["set:maeve_tauch", "gib:leucht:10", "geld:60", "ruf:4", "xp:90"], "a": [{"t": "(Wieder atmen.)", "zu": ""}]},
			"tauch_nein": {"t": "Neunzehn Sekunden. Mein Hund kann einundzwanzig.", "a": [{"t": "Guter Hund.", "zu": ""}]}}},
	"sterling": {"an": {"wieder": [
			{"t": "Dreihundert? Der Griff ist abgebrochen, und sie summt. Ich nehme sie für hundert, aus Mitleid.", "wenn": ["geld:100"], "probe": ["handeln", 56], "zu": "feilsch", "nein": "feilsch_nein"}]},
		"neu": {"feilsch": {"t": "Aus Mitleid! Das ist mein Satz! Den habe ich erfunden! … Hundert. Hier ist die Plombe. Bitte gehen Sie, bevor meine Eintreiber sehen, dass ich schwitze.", "do": ["geld:-100", "set:newyork_zugang", "quest:newyork:2", "xp:260"], "a": [{"t": "Ihr Lächeln verrutscht.", "zu": ""}]},
			"feilsch_nein": {"t": "Das Summen ist ein Ausstattungsmerkmal. Dreihundert.", "a": [{"t": "Schade.", "zu": ""}]}}},
	"pip": {"an": {"wieder": [
			{"t": "Wetten, ich treffe von hier aus die große Glocke?", "wenn": ["!pip_raeumt"], "probe": ["schiessen", 58], "zu": "schuss", "nein": "schuss_nein"}]},
		"neu": {"schuss": {"t": "(Ein Knall, dann lange nichts, dann ein Ton, so tief, dass die Fische stehen bleiben.) … Um was haben wir gewettet? Um alles? Ich sage immer um alles! Also gut. Sie räumen meine Tube, ich halte mein Wort. Ein König steht dazu.", "do": ["set:pip_raeumt", "xp:150"], "a": [{"t": "Sagen Sie Imogen, das war ich.", "zu": ""}]},
			"schuss_nein": {"t": "Das war eine Möwe. Die letzte, glaube ich.", "a": [{"t": "Sie lebt noch.", "zu": ""}]}}},
	"odile": {"an": {"wieder": [
			{"t": "Ihr Gardist an der Treppe hat Fieber. Der fällt gleich um.", "probe": ["heilen", 46], "zu": "fieber", "nein": "fieber_nein"},
			{"t": "Licht. Alle. Jetzt.", "wenn": ["max:stimme:2", "!odile_kurz"], "zu": "kurz"}]},
		"neu": {"fieber": {"t": "(Du fängst ihn auf, legst ihn hin, setzt einen Verband. Als er die Augen aufmacht, lacht er dich an.) Sie haben nicht nach seiner Nummer gefragt. … In vierzig Jahren hat das hier niemand vergessen zu fragen. Fahren Sie. Eine Fahrt. Ich trage es unter Medizin ein.", "do": ["set:paris_zugang", "quest:paris:2", "xp:240", "ruf:8"], "a": [{"t": "Er braucht zwei Tage Ruhe.", "zu": ""}]},
			"fieber_nein": {"t": "Er hat kein Fieber. Er ist verliebt. Das steht in der Akte.", "a": [{"t": "Mein Fehler.", "zu": ""}]},
			"kurz": {"t": "Das ist der kürzeste Antrag, den ich je bekommen habe. Abgelehnt. Aber ich habe ihn abgeheftet. Unter: schön.", "do": ["set:odile_kurz", "ruf:3", "xp:40"], "a": [{"t": "Gut.", "zu": ""}]}}},
	"cemal": {"an": {"wieder": [
			{"t": "Armdrücken. Um den Schlüssel.", "wenn": ["!hat:schl_rot:1", "!versoehnt", "!cemal_arm"], "probe": ["nahkampf", 54], "zu": "arm", "nein": "arm_nein"}]},
		"neu": {"arm": {"t": "(Der Tisch ächzt. Zwei Fährgäste halten ihn fest. Dann liegt sein Handrücken auf dem Holz.) Der gute Arm. Der, mit dem ich anlege. Nimm den Schlüssel. Und sag Defne, ich hätte dich gewinnen lassen.", "do": ["set:cemal_arm", "gib:schl_rot:1", "xp:120"], "a": [{"t": "Haben Sie ja auch.", "zu": ""}]},
			"arm_nein": {"t": "Einundvierzig Jahre Steuerrad, mein Kind. Trink einen Tee, dann spürst du die Finger wieder.", "a": [{"t": "Welche Finger?", "zu": ""}]}}},
	"sphinx": {"an": {"erst": [{"t": "Weiß nicht.", "wenn": ["max:kopf:2"], "zu": "weissnicht"}], "wieder": [{"t": "Weiß nicht.", "wenn": ["max:kopf:2"], "zu": "weissnicht"}]},
		"neu": {"weissnicht": {"t": "ICH HABE NOCH GAR NICHT GEFRAGT. … VIERHUNDERTELF PERSONEN SIND GEKOMMEN. ALLE WUSSTEN ES. SIE SIND DIE ERSTE, DIE ES NICHT WEISS. DAS IST DIE RICHTIGE ANTWORT AUF ALLE DREI FRAGEN. DAS PULT.", "do": ["set:kairo_zugang", "quest:kairo:2", "xp:300"], "a": [{"t": "Gut.", "zu": ""}]}}},
	"karim": {"an": {"wieder": [
			{"t": "Ich möchte eine Gruppe anmelden. Zweihundert Personen, sie stehen schon vor der Tür.", "probe": ["handeln", 58], "zu": "gruppe", "nein": "gruppe_nein"}]},
		"neu": {"gruppe": {"t": "ZWEIHUNDERT. OHNE GEPÄCK. MIT KINDERN? MIT KINDERN. ICH HABE FÜR GRUPPEN EINEN SEHR GUTEN PREIS. ER LAUTET: BITTE. … SIE SIND DIE REISELEITUNG? DANN BENÖTIGEN SIE SELBSTVERSTÄNDLICH ZUGANG ZUM LICHT.", "do": ["set:dubai_zugang", "set:dubai_bereit", "set:dubai_wasser", "set:bots_aus", "quest:dubai:2", "xp:280"], "a": [{"t": "Frühstück ab sieben.", "zu": ""}]},
			"gruppe_nein": {"t": "FÜR GRUPPEN BENÖTIGE ICH EINE ANZAHLUNG UND EIN ÜBERZEUGENDES LÄCHELN.", "a": [{"t": "Ich übe.", "zu": ""}]}}},
	"rao": {"an": {"wieder": [
			{"t": "Ihre Backe ist dick. Machen Sie mal auf.", "wenn": ["!mumbai_zugang"], "probe": ["heilen", 50], "zu": "zahn", "nein": "zahn_nein"}]},
		"neu": {"zahn": {"t": "(Ein kurzer Ruck. Rao macht ein Geräusch, bei dem im halben Viertel das Licht flackert.) Weg? Weg! Elf Jahre! Elf Jahre habe ich jeden angeschrien, der gelacht hat! Nehmen Sie Ihre Station, nehmen Sie eine Lampe, nehmen Sie zwei!", "do": ["set:mumbai_zugang", "quest:mumbai:2", "xp:260", "ruf:5"], "a": [{"t": "Bis morgen nichts Heißes.", "zu": ""}]},
			"zahn_nein": {"t": "Das war der falsche! DAS WAR DER GUTE!", "a": [{"t": "(Den Zahn zurückgeben.)", "zu": ""}]}}},
	"shen": {"an": {"wieder": [
			{"t": "Arm dran. Arm gehört Mensch.", "wenn": ["max:kopf:2", "!shanghai_zugang"], "zu": "schlicht"},
			{"t": "(Unbemerkt am Tisch vorbei und den Handabdruck selbst registrieren.)", "wenn": ["!shanghai_zugang"], "probe": ["schleichen", 58], "zu": "leise", "nein": "leise_nein"}]},
		"neu": {"schlicht": {"t": "Das ist juristisch … nicht einmal falsch. Ich habe elf Anwälte. Keiner von ihnen hat je so einen kurzen Satz gesagt. Gehen Sie an Ihr Pult. Ich muss kurz sitzen.", "do": ["set:shanghai_zugang", "quest:shanghai:2", "xp:280", "ruf:8"], "a": [{"t": "Arm gut.", "zu": ""}]},
			"leise": {"t": "Als sie den Kopf hebt, stehst du wieder genau da, wo du vorher standest. Auf dem Bildschirm hinter ihr steht dein Name. »Ist etwas?«, fragt sie.", "do": ["set:shanghai_zugang", "quest:shanghai:2", "xp:240"], "a": [{"t": "Nein. Schöner Tag.", "zu": ""}]},
			"leise_nein": {"t": "Der Fußboden ist geliehen. Er quietscht im Auftrag der Gesellschaft.", "a": [{"t": "Fassen wir uns kurz.", "zu": ""}]}}},
	"onca": {"an": {"wieder": [
			{"t": "(Tanzen. Richtig.)", "wenn": ["!onca_freund", "min:flink:7"], "zu": "tanz"},
			{"t": "(Tanzen. Falsch, aber mit allem.)", "wenn": ["!onca_freund", "max:flink:2"], "zu": "tanz2"}]},
		"neu": {"tanz": {"t": "Ohne Musik! Du hast ohne Musik angefangen, und jetzt höre ICH sie auch! Hier, der Riemen, nimm ihn, hör bloß nicht auf!", "do": ["gib:riemen:1", "set:onca_freund", "xp:170", "ruf:8"], "a": [{"t": "(Nicht aufhören.)", "zu": ""}]},
			"tanz2": {"t": "Das … das ist kein Tanz, das ist ein Unfall mit Ansage. Aber du schaust dabei nicht nach unten. Weißt du, wie selten das ist? Nimm den Riemen. Und fall nicht ins Wasser.", "do": ["gib:riemen:1", "set:onca_freund", "xp:150", "ruf:6"], "a": [{"t": "(Verbeugen. Umfallen.)", "zu": ""}]}}}}
