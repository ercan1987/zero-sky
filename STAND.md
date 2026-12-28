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

## Tests
`godot --headless --path . res://test/bot.tscn -- <spree|flucht|enden|alexplatz|kampf|angriff|umzug|altstand|reisen|platz tokio|welt>`, Bilder mit `spreebilder` (xvfb, nach /tmp/bilder), dazu `test/pruefe_dialoge.tscn`, `test/stimmen.tscn`, `test/speicher.tscn`.

Weitere Notizen: `KONZEPT_MARS.md` (Hauptfigur), `werkzeuge/stimmen/NEUE_STIMMEN.md` (Sprachausgabe), `werkzeuge/figuren/LIESMICH.md`, `werkzeuge/stadt/LIESMICH.md`.
