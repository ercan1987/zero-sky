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
- `figuren2.py` Krause, Vesna, Bolle, Kira; `berlin.py` die uebrigen Berliner; `leute.py` die 13 Neuen vom großen Alexanderplatz (Rosa, Lumen, Quast, Addo, Jupp, Nour, Kalle, Wanda, Schaufensterpuppe, vier Passanten); `gegner.py` Horcher, Spreehaie, Schuetzin; `monster.py` Krabbe, Drohne
- `hand.py` Greifen, `verfall.py` und `stoff.py` Rost, Loecher, Wunden, `ding.py` Mantel, Haare, Riemen
- `bewegung.py` haengt die fertige Figur an Knochen, `spiel.py` und `untier.py` bewegen sie, `blitz.c` rendert
- `saetze.py` sagt, welche Figur im Spiel welche Haltung hat

## Regeln
Alles ist eigenstaendig, keine Nachbildung bekannter Figuren oder echter Personen. Milo ist ein Kind: nie verwundet, nie angreifbar. Der Himmel bleibt bedeckt. Freigaben und Reihenfolge stehen im Konzept.

Bilder neuer Berliner liegen als webp im Hauptpaket. Ausnahme: Wer nur am großen Alexanderplatz lebt, steckt im Paket `docs/staedte/alex.stadt` und steht darum in `exclude_filter`. Weltfiguren stehen einzeln in `export_presets.cfg` unter `exclude_filter`.

## Starre Teile und Krümel
- `fest.py`: Tabelle, welche Teile einer Figur starr an Hand, Rücken, Schulter oder Kopf hängen (Waffen, Schüsseln, Helme). Neue Waffe → Objektnamen dort eintragen, sonst biegt sie sich mit dem Arm.
- `spiel.py` (`krumen`, `saeubern`): wirft beim Laden abgerissene Stofffetzen und haltlose Fäden weg.
- `pruef.py satz …`: Kontaktbogen `/tmp/bl.png` mit Stand, Gang, Angriff und Fall, vor jedem langen Lauf ansehen.
- Helligkeit im Spiel: Uniform `hell` in `shader/figur.gdshader`, gilt nur für die neuen Figuren (Bogen mit Feld `t`).

## Spielfigur und Figuren-Builder (echtes 3D)
Die Spielfigur ist kein Bildsatz, sondern ein 3D-Modell in Godot. Je Körper (m, w) laufen vier Schritte:

| Schritt | Befehl | Ergebnis |
| --- | --- | --- |
| Grundfigur | `python3 d3bau.py m` | `d3/m.blend` |
| Auswahl: Frisuren, Bärte, Hüte, Verbände, Implantate | `python3 d3teile.py m` | `d3/m2.blend` |
| Einbrennen, Gesichtsregler, 35 Bewegungsbilder für 6 Waffen | `python3 d3aus.py m` (rund 10 Minuten) | `d3/aus_m/` |
| Haut und Masken / Packen (beide Körper) | `python3 d3haut.py`, `python3 d3pack.py` | `roh3d/`, `strippe3d/` |

Danach im Spielordner: `godot --headless --import`, `python3 werkzeuge/strippe3d_bilder.py`, nochmal `--import`, dann `godot --headless --path . --script res://werkzeuge/strippe3d_import.gd` → `strippe3d/m.res`, `w.res`. Vorschaubilder der fertigen Köpfe: `res://test/koepfe.tscn`. `roh3d/` ist Zwischenablage und liegt nicht im Repo.

- **Anzug aus Tiefhall (Mars):** `python3 mars.py m` baut ihn als `d3/m3.blend` (Teil `mars`), `python3 marsschau.py m 12 vhs` zeigt ihn, `python3 d3aus.py m mars` backt nur den Anzug in einen eigenen Atlas (rund 7 Minuten), danach `d3pack.py` wie oben. Platten entstehen in `Netz.teil` aus einem Abstandsfeld in Metern (innen positiv).
- **Gepflegte Frisuren 8 bis 10:** `python3 d3haar.py m` (mit `bild` nur Vorschau).
- **Haltung:** `Strippe3D._knochen()` dreht Wirbelsäule und Kopf in allen Bewegungsbildern, die Arme drehen gegen. Schaubilder: `res://test/anzug.tscn`.
- `skripte/aussehen.gd`: alles, was wählbar ist (Farben, Frisuren, Regler). Gespeichert wird nur ein kleines Dictionary in `Spiel.aussehen`.
- `skripte/strippe3d.gd`: setzt das Modell zusammen; `strippenbild.gd` rechnet es für die Karte, `strippenblick.gd` für Builder und Porträt; `spiegel.gd` ist der Bildschirm.
- `shader/strippe3d.gdshaderinc`: Knochen, Regler, Haut, Haare, Licht. Das Licht entspricht `blitz.c`, sonst passt die Figur nicht zu den anderen.
- Gesicht, gemessen ab Kopfgelenk nach oben: Nasenspitze -1 cm, Oberlippe -3 cm, Mundspalt -3,5 cm, Kinn -6,5 cm. Bärte richten sich danach.
- Neues Teil: in `d3teile.py` einen Block `with teil('name')` anlegen, in `aussehen.gd` eintragen.

## Tokio
`tokioleute.py` enthält 29 Menschen und zwei Roboter. `anfang_()` formt das Gesicht überwiegend ostasiatisch, `kimono()`, `kegelhut()`, `maske()`, `visier()`, `dutt()` und `glatthaar()` sind die Bausteine. Roboter baut `_robo()` aus eigenen Teilen; der Körper darunter gibt nur die Haltung vor, jedes Teil hängt über `o['k']` fest an einem Knochen. Ablauf je Person: `puppen.py name`, `gross.py name` ansehen, `saetze.py name_0`, `einbauen.py name_0`. Ein Porträt entsteht nur, wenn es noch keines gibt; `puppen.py p_name` rechnet nur das Porträt.
