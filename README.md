# Zero Sky

**Im Browser spielen: https://ercan1987.github.io/zero-sky/**

Rundenbasiertes Cyberpunk-Endzeit-Rollenspiel im überfluteten Berlin. Godot 4.5, GL Compatibility.

2049 schlug ein Meteorit in die Antarktis ein. Das Meer steht sechzig Meter höher, der Himmel ist zu. 2097 läuft in jedem Implantat der Stadt derselbe Zähler rückwärts.

Eigenes Setting, eigene Figuren, Grafik, Regeln, Texte und Musik. Schriften: Chakra Petch und Barlow Condensed (SIL Open Font License, Lizenzen in `schrift/`).

## Schauplätze
Alexanderplatz mit der abgestürzten Fernsehturmkugel, Brandenburger Tor (nur die Quadriga ragt heraus), Reichstagskuppel, Oberbaumbrücke, Teufelsberg.

## Starten
- Projektordner in Godot 4.5 oder neuer öffnen, F5.
- Browser-Version bauen: `GODOT=/pfad/zu/godot sh web/bauen.sh`, Ergebnis liegt in `docs/`. Lokal testen mit `python3 -m http.server -d docs`.

## Steuerung
Linksklick gehen, reden, benutzen · Rechtsklick ansehen · Mausrad Zoom · Pfeiltasten Kamera · **Waffe anklicken oder A: jede Person angreifen** (Rechtsklick bricht ab) · 1 bis 4 Angriffsart (4 = Hacken) · Q Waffe wechseln · H heilen · S schleichen · Tab umsehen · I Tasche · C Werte · J Aufträge · Leertaste Zug beenden · Esc Menü

## Angreifen und Folgen
Jede Person hat Mut, Werte und eine Gruppe (`FIGUREN` in `daten.gd`). Wer angegriffen wird oder dazugehört, vergleicht Mut, eigene Stärke und Freunde in der Nähe mit deiner Bedrohung (Stufe, Waffe, Begleitung, Tote) und kämpft oder flieht; wer schwer verletzt ist, überlegt es sich noch einmal (`entschluss()` in `karte.gd`). Orte merken sich Angriffe, Tote lassen Aufträge scheitern. Kinder sind kein Ziel.

## Wo was liegt
| Was | Wo |
|---|---|
| Werte, Waffen, Gegner, Aufträge, Kisten, Läden | `skripte/daten.gd` |
| Dialoge und Schlussbilder | `skripte/dialoge.gd` |
| Regeln und Spielstand | `skripte/spiel.gd` |
| Rundenkampf, Hacken, Gegnerverhalten | `skripte/kampf.gd` |
| Positionen von Figuren, Kisten und Boot | `szenen/karten/*.tscn`, Marker unter „Marken“ verschieben |
| Renderer für Karten, Figuren, Icons (C) und Musik (Python) | `werkzeuge/renderer/` |

Benutzbare Dinge haben eine Maske aus dem Renderer (`karten/*_dinge.png`): Leuchtrand, Klickfläche und Schild sitzen dadurch genau auf dem Objekt.

Die Hintergründe sind vorgerendert. Neue Orte entstehen in `maps.c`; Farbe, Verdeckung, Begehbarkeit und Licht fallen dabei zusammen an.

## Tests
- `godot --headless res://test/pruefe_dialoge.tscn` prüft alle Dialogziele und Bedingungen.
- `godot --headless res://test/bot.tscn -- enden` spielt alle Enden durch, `-- kampf` misst die Kampfbalance, `-- angriff` greift jede Person einmal grundlos an.
