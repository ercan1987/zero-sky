# Stimmen

Alle Aufnahmen in `berlin/` sind **künstlich erzeugt** (KI-Sprachausgabe). Keine Stimme gehört einer echten Person oder ahmt eine nach: Jede Rolle wurde allein aus einer Beschreibung in Worten entworfen und dann als Mustersatz für alle weiteren Sätze verwendet.

- Modell: Qwen3-TTS 1.7B (Qwen, Alibaba Cloud), Apache 2.0. Das Modell selbst liegt nicht in diesem Projekt.
- Besetzung: `werkzeuge/stimmen/regie.json`, Mustersätze: `werkzeuge/stimmen/vorbilder/`.
- `texte.json`: alles, was in Berlin gesprochen wird. `protokoll.json`: was eine Spracherkennung (Whisper small) aus jeder Aufnahme verstanden hat und wie ähnlich die Stimme dem Mustersatz ist.

Neue oder geänderte Texte aufnehmen:

1. `godot --headless --path . res://test/stimmen.tscn` schreibt `texte.json` und meldet fehlende und überflüssige Aufnahmen.
2. Werkzeug einrichten wie in `werkzeuge/stimmen/NEUE_STIMMEN.md` beschrieben, dann `python3 werkzeuge/stimmen/aufnehmen.py <rolle ...>`. Es spricht nur, was fehlt.
3. `FASSUNG` in `skripte/pakete.gd` erhöhen und `web/bauen.sh` laufen lassen.
