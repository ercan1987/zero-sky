# Nach der Ebbe

**Im Browser spielen: https://ercan1987.github.io/nach-der-ebbe/**

Rundenbasiertes Endzeit-Rollenspiel auf dem trockenen Meeresgrund. Godot 4.5, GL Compatibility, läuft im Browser.

Eigenes Setting, eigene Figuren, Grafik, Regeln, Texte und Musik. Schriften: Vollkorn und Barlow Condensed (SIL Open Font License, Lizenzen in `schrift/`).

## Starten
- Projektordner in Godot 4.5 oder neuer öffnen, F5.
- Browser-Version bauen: `GODOT=/pfad/zu/godot sh web/bauen.sh`, Ergebnis liegt in `docs/`. Zum lokalen Testen einen Webserver benutzen, etwa `python3 -m http.server -d docs`.

## Steuerung
Linksklick gehen, reden, angreifen · Rechtsklick ansehen · Mausrad Zoom · Pfeiltasten Kamera · S schleichen · Tab alles Benutzbare zeigen · I Tasche · C Lotse · J Logbuch · 1/2/3 Angriffsart · Leertaste Zug beenden · Esc Menü

## Wo was liegt
| Was | Wo |
|---|---|
| Werte, Waffen, Gegner, Quests, Kisten, Läden | `skripte/daten.gd` |
| Dialoge und Schlussbilder | `skripte/dialoge.gd` |
| Regeln und Spielstand | `skripte/spiel.gd` |
| Rundenkampf und Gegnerverhalten | `skripte/kampf.gd` |
| Positionen von Figuren, Kisten und Ausgang | `szenen/karten/*.tscn`, Marker unter „Marken“ verschieben |
| Renderer für Karten, Figuren, Icons (C) und Musik (Python) | `werkzeuge/renderer/` |

Die Hintergründe sind vorgerendert. Neue Gebäude entstehen in `maps.c`; dabei fallen Farbe, Verdeckung, Begehbarkeit und Licht zusammen an.

## Tests
- `godot --headless res://test/pruefe_dialoge.tscn` prüft alle Dialogziele und Bedingungen.
- `godot --headless res://test/bot.tscn -- enden` spielt alle Enden durch, `-- kampf` misst die Kampfbalance.
