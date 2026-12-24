# Figurenwerkstatt (Endzeit-Look, seit Dezember 2026)

Alle Berliner Figuren, Gegner und Portraets entstehen hier aus Skripten. Nichts ist von Hand gemalt.

## Einrichten
1. `pip install bpy==5.3.1 anny scipy opencv-python-headless` und `npm pack ara3d-data@1.4.0` (Koerper, Haut und Kleidung aus MakeHuman, CC0).
2. Entpacken nach `/home/claude/figur/npm/ara3d-data-1.4.0` und `/home/claude/figur/a/anny`. Die Skripte erwarten diese Pfade und liegen selbst in `/home/claude/figur`.
3. `gcc -O3 -march=native -ffast-math -fopenmp -shared -fPIC blitz.c -o blitz.so -lm`

## Ablauf
| Schritt | Befehl | Ergebnis |
| --- | --- | --- |
| Figur bauen, Farben einbrennen, Portraet | `python3 puppen.py hatice` | `puppen/hatice.npz`, `portraet/hatice.png` |
| Kampffassung mit Waffe | `python3 puppen.py hatice:pistole` | `puppen/hatice_pistole.npz` |
| Grossansicht zum Pruefen | `python3 gross.py hatice` | `/tmp/gr.jpg` |
| Bildsatz fuers Spiel | `python3 saetze.py hatice_0` | `satz/hatice_0.webp` und `.json` |
| Krabbe und Drohne | `python3 puppen.py krabbe drohne; python3 untier.py krabbe drohne` | dito |
| Ins Spiel legen | `python3 einbauen.py hatice_0`, danach Godot `--import` | `figuren/` |

Bauen dauert je Figur rund 1 bis 2 Minuten, ein Bildsatz mit 280 Bildern rund 2 Minuten.

## Wer steckt wo
- `strippe2.py` Spielfigur (Mann, Frau), `waffen.py` ihre sechs Waffen
- `figuren2.py` Krause, Vesna, Bolle, Kira; `berlin.py` die uebrigen Berliner; `gegner.py` Horcher, Spreehaie, Schuetzin; `monster.py` Krabbe, Drohne
- `hand.py` Greifen, `verfall.py` und `stoff.py` Rost, Loecher, Wunden, `ding.py` Mantel, Haare, Riemen
- `bewegung.py` haengt die fertige Figur an Knochen, `spiel.py` und `untier.py` bewegen sie, `blitz.c` rendert
- `saetze.py` sagt, welche Figur im Spiel welche Haltung hat

## Regeln
Alles ist eigenstaendig, keine Nachbildung bekannter Figuren oder echter Personen. Milo ist ein Kind: nie verwundet, nie angreifbar. Der Himmel bleibt bedeckt. Freigaben und Reihenfolge stehen im Konzept.

Bilder neuer Berliner liegen als webp im Hauptpaket. Weltfiguren stehen einzeln in `export_presets.cfg` unter `exclude_filter`.

## Starre Teile und Krümel
- `fest.py`: Tabelle, welche Teile einer Figur starr an Hand, Rücken, Schulter oder Kopf hängen (Waffen, Schüsseln, Helme). Neue Waffe → Objektnamen dort eintragen, sonst biegt sie sich mit dem Arm.
- `spiel.py` (`krumen`, `saeubern`): wirft beim Laden abgerissene Stofffetzen und haltlose Fäden weg.
- `pruef.py satz …`: Kontaktbogen `/tmp/bl.png` mit Stand, Gang, Angriff und Fall, vor jedem langen Lauf ansehen.
- Helligkeit im Spiel: Uniform `hell` in `shader/figur.gdshader`, gilt nur für die neuen Figuren (Bogen mit Feld `t`).
