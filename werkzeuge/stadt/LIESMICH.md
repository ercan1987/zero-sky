# Stadtwerkstatt: große, begehbare Städte

Jede Stadt ist ein Programm in C, das Straßen, Häuser, Innenräume und Kram als Formen beschreibt und als Bild ausrechnet. Kein fremdes Material, nichts von Hand gemalt. Zum Vergleich: Die alten Karten waren 45 x 45 Meter begehbar, eine Stadt hier hat rund 210 x 125 Meter Bildfläche und über 19.000 begehbare Felder.

## Dateien
- `core.h` Strahlenrechner: Formen, Material, Licht, Nebel, Fassaden mit echten Fensternischen (`P_FBOX`), Bodenarten
- `kit.h`, `alt.h` Möbel, Fahrzeuge, Truhen, Lampen, Boote, Klickmarken (`tag`)
- `stadt.h` Grundriss (`feld`, `rund`, `streif`) und Häuser (`haus()`): Wände, Türen, Fenster, Dach, Innenwände
- `lauf.h` rechnet die drei Ebenen und das Laufraster
- `berlin.c`, `berlin2.h` der Alexanderplatz
- `packen_stadt.py` macht daraus `karten/<name>.stadt` (Kacheln zum Nachladen)
- `sicht.py` Vorschaubilder, `pruef.py` Erreichbarkeit aller Marken und Häuser, `blick.py` Ausschnitt mit umrandeten Klickdingen

## Ablauf
```
gcc -O3 -march=native -ffast-math -w -o berlin berlin.c -lm -lpthread
mkdir -p out
./berlin 8 1                 # grobe Übersicht in 20 Sekunden
python3 sicht.py alex .125; python3 pruef.py alex
./berlin 2 1 68 -109 1000 700  # Ausschnitt: Mitte (x-y, x+y) in Metern, Größe in Pixeln
./berlin 1 4                 # volle Auflösung, rund 70 Minuten auf zwei Kernen
python3 packen_stadt.py alex out /pfad/zum/spiel
```

## Drei Ebenen
Zu jedem Bildpunkt gibt es bis zu drei Farben: A mit allen Dächern, B ohne das vorderste Haus, C auch ohne das Haus dahinter. Der Shader `shader/stadt.gdshaderinc` wählt je Punkt: Steht die Spielfigur in einem Haus, verschwindet dessen Dach. Verdeckt ein Haus die Figur, öffnet sich ein Sichtloch. Figuren schlagen dieselbe Tiefe nach und verschwinden pixelgenau hinter allem, was davor steht.

## Im Spiel
- `skripte/stadtbild.gd` lädt Kacheln nach, öffnet Häuser, kennt Hausnummern und zusammenhängende Flächen
- `skripte/ortsplan.gd` Stadtplan mit Sprungzielen
- `skripte/alexander.gd` Leute, Aufträge, Dinge und Texte. Neue Marken gehen dort ohne neues Rechnen (`MARKEN`)

## Neue Stadt anlegen
1. `berlin.c` als Vorlage kopieren, eigene `Stil`-Tabelle für die Fassaden, eigener Grundriss nach dem echten Stadtplan.
2. Wahrzeichen zuerst, dann Straßen, dann Häuser, zuletzt Kram. Jede Stadt braucht eine eigene Bodenart, eine eigene Dachform und eine eigene Lichtfarbe, sonst sehen alle gleich aus.
3. Häuser mit Türen nach vorn (unten rechts oder unten links im Bild), damit man sie sieht.
4. `pruef.py` muss alle Häuser und Marken als erreichbar melden, bevor voll gerechnet wird.
