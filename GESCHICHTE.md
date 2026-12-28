# Zero Sky: die Geschichte (verbindlich, Stand 28.12.2026, vollständig gebaut)
Ausführlich für den Nutzer: https://claude.ai/artifact/QMnoQG4nW3ye9mPswMbYp6 (Reiter Geschichte, Wege und Folgen, Akt 1). Hier steht, was beim Bauen nicht verletzt werden darf.

## Frage hinter allem
Wen darf man opfern, damit die anderen leben? Alex (2051), Tiefhall (2088) und Haus Stille (täglich) haben sie beantwortet. Die Hauptfigur ist sauber geblieben, weil sie nie jemandem nah war, und muss am Ende die Maske abnehmen.

## Wahrheit in Jahren
- 2049 September: Meteorit, Ozon zerstört. Letztes Schiff nach Tiefhall nimmt Ada Lindow mit, den Horcher nicht. Er nimmt ihr Fernrohr vom Balkon im Wedding, es steht am Teufelsberg.
- 2051: Haus Stille startet den Schirm (100.000 Drohnen) und bringt die Fäden aus. Wer sie einatmet, wird Antenne und hält den Schwarm zusammen. Das Haus braucht Menschen mit sauberer Lunge. Der Alex tauscht einen gegen Filter: Lore Krause geht anstelle ihres Mannes Heinz.
- 2059: Es wird heller, das Haus bringt mehr Fäden aus, es wird wieder dunkel (Krause: »Dit war nich die Natur«).
- 2085: Ozon geheilt. Der Horcher funkt es zwölf Jahre lang zum Mars. Ada hört ihn, der Rat verbietet die Antwort.
- 2088: Rat von Tiefhall und Haus Stille: elf saubere Menschen gegen lebende Erde für 2400. Die Boje wird gebaut.
- 2097: Elf fliegen los. Anselm (hat unterschrieben) löst die Kapseln vier Sekunden zu früh aus, damit nicht alle in Haus Stille landen. Kapseln suchen sich Stationssender, deshalb Berlin und zehn Städte. Der Absturz reißt ein Loch in den Schwarm, der Zähler springt von acht Jahren auf sieben Tage.
- Elf Stationen, elf Stühle. An jedem Pult muss jemand sitzen, dessen Lunge nicht mitsendet. Die alten Wächter sterben. Darum elf.

## Figuren mit Geheimnis
- **Abholer:** weißer Anzug mit Motoren, läuft von selbst. Darin atmet Lore Krause, 79, ohne Erinnerung. Taste B 7 (Lied aus Rosas Truhe) weckt sie. »Eins von elf« ist die Nummer des Anzugs und des Auftrags. Kommt dreimal, merkt sich Verletzungen (abh_schlauch, abh_lampe, abh_bein). Ist Lore tot (lore_tot), kommt beim nächsten Mal »Zwei von elf«: anderer Anzug, keine Erinnerung an Wunden, vorsichtiger.
- **Intendantin:** hält den Schirm, weil bei plötzlicher Öffnung die am schwersten Kranken sterben. Seit zwölf Jahren ginge es langsam. Ihre Tochter war die erste Antenne.
- **Anselm:** Verräter und Retter. Der Abholer hat ihn zuerst gefunden, seine Stimme ist der Köder auf Kanal 9 (»Nicht diesen Namen«).
- **Ada:** hat den Horcher gehört und geschwiegen. Spricht in der ersten Nachricht vom Alex in der Gegenwart.
- **Hatice:** hat den Pakt geerbt, bekommt jedes Jahr vierzig Filter.

## Regeln fürs Bauen
1. Feste Punkte: Nacht am Alex, Weg zum Teufelsberg, Rauschen, Pult, Haus Stille. Dazwischen freie Reihenfolge.
2. Jeder feste Punkt geht mit Kampf, Reden, Schleichen/Täuschen und Technik. Dazu ein Weg, der immer geht und etwas kostet.
3. Ein verlorener Bosskampf ist kein Spielende, sondern ein anderer Ort.
4. Nebenaufträge öffnen Wege in der Hauptgeschichte (Musiktruhe → Lied, Mehl → Wanda hilft, Ring → Jupp hilft).
5. Vor jeder endgültigen Entscheidung warnt jemand deutlich.
6. Folgen auch für das, was man nicht tut (Kalle).
7. Jede Folge bekommt ein Bild im Abspann (Nacht.NACHKLANG als Muster).
- Jeder darf sterben (außer Kindern), und der Hauptweg bleibt trotzdem offen: über einen Gegenstand bei der Leiche, einen Ort ohne Menschen oder einen teureren Weg. Nebenaufträge dürfen scheitern, aber nie stillschweigend hängen. Prüfung: `test/ausweg.tscn`.

## Merker aus Akt 1 (skripte/nacht.gd)
Ausgang: nacht_vertrieben, nacht_erkannt, nacht_abgewiesen, nacht_getaeuscht, nacht_versteckt, nacht_geholt, nacht_verkauft, nacht_allein. Dazu kalle_weg, kalle_verraten, kalle_versprochen, n_kalle, lore_gesehen, lore_erkannt, lore_tot, krause_weiss, krause_luege, pakt_offen, pakt_schweigen, wort_gegeben, weiss_hausstille, weiss_intendantin, weiss_elf, weiss_liste, weiss_bestellt.
Damit weiterbauen: wort_gegeben (Intendantin erinnert daran), weiss_liste (Verdacht gegen Anselm), kalle_versprochen (Kalle sitzt in Haus Stille), Handschuh (Lore fragt danach).

## Gebaut: Akt 2 bis 4 und die Welt (28.12.2026)
- **Akt 2** (`akt2.gd`, Reihenfolge frei): Großmutter am Brandenburger Tor (gm_freund, gm_kalt, gm_tot, gm_waisen), Kiel auf der Oberbaumbrücke (kiel_bleibt, kiel_ab, kiel_tot, kiel_macht, kiel_geliefert; danach vierzehn_alex oder vierzehn_neu), Ida unter der Kuppel (ida_frei, ida_schlaeft, ida_tot, ernte_tot, lampen_da).
- **Akt 3** (`akt3.gd`): Rauschen nach zwei Prüfungen oder am Teufelsberg (rs_*, daempfer), Adas Brief in der Kapsel, Anselm in der zweiten Glocke (anselm_mit mit _verraten/_gedeckt, anselm_dort, anselm_tot, anselm_gegangen), Abholer auf dem Wrack (lore_frei, ab2_*), Angebot der Intendantin (angebot_ja, angebot_nein, angebot_luege).
- **Akt 4** (`akt4.gd`): Zwischen Entscheidung und Hebel steht der Chor (chor_frei, _aus, _tot, _in_dir, _umgangen; frequenz). Wer langsam öffnet, bestimmt, wer sitzen bleibt (stuhl_*). Drei weitere Wege durch den Störgürtel: weg_tunnel, weg_vesna, weg_ida.
- **Mannschaft** (`crew.gd`): in acht Städten jemand (x_da, x_mit, x_bleibt, x_geholt, x_weiss), Jaro tot in Kairo, Anselms leere Kapsel in Paris. Wer mitkommt, hilft in Haus Stille. Wer bleibt, sitzt freiwillig am Pult.
- **Haus Stille sucht mit** (`Crew.haus_sucht`): Wer die Orte verraten hat, verliert ab der zweiten Station bei jeder Entscheidung jemanden. Meldungen nach drei und sechs Stationen (`Haus.ruft`), der Abholer auf dem Flügel (`e_weiss` in reise.gd).
- **Haus Stille** (`haus.gd`, Karte `hausstille`): erreichbar ab sechs entschiedenen Stationen oder vier Mitreisenden. Die zehn Hebel gelten nur, wenn das Haus sie gelten lässt. Wege: klingeln, Dach, Wäscherei, Anzug, Sturm; mit der Intendantin reden (Zahl, Löffel, Platz), ihre Tochter Klara wecken (Ton des Chors, Ivo, zuhören, belüften). Enden: haus_auf, haus_langsam (braucht acht Freiwillige), haus_zu, haus_leitung; dann Funk nach Tiefhall (funk_*), wer den Storch fliegt (flug_*), was aus dir wird (ich_*).

## Offen
Weltstädte und Haus Stille haben keine Sprachausgabe.
