# Stadtwerkstatt: große, begehbare Städte

Jede Stadt ist ein Programm in C, das Straßen, Häuser, Innenräume und Kram als Formen beschreibt und als Bild ausrechnet. Kein fremdes Material, nichts von Hand gemalt. Zum Vergleich: Die alten Karten waren 45 x 45 Meter begehbar, eine Stadt hier hat rund 210 x 125 Meter Bildfläche und über 19.000 begehbare Felder.

## Dateien
- `core.h` Strahlenrechner: Formen, Material, Licht, Nebel, Fassaden mit echten Fensternischen (`P_FBOX`), Bodenarten
- `kit.h`, `alt.h` Möbel, Fahrzeuge, Truhen, Lampen, Boote, Klickmarken (`tag`)
- `stadt.h` Grundriss (`feld`, `rund`, `streif`) und Häuser (`haus()`): Wände, Türen, Fenster, Dach, Innenwände
- `lauf.h` rechnet die drei Ebenen und das Laufraster
- `berlin.c`, `berlin2.h` der Alexanderplatz
- `tokio.c`, `tokio2.h` Tokio: Kreuzung, Ringbahnhof, Nachtgasse, Altstadt, Hafen
- `varianten.sh`, `tokio_varianten.json` austauschbare Kartenteile (siehe unten)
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

## Austauschbare Kartenteile
Ein Ausschnitt der Stadt kann in mehreren Fassungen vorliegen, zum Beispiel die große Leinwand mit anderem Text. `VAR("name")` im Stadtprogramm fragt die Umgebungsvariable `VAR` ab, `varianten.sh <programm> <ordner>` rechnet die Ausschnitte, `varianten.json` im selben Ordner nennt Mitte und Bedingungen. Der Packer legt nur die betroffenen Kacheln zusätzlich ab; `Stadtbild.stelle_um()` tauscht sie im Spiel, sobald die Flagge gesetzt ist. Der Eintrag `basis` überklebt die Grundfassung, so lassen sich kleine Fehler ohne neuen Volllauf ausbessern.

## Dinge hinter Häusern
Was auf der Straße steht und von einem Haus verdeckt wird, meldet der Packer als „hinter Haus“. Solche Dinge zeigt das Spiel erst, wenn die Spielfigur danebensteht.

## Texte und Leute einer großen Stadt
Weltstädte: Geschichte in `skripte/staedte/<stadt>.gd`, alles für die große Karte in `skripte/umland/<stadt>.gd` (wird darübergelegt). Zog ein Ort von einer kleinen Karte um, steht unter `ALT`, welche Marke jetzt wo liegt; alte Spielstände wandern dann mit.

## Neue Stadt anlegen
1. `berlin.c` als Vorlage kopieren, eigene `Stil`-Tabelle für die Fassaden, eigener Grundriss nach dem echten Stadtplan.
2. Wahrzeichen zuerst, dann Straßen, dann Häuser, zuletzt Kram. Jede Stadt braucht eine eigene Bodenart, eine eigene Dachform und eine eigene Lichtfarbe, sonst sehen alle gleich aus.
3. Häuser mit Türen nach vorn (unten rechts oder unten links im Bild), damit man sie sieht.
4. Hohe Häuser nach hinten, niedrige nach vorn: Ein Haus verdeckt rund das 1,2-Fache seiner Höhe dahinter. Gassen mit Leben nie hinter einen Turm legen.
5. `pruef.py` muss alle Häuser und Marken als erreichbar melden, bevor voll gerechnet wird.

## Neue Stadt anlegen
1. `<name>.c` + `<name>2.h` nach dem Muster von `kairo.c`: Koordinaten x nach rechts unten, y nach links unten; sichtbar |x-y| <= 101 und -108 <= x+y <= 118; Spitzen muessen (x+y) - 2.45*Hoehe > -128 erfuellen und unter 43 m bleiben.
2. `sh stadt.sh <name>` rechnet die Uebersicht (`out/<name>_vA.jpg`) und meldet unerreichbare Marken; `sh stadt.sh <name> aus U V B H NR` einen Ausschnitt mit offenen Haeusern; `python3 sichtbar.py <name>` verdeckte Gegenstaende.
3. Sichtbare Veraenderungen: `VAR("name")` im Code, Ausschnitt in `<name>.var`, Bedingung in `<name>_varianten.json`.
4. `sh stadt.sh <name> voll` rechnet alles (rund 80 Minuten) und packt `karten/<name>.stadt`. Kleine Korrekturen danach: `sh nachpack.sh <name> <variante>` mit Variantennamen, die mit `basis` anfangen.
5. Inhalt in `skripte/gross/<name>.gd`, Figuren in `werkzeuge/figuren/*leute.py` (Verzeichnis `weltstadt.py`), Einbau mit `werkzeuge/stadt_einbau.py`.

## Hilfen seit den zehn Weltstädten
- `unsicht.py <stadt>` nennt Gegenstände, die hinter Wänden verschwinden, `frei_.py <stadt> x y` die nächsten sichtbaren freien Stellen, `erreich.py <stadt>` unerreichbare Marken. Alle drei lesen die grobe Karte aus `stadt.sh <stadt>`.
- `basisfix.sh <stadt> "basis_name u v b h"` rechnet kleine Ausbesserungen nach und packt neu.
- `../einbau.sh <stadt> <monster> <figuren…>` legt Figuren und Porträts ins Spiel, `../pruefen.sh <stadt>` spielt die Stadt durch, `../stand.sh weg|her <stadt>` parkt halbfertige Städte.

## Kleine Aenderung an einer fertigen Stadt
`flicken_stadt.py` setzt einen neu gerechneten Ausschnitt in eine fertige `.stadt` ein, ohne die ganze Stadt neu zu rechnen. Ablauf am Beispiel der Kapsel am Alex (Schalter `OHNEKAPSEL` im Programm):
```
gcc -DALTPID -O3 -march=native -ffast-math -w -o berlin berlin.c -lm -lpthread   # ALTPID nur fuer Berlin, sonst stimmen die Muster nicht
(cd mit;  berlin 1 4 23 -43 1248 1680); (cd ohne; OHNEKAPSEL=1 berlin 1 4 23 -43 1248 1680); (cd grob; berlin 8 1)
python3 flicken_stadt.py alex 23 -43 mit ohne grob karten/alex.stadt kapsel      # schreibt alex.stadt.neu
python3 stadtblick.py karten/alex.stadt.neu 5500 1300 1500 1500 /tmp/s.jpg       # ansehen
```
Neue Bauteile immer nach `streuen()` anhaengen, Bodenflaechen vor `ground()`.
