# Zero Sky: Stand (28.12.2026)

Online: https://ercan1987.github.io/zero-sky/ (Pages baut `docs/` auf `main`, dauert etwa 7 Minuten).
Bauen: `GODOT=/pfad/zu/godot sh web/bauen.sh`, bei geaenderten Staedten oder Stimmen vorher `FASSUNG` in `skripte/pakete.gd` erhoehen.

## Rueckmeldung vom 27.12. und was daraus wurde
| Punkt | Stand |
|---|---|
| Gegner verschwinden im Kampf | behoben: Fliehende rennen wirklich weg (`karte.lass_verschwinden`), Kaempfer in Haeusern bleiben sichtbar (`_kampfhaus`), Pfeile am Bildrand (`hud._rand`). Test: `bot -- flucht` |
| Rechtsklick wie in Fallout | `blick.gd` (Texte, Taten, Stehlen), `blickmenue.gd` |
| Richtige Karte | `fahrkarte.gd` (Fahren, Dunst, Entdecken), `spree.gd` (17 Fundorte, 12 Begegnungen, Stoerguertel), Bild aus `werkzeuge/reisekarte/karte.py` |
| Drang zu sammeln | `ausbau.gd` (Material, Anzug/Waffen/Boot, Toves Liste, Streuung), `fund.gd`, Werkbank in `tasche.gd`, Icons aus `werkzeuge/reisekarte/icons.py` |
| Kein Durchrutschen | Boot erst nach Hatice; Teufelsberg nur mit Kennung und Abschirmung (`Spiel.guertel_frei`); Horcher redet erst ueber den Himmel, wenn alle gewarnt sind; Kapitel 2 im Titel erst nach Berlin (`Spiel.welt_offen`) |
| Geschichte flach, keine Bosse | Freigegeben am 27.12. mit Auftrag: Heldenreise nach Campbell, viele Wege, in sich schlüssig. Verbindlich: `GESCHICHTE.md`. Am 28.12. komplett gebaut: Akt 1 bis 4, Mannschaft in den Weltstädten, Haus Stille mit allen Enden |

## Spuren fuer die neue Geschichte
`kapseln_von_hand` (Flugschreiber), `elf_erwartet`, `elf_am_dreizehnten` (Zaehldrohne), `faeden_hinauf` (Charite), `boje_gemeldet`/`boje_offen`, `kanal9_warnung`/`kanal9_nah` (Anselm), dazu `kinder_mars`, `ring_dunkel`, `zahn_leer`, `taucherin_frei`.

## Akt 1: die Nacht am Alex
`skripte/nacht.gd` enthält alles: Fragen an die Leute, Boot an der Kette, die Nacht, Taucherglocke, Morgen, Nachklang, Helfer. `skripte/boss.gd` die Kampfregeln (Rücken ungeschützt, Schlauch kappen, Lampe, dreimal gezogen = mitgenommen). Dunkelheit: `shader/nacht.gdshader`. Alte Spielstände ohne Merker `akt1` behalten ihr Boot. Schlafen am Alex löst die Nacht aus. Andere Sprecher im selben Gespräch: Knoten mit `"wer"` und `"bild"`, Namen in `Nacht.SPRECHER`.
Tests: `bot -- nacht` (alle Ausgänge), `nachtfall` (Niederlage), `nachtkampf` (Siegquoten), `nachtbilder` (xvfb).

## Akt 2 bis 4, Mannschaft, Haus Stille
`akt2.gd`, `akt3.gd`, `akt4.gd`, `crew.gd`, `haus.gd` enthalten Texte, Merker und Ablauf (Wirkung `akt:<Nummer>:<was>` ruft `AktN.tu`). `bosse.gd` hat die Regeln der großen Kämpfe: Spiegel wirft zurück und Beine brechen (Großmutter), brennende Brücke (Kiel), drei Lampen (Ida), nur der Solist ist verwundbar (Chor), blinde Anzüge und Orgelpfeifen (Haus).
Figurendaten stehen in `alexander.gd` (`AKTLEUTE`, `CREWORT`, `HAUSLEUTE`), weil der Paketbau ohne Spielzustand läuft. Große Gegner liegen im Paket `alex`, die Mannschaft in ihrer Stadt, dazu alles für `hausstille`.
Neu im Zustand: `Spiel.rauschen` (0 bis 100), Bedingungen `min:rauschen:n`, `min:freiwillige:n`, Wirkung `rausch:n`.
Tests: `bot -- akte [tor|kiel|ida|rauschen|chor]`, `bot -- hausende [wege]`, `bot -- bosse [gruppe]` (Siegquoten), Bilder `bot -- aktbilder [berlin|haus|crew stadt]`. Nicht zusammen mit den Stimmen laufen lassen, der Speicher reicht nicht für beides.

## Wenn jemand stirbt, der gebraucht wird
`skripte/ausweg.gd` rechnet aus, was ohne bestimmte Leute noch erreichbar ist (alle Gespräche, Kisten, Kämpfe, 15 bis 60 ms). `Spiel.pruefe_auftraege` lässt nach jedem Tod, bei jeder Annahme und beim Laden genau die Aufträge scheitern, die mit der Person noch gingen und ohne sie nicht mehr. `Spiel.stumme()` = Tote plus alle an einem Ort, an dem es durch den Spieler Tote gab.
`skripte/nachlass.gd`: Schlüsseldinge liegen bei der Leiche (automatisch aus den Dialogen, dazu Dienstplan und Bootsschlüssel), `WISSEN` und `FOLGE` geben, was man dadurch weiß. Der Abspann überspringt Sätze über Tote (`nennt_tote`).
Notausgänge: Schlafen in der Kapsel, Wachbuch am Funkturm (Kennung ohne Menschen), Hochbeet (Erde ohne Edda), Stationspult mit Gewalt (`Spiel.aufbrechbar`, nur nach einem Mord in der Stadt).
**Pflicht bei jedem neuen Akt:** `test/ausweg.tscn` muss `AUSWEG Fehler: 0` melden, dazu `bot -- tode`. Wirkungen, die nur im Programm stehen, in `Ausweg.SONST` nachtragen.

## Durchsuchen, Untersuchen, Stehlen (Fassung 22)
| Was | Wo |
|---|---|
| Wo welches Möbel steht, mit Bildmaske | `karten/*.moebel`, gebaut mit `werkzeuge/moebel` (`stadt.sh`, `klein.sh`, `packen.py`; 20 s je Stadt, kein neues Rechnen der Bilder) |
| Laden, Treffer, Umriss, Safes verteilen | `skripte/moebel.gd` |
| Inhalt, Schlösser, Verstecke, Besitz, Zeugen, Folgen | `skripte/beute.gd` |
| Beobachtungen je Art und Stadt | `skripte/schau.gd` |
| Hinweise, Rätsel, Geschichten an bestimmten Möbeln | `skripte/merkwuerdig.gd` (Liste `L`, einfach ergänzen) |
| Fragen, die erst durch Hinsehen auftauchen | `skripte/genau.gd` |
| Menü und Taten | `skripte/blick.gd`, `skripte/blickmenue.gd`, `skripte/zahlenschloss.gd` |
| Sprechblasen | `skripte/sprechblase.gd`, Aufruf `karte.sage(figur, text)` |

Regeln: Rot heißt, ein lebender Anwohner im selben Haus (draußen im Umkreis) hätte etwas dagegen. `Beute.bemerkt` rechnet je Person aus Blickrichtung, Entfernung, Licht und Schleichwert. Erwischt: erst Warnung, dann Kampf (`Kampf.wehre_dich`); Banden sofort. Zustand: `Spiel.moebel`, `reste`, `ertappt`, `notizen`.
Die Losung für den Teufelsberg gibt es jetzt auch aus drei Notizen am Alex.
Tests: `bot -- suchen [ort]`, `bot -- mut [ort]` (wer kämpft, flieht oder untätig ist), Bilder `bot -- suchbilder [ort]`.

## Anziehen, Schadensarten, Inventar (Fassung 23)
- `skripte/tracht.gd`: sechs Plätze (Kopf, Gesicht, Körper, Arme, Beine, Rücken), 28 Kleidungsstücke, vier Bauarten mit Satzvorteil ab drei Teilen, vier Schadensarten (Hieb, Durchschlag, Hitze, Strom), Traglast, Panzerung der Gegner, Händlerware, Beute. `Spiel.tracht`, `Spiel.waffe2`, `Spiel.guertel` (Tasten 5 bis 7), Q tauscht die Hände.
- `skripte/inventar.gd` ist das Fenster (Ziehen, Klick, Rechtsklick), `skripte/guertelknopf.gd` der Gürtel in der Leiste. Marsanzug ist immer darunter (Schutz 1/1/2/2).
- An der Figur sichtbar: `werkzeuge/figuren/ruestung.py` (Hüllen um die echte Figur) + `ruestung_teile.py` (die Stücke) → `werkzeuge/tracht_import.gd` → `strippe3d/t/*.res`; Bilder für die Tasche: `test/kleider.tscn -- symbole`, dann `werkzeuge/symbole.py /tmp/sym`. Kratzer und Schmutz rechnet der Shader (`verschleiss`). Im Browser kommt alles als Paket `kleider.stadt` nach.
- Bosse haben dafür mehr Leben und Schaden: `Daten.BOSS_MASS`, gemessen mit `bot.tscn -- bosse <gruppe>`.

## Waffenarten, Wurfsachen, Umbauten (Fassung 24)
- `skripte/waffen.gd` (Klasse Waffen): sieben Arten mit je drei Güten (21 Waffen). `ART` = was die Art von selbst kann und ihr besonderer Angriff (Taste 3, ersetzt „Lähmen“): Umwerfen, Schlitzen, Lähmen, Spalten, Salve, Einholen, Flammen. `akt()` liefert die Waffe in der Hand mit Umbau, `schaden()` mit Ausbau. Immer diese benutzen, nicht `Daten.GEGENSTAENDE[Spiel.waffe]`.
- Umbauten: einer von zweien je Waffe an der Werkbank, gespeichert in `Spiel.ausbau["u_<waffe>"]` („a“ oder „b“). Preise `UMBAUPREIS`.
- Wurfsachen (art „wurf“): Rauchdose, Brandflasche, Schockkugel, Nadelbüchse, Fangnetz. Werfen über Gürtel (5 bis 7) oder Tasche, 3 AP, 7 Felder. `Kampf.wurf` = in der Hand, `wirf()`, `platzt()`, `rauch` wie `feuer`. Leute mit Erfahrung werfen einmal je Kampf selbst (`_wirft_was`). Zwei Stück je Bau an der Werkbank (`REZEPTE`).
- Wirkungen am Ziel stehen in `Figur.zonen`: blut, liegt, fest (eine Runde nicht umzuwerfen), netz, spalt, entw.
- Klingen von hinten doppelt, aus dem Schleichen dreifach (nicht bei Bossen).
- Modelle: `werkzeuge/figuren/waffen_teile.py` → `tracht_import.gd` → `strippe3d/t/<g>_w_<id>.res`, liegen im Paket `kleider.stadt`. Bilder: `test/kleider.tscn -- waffensymbole`, dann `werkzeuge/symbole.py`; Ansicht `-- waffen m <0|1> <0..3>`. Die Wurfsachen werden nur für die Bilder gebraucht und danach aus `strippe3d/t` gelöscht.
- `werkzeuge/figuren/gewichte.py` hat 59 Punkte am Marsanzug geheilt, die beim Zielen als Stofffetzen mitflogen. `roh3d/` liegt nicht im Repo.
- Balance: `bot.tscn -- messen` misst Runden bis zum Sieg je Waffe gegen Übungsgegner. Bosse sind mit voller Keramik noch zu leicht, das kommt mit den Stufen.
- Stürzt Godot unter xvfb mit „signal 4“ ab: `rm -rf ~/.cache/mesa_shader_cache*` (Speicher von einem anderen Prozessor).

## Stufen, Talente, Implantate (Fassung 25)
- **Stufen** bis 50 (`Spiel.HOECHSTE`, `xp_bis` = 24s²+76s, zusammen rund 61.000 Erfahrung; gründliches Spielen aller Städte reicht dafür). Je Stufe 8 + Cortex/2 Punkte und 4 Leben (ab 20 nur 3), jede dritte ein Talent, jede fünfte ein Attributpunkt.
- **Talente**: `skripte/talente.gd`, drei Bäume (Körper, Klinge und Schuss, Kopf) mit je 6 frühen, 5 mittleren und 4 späten. Gelernt in `Spiel.gelernt`, frei in `Spiel.lern_offen`. Wirkung wird dort abgefragt, wo sie passiert (`Talente.hat("…")` in kampf, spiel, tracht, waffen, beute, blick). Einmal je Kampf: `Kampf._einmal`. Menschenkenner: `VERSCHWEIGT` und `folge()`.
- **Implantate**: `skripte/implantate.gd`. Ding „i_<Kennung>“ in der Tasche, eingesetzt in `Spiel.talente` (alter Name). Bei Dr. Voss oder Dr. Lin (`einbau.gd`, Dialogwirkung „einbau:<wer>“) oder selbst mit Risiko. Plätze 3 + Kraft/3. Quellen: Händler (`WARE`), Verdienst (`LOHN`), selten Tresore. Das erste sucht man sich weiter beim Figurenbau aus.
- **Gegner wachsen mit** (`Kampf._staerke`, einmal je Figur): Berlin bis Stufe 24, Welt ab Stufe 15, Haus Stille ab 22.
- Fenster: `bogen.gd` (Taste C) mit Werte, Talente, Implantate. Alte Spielstände werden beim Laden umgestellt (`Spiel.laden`).
- Messwerte: `bot.tscn -- bosse <name>` und `-- bandenkampf [15|30|45]`. Passend ausgerüstet gewinnt man gegen Großmutter und Kiel 4 bis 5 von 6, gegen den zweiten Abholer immer, im Haus Stille leise fast immer und laut fast nie. Unpassend ausgerüstet fast nie.
- Bilder: `werkzeuge/figuren/implantat_teile.py`, dann `kleider.tscn -- waffensymbole i`, danach `strippe3d/t/*_w_i_*` löschen.

## Nachbesserung (Fassung 26)
- Zweiter Abholer (`boss.gd`: `gelernt`, `_entladung`): dreht sich nach jedem Treffer in den Rücken um, lädt ab zwei Dritteln Kraft den Anzug auf und entlädt ihn einen Zug später im Umkreis von 3 Feldern. Angekündigte Schläge (auch der Spiegel der Großmutter) leuchten am Boden rot.
- Haus Stille: Eine getroffene Orgelpfeife heult und lockt die Anzüge zu sich statt zum Schützen.
- Pfützen: `karten/pfuetzen.json` aus `werkzeuge/stadt/nass.py` sagt je Großstadt, welche Felder nass gemalt sind. `Karte.nass(z)`: Strom läuft hindurch, Feuer geht aus, sie bremsen nicht. Dubai ist trocken.
- Tests: `angriff <Teil> 8` (Teile 0 bis 7), `pfuetzen` (Bild mit rosa Feldern), `bosse abholer2 weich` (weicht der Entladung aus), `aktbilder ab2`.

## Als Nächstes
1. Das Konzept „Zero Sky: Inventar und Kampfsystem“ (https://claude.ai/artifact/4ZwHPtDU3roNPPYYM84uve) ist vollständig gebaut (Fassungen 23 bis 25, Nachbesserung 26).
2. Berliner Stimmen fertig aufnehmen, es fehlt nur noch der Erzähler: `aufnehmen.py erz` (`werkzeuge/stimmen/aufnehmen.py <Sprecher…>`, setzt fort, wo es aufgehört hat; gut 1 Minute je Satz). Danach `test/stimmen.tscn`, bauen.
3. `docs` belegt rund 865 MB, GitHub Pages erlaubt etwa 1 GB. Vor Stimmen für die Weltstädte Platz schaffen.

## Tests
`godot --headless --path . res://test/bot.tscn -- <spree|flucht|enden|alexplatz|kampf|angriff|umzug|altstand|reisen|platz tokio|welt>`, Bilder mit `spreebilder` (xvfb, nach /tmp/bilder), `tracht` prüft Kleidung und Inventar, `waffen` (Bilder: `waffenbilder`) alle Waffen und Wurfsachen, `talente` (Bilder: `talentbilder`) Stufen, Talente und Implantate, dazu `test/pruefe_dialoge.tscn`, `test/stimmen.tscn`, `test/speicher.tscn`.

Weitere Notizen: `KONZEPT_MARS.md` (Hauptfigur), `werkzeuge/stimmen/NEUE_STIMMEN.md` (Sprachausgabe), `werkzeuge/figuren/LIESMICH.md`, `werkzeuge/stadt/LIESMICH.md`.
