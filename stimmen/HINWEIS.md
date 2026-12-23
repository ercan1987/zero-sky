# Stimmen

Alle Aufnahmen in `berlin/` sind **künstlich erzeugt** (KI-Sprachausgabe). Keine Stimme gehört einer echten Person oder ahmt eine nach.

- Modell: Supertonic 3 von Supertone Inc. (https://huggingface.co/Supertone/supertonic-3). Code MIT, Modell OpenRAIL-M. Das Modell selbst liegt nicht in diesem Projekt.
- Die Rollen sind Mischungen der zehn mitgelieferten Stimmen, siehe `werkzeuge/stimmen/sprechen.py`.
- `texte.json`: alles, was in Berlin gesprochen wird. `protokoll.json`: was eine Spracherkennung (Whisper small) aus jeder Aufnahme verstanden hat.

Neue oder geänderte Texte aufnehmen:

1. `godot --headless --path . res://test/stimmen.tscn` schreibt `texte.json` und meldet fehlende und überflüssige Aufnahmen.
2. `MODELL=… OHR=… python3 werkzeuge/stimmen/sprechen.py` spricht nur, was fehlt. Mit Namen dahinter nimmt es diese Figuren neu auf.
3. `FASSUNG` in `skripte/pakete.gd` erhöhen und `web/bauen.sh` laufen lassen.
