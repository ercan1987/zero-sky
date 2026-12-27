# Zero Sky: Stand (27.12.2026)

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
| Geschichte flach, keine Bosse | Konzept liegt zur Freigabe: https://claude.ai/artifact/QMnoQG4nW3ye9mPswMbYp6 . Noch nichts davon gebaut, nur Spuren auf der Reisekarte gelegt (Flaggen unten) |

## Spuren fuer die neue Geschichte
`kapseln_von_hand` (Flugschreiber), `elf_erwartet`, `elf_am_dreizehnten` (Zaehldrohne), `faeden_hinauf` (Charite), `boje_gemeldet`/`boje_offen`, `kanal9_warnung`/`kanal9_nah` (Anselm), dazu `kinder_mars`, `ring_dunkel`, `zahn_leer`, `taucherin_frei`.

## Tests
`godot --headless --path . res://test/bot.tscn -- <spree|flucht|enden|alexplatz|kampf|angriff|umzug|altstand|reisen|platz tokio|welt>`, Bilder mit `spreebilder` (xvfb, nach /tmp/bilder), dazu `test/pruefe_dialoge.tscn`, `test/stimmen.tscn`, `test/speicher.tscn`.

Weitere Notizen: `KONZEPT_MARS.md` (Hauptfigur), `werkzeuge/stimmen/NEUE_STIMMEN.md` (Sprachausgabe), `werkzeuge/figuren/LIESMICH.md`, `werkzeuge/stadt/LIESMICH.md`.
