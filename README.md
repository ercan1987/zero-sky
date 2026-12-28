# Zero Sky

**Im Browser spielen: https://ercan1987.github.io/zero-sky/**

Rundenbasiertes Cyberpunk-Endzeit-Rollenspiel im auftauchenden Berlin und in zehn Städten der Welt. Godot 4.5, GL Compatibility.

2049 schlug ein Meteorit in die Antarktis ein. Das Meer stieg sechzig Meter, der Himmel ist zu. Unter der Asche friert das Eis am Pol wieder fest, und die Städte tauchen auf. 2097 läuft in jedem Implantat der Stadt derselbe Zähler rückwärts.

Du kommst vom Mars. Die Kolonie Tiefhall stirbt an ihrer Sauberkeit, deine Flotte sollte lebende Erde holen und ist über Berlin zerbrochen. Deine Kapsel liegt am Fernsehturm, zehn andere sind irgendwo in der Welt. Konzept der Hauptfigur mit allen Entscheidungen: https://claude.ai/artifact/Jp3KVvR12g6UBrsdrWgw6j (Stand: `KONZEPT_MARS.md`).

Eigenes Setting, eigene Figuren, Grafik, Regeln, Texte und Musik. Schriften: Chakra Petch und Barlow Condensed (SIL Open Font License, Lizenzen in `schrift/`).

## Schauplätze
**Kapitel 1, Berlin:** Alexanderplatz als große Stadt nach echtem Grundriss mit 18 begehbaren Häusern (`skripte/alexander.gd`, `werkzeuge/stadt/LIESMICH.md`), Brandenburger Tor (nur die Quadriga ragt heraus), Reichstagskuppel, Oberbaumbrücke, Teufelsberg.

**Kapitel 2, die Welt:** New York, London, Paris, Istanbul, Kairo, Dubai, Mumbai, Shanghai, Tokio, Rio. Jede Stadt hat eine Station, einen eigenen Konflikt mit mehreren Lösungen und einen Hebel: Himmel freigeben oder Schirm halten. Die Reihenfolge ist frei, alle elf Stationen zusammen bestimmen das Ende. Auf dem Titelbild gibt es einen Direkteinstieg ohne Berlin.

## Was die Reise trägt
- **Tokio:** eine große Stadt rund um die Alle-gehen-Kreuzung mit 26 begehbaren Häusern, 25 Gesprächspartnern und 16 Aufträgen (`skripte/staedte/tokio.gd` und `skripte/umland/tokio.gd`). Entscheidungen verändern das Kartenbild: der Bronzehund sitzt wieder auf dem Sockel, die große Leinwand zeigt, was du gewählt hast.
- **New York:** Brücke, Downtown, Dächer und U-Bahn in echter Größe, alle Häuser begehbar, eigene Bewohner im neuen Look, Kanalkaimane in der Tiefe (`skripte/gross/newyork.gd`).
- **London:** der geflutete Platz am Uhrturm mit Unterhaus, Weißem Turm, Museum, Tube, Pub und Klappbrücke. Sieben neue Aufträge, zwanzig neue Figuren, Nebelhunde hinter dem Turm. Ebbe und Klappbrücke verändern das Kartenbild (`skripte/gross/london.gd`).
- **Paris:** unter dem Eiffelturm mit Kathedrale, Glaspyramide, roter Mühle und Katakomben. 17 Häuser, acht neue Aufträge, 24 neue Figuren, Grabasseln in der Tiefe (`skripte/gross/paris.gd`).
- **Istanbul:** Kuppel, Galataturm, Mädchenturm, Großer Basar, Hamam und versunkene Zisterne. 14 Häuser, acht neue Aufträge, 23 neue Figuren, Molche unter der Stadt (`skripte/gross/istanbul.gd`).
- **Kairo:** Pyramiden mit Kammern, Sphinx, Nilturm, Koschari-Palast und Straße der Zeltmacher. 14 Häuser, acht neue Aufträge, 21 neue Figuren, leuchtende Grabskorpione (`skripte/gross/kairo.gd`).
- **Dubai:** Segelhotel, Die Nadel, Mall mit Haifischbecken, Skihalle mit Pinguinen, Goldsouk und Palmeninsel. 14 Häuser, neun neue Aufträge, 20 neue Figuren, Goldfalken im Sand (`skripte/gross/dubai.gd`).
- **Mumbai:** Tor am Wasser, Bahnhof der zehn Millionen, Filmstudio, Stufenbrunnen, Waschplatz und die Hängebrücke. 12 Häuser, sieben neue Aufträge, 23 neue Figuren, eine Affenbande mit Geschmack (`skripte/gross/mumbai.gd`).
- **Shanghai:** Uferpromenade mit alten Bankhäusern, Perlenturm, Teehaus im Teich, Gasse 8, Mah-Jongg-Salon und ein Laternendrache über dem Fluss. 16 Häuser, acht neue Aufträge, 22 neue Figuren, entlaufene Kampfgrillen (`skripte/gross/shanghai.gd`).
- **Rio de Janeiro:** weiße Bögen mit gelber Bahn, Kacheltreppe, Hügelhäuser, Karnevalshalle, Zuckerhut mit Seilbahn und Wellenpflaster. 13 Häuser, acht neue Aufträge, 22 neue Figuren, drei Jaguare am Waldrand (`skripte/gross/rio.gd`).
- **Umland der neun anderen Städte** (`skripte/umland/<stadt>.gd`): Coney Island, Sperrwerk in der Themse, Spiegelgarten von Versailles, Prinzeninsel, Leuchtturm und Bibliothek von Alexandria, Eisberg vor Dubai, Abwrackwerft in Mumbai, Garten von Suzhou, Tijuca-Wald. Jeder Ort stellt eine eigene Frage, die auf die Stadt zurückwirkt, mit drei bis vier Ausgängen. Der Weg führt durch das grüne Tor.
- **Aufträge über Städte hinweg:** acht Bücher für Alexandria, eine Fernschachpartie, Saatgut, eine Orgelwalze, ein Eiskern, der als Beweis ganze Stadtkonflikte löst.
- **Nebenwirkungen loswerden:** Dr. Lin in Suzhou stellt Implantate ein (`Spiel.neben()`).
- **Ruf und Folgen:** Ruf je Stadt, Taten sprechen sich mit Verzögerung herum, Leute tauchen woanders wieder auf (`skripte/folgen.gd`).
- **Figurenbau:** 8 Startimplantate, 13 spätere mit Nebenwirkung, alle vier Stufen ein Attributpunkt, eigene Antworten für extreme Werte (`skripte/eigenart.gd`).
- **Kampf:** Körperzonen, Sanitäter, Störer und Schützen, Deckungsanzeige, Ölfässer, Feuer, Strom im Wasser, Verletzungen.
- **Unterwegs:** 21 Begegnungen, ein begehbares Wrack, bis zu zwei Begleiter (Kira, Nummer zehn, Pip) mit eigener Meinung (`skripte/reise.gd`).
- **Klang:** je Stadt ein Musikstück und ein Umgebungsklang (`werkzeuge/renderer/ton3.py`).
- **Geräusche:** 98 Effekte in 305 Fassungen aus freien Aufnahmen und gerechneten Schichten (`werkzeuge/ton/klang.py`, Herkunft und Lizenzen in `audio/QUELLEN.md`). `werkzeuge/ton/hoeren.py` lässt YAMNet raten, was zu hören ist. Wer wie klingt und blutet, steht in `skripte/wesen.gd`.
- **Sterben:** Wer fällt, bleibt liegen, auch nach dem Wiederkommen (`Spiel.leichen`). Blut in `skripte/blut.gd`, Bilder dazu aus `werkzeuge/blut/blut.py`. Eigene Sterbebilder (`figuren/*_t.webp`) rechnet `werkzeuge/figuren/tod.py`, sie laden als Paket `sterben.stadt` im Hintergrund.
- **Sprachausgabe:** Berlin ist komplett vertont, 29 Rollen und ein Erzähler. Die Stimmen sind KI-erzeugt (Qwen3-TTS), mit Besetzung und Mustersatz je Rolle, siehe `stimmen/HINWEIS.md`. Sie laden im Hintergrund als ein Paket und lassen sich im Titel und im Pausenmenü abschalten.

## Starten
- Projektordner in Godot 4.5 oder neuer öffnen, F5.
- Browser-Version bauen: `GODOT=/pfad/zu/godot sh web/bauen.sh`, Ergebnis liegt in `docs/`. Lokal testen mit `python3 -m http.server -d docs`.

## Steuerung
Linksklick gehen, reden, durchsuchen · Rechtsklick untersuchen und weitere Möglichkeiten · Mausrad Zoom · Pfeiltasten oder Maus am Bildrand umsehen · M Stadtplan · **Waffe anklicken oder A: jede Person angreifen** (Rechtsklick bricht ab) · 1 bis 4 Angriffsart (4 = Hacken) · Q Waffe wechseln · H heilen · S schleichen · Tab umsehen · I Tasche · C Werte · J Aufträge · Leertaste Zug beenden · Esc Menü

## Angreifen und Folgen
Jede Person hat Mut, Werte und eine Gruppe (`FIGUREN` in `daten.gd`). Wer angegriffen wird oder dazugehört, vergleicht Mut, eigene Stärke und Freunde in der Nähe mit deiner Bedrohung (Stufe, Waffe, Begleitung, Tote) und kämpft oder flieht; wer schwer verletzt ist, überlegt es sich noch einmal (`entschluss()` in `karte.gd`). Orte merken sich Angriffe, Tote lassen Aufträge scheitern. Kinder sind kein Ziel.

## Wo was liegt
| Was | Wo |
|---|---|
| Werte, Waffen, Gegner, Aufträge, Kisten, Läden | `skripte/daten.gd` |
| Die zehn Städte: Figuren, Dialoge, Auftrag, Kisten, Läden, Enden | `skripte/staedte/<stadt>.gd`, je eine Datei |
| Umland je Stadt, wird über die Stadtdatei gelegt (`FRAGEN` = neue Antworten für vorhandene Leute, `NACHKLANG` = Nachsatz im Ende) | `skripte/umland/<stadt>.gd`, `skripte/umland.gd` |
| Weltkarte und Nachladen der Stadtpakete | `skripte/weltkarte.gd`, `skripte/pakete.gd` |
| Dialoge Berlins und Schlussbilder | `skripte/dialoge.gd` |
| Regeln und Spielstand | `skripte/spiel.gd` |
| Der große Alexanderplatz: Leute, neun Aufträge, Dinge, Zusatzmarken | `skripte/alexander.gd` |
| Große Städte: Kacheln nachladen, Dächer öffnen, Stadtplan | `skripte/stadtbild.gd`, `skripte/ortsplan.gd`, `shader/stadt.gdshaderinc` |
| Städte modellieren und rechnen (C) | `werkzeuge/stadt/` |
| Rundenkampf, Hacken, Gegnerverhalten | `skripte/kampf.gd` |
| Positionen von Figuren, Kisten und Boot | `szenen/karten/*.tscn`, Marker unter „Marken“ verschieben |
| Renderer für Karten, Figuren, Icons (C) und Musik (Python) | `werkzeuge/renderer/` |

Im Browser lädt das Spiel jede Stadt erst bei der Anreise (`docs/staedte/*.stadt`, etwa 7 MB). `web/bauen.sh` baut Hauptpaket und Stadtpakete; ändert sich eine Stadt, `FASSUNG` in `skripte/pakete.gd` erhöhen. Landumrisse der Weltkarte: Natural Earth (gemeinfrei).

Benutzbare Dinge haben eine Maske aus dem Renderer (`karten/*_dinge.png`): Leuchtrand, Klickfläche und Schild sitzen dadurch genau auf dem Objekt.

Die Hintergründe sind vorgerendert. Berlin entsteht in `maps.c`, die Städte der Welt in `welt.c`, das Umland in `umland.c` und `umland2.c`; Farbe, Verdeckung, Begehbarkeit und Licht fallen dabei zusammen an.

## Tests
- `godot --headless res://test/pruefe_dialoge.tscn` prüft alle Dialogziele und Bedingungen.
- `godot --headless res://test/bot.tscn -- enden` spielt alle Enden durch, `-- kampf` misst die Kampfbalance, `-- angriff` greift jede Person einmal grundlos an, `-- tod alex - hai,krabbe` zeigt das Sterben, `-- film alex pistole hai,krabbe` spielt einen Kampf in Echtzeit (mit `--write-movie` samt Ton).
- `-- alexplatz` spielt alle Aufträge am großen Alexanderplatz durch, `-- stadt [marke,…]` macht dort Bilder.
- `-- welt` spielt 24 Lösungswege in allen zehn Städten und beide Weltenden, `-- weltkampf` misst die Kämpfe gegen alle Banden, `-- weltbilder` macht Bildschirmfotos.
- `-- tokioplatz` spielt die neuen Tokioter Aufträge und drei Kämpfe, `-- zufall tokio 40` klickt sich zufällig durch jeden Dialog und nennt nie erreichte Knoten, `-- altstand` lädt Spielstände aus der Zeit der kleinen Tokio-Karten. Alle drei laufen mit `--headless` in Minuten.
- `-- gruendlich london 8` sucht in einer Stadt gezielt nach nie gesehenen Dialogstellen und nennt Aufträge, die niemand abschließen konnte, `-- platz london` prüft Erreichbarkeit und Kämpfe.
- `-- stadt marke,marke tokio [flagge,…]` macht Bilder in Tokio, wahlweise mit gesetzten Flaggen.
- `-- tokio` spielt drei Wege durch Tokio samt allen Folgen, `-- taktik` prüft Fässer, Zonen, Rollen und Implantate, `-- reisen` jede Begegnung mit jedem Zweig.
- `-- umland` spielt 27 Lösungswege durch das Umland aller Städte, vier Bandenkämpfe und prüft, ob jede Person und jedes Ding erreichbar ist, `-- umlandbilder` macht Bildschirmfotos.
