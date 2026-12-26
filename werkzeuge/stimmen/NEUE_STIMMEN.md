# Gespielte Stimmen (Qwen3-TTS): Stand 26.12.2026
Entschieden: Qwen3-TTS loest Supertonic ab (Nutzer: "so viel besser, das nehmen wir"). Kostenlos, Apache 2.0, laeuft hier auf der CPU, etwa 6 Rechensekunden je Sekunde Ton.
## Aufbau
1. llama.cpp aus dem Quellpaket llama-cpp-python 0.3.38 (PyPI, Ordner vendor/llama.cpp) nehmen, `llama_regie.patch` anwenden (Regieanweisung, Stapelbetrieb), `cmake -B b -DCMAKE_BUILD_TYPE=Release -DLLAMA_BUILD_SERVER=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_CURL=OFF`, Ziel `llama-tts`.
2. Modelle von huggingface.co (freigegeben): super-libre/Qwen3-TTS-12Hz-1.7B-VoiceDesign-GGUF und ggml-org/Qwen3-TTS-12Hz-1.7B-Base-GGUF, je Q4_K_M plus mmproj-bf16. Stimmabdruck: csukuangfj/speaker-embedding-models wespeaker_en_voxceleb_resnet34_LM.onnx als `stimmabdruck.onnx`.
3. `qwen.py` enthaelt alles Gemeinsame, `regie.json` die Besetzung und eine Stimmung je Satz, `vorbilder/` je Rolle den Mustersatz mit Text.
## Erkenntnisse
- Jeden Satz frei entwerfen: jedes Mal ein anderer Mensch (Aehnlichkeit 0,3 bis 0,6). Vom Mustersatz nachsprechen lassen (Modell `nachbau`): 0,7 bis 0,8, fremde Stimmen liegen bei 0,3 bis 0,45.
- Das Nachbau-Modell nimmt keine Anweisung, es uebernimmt die Stimmung des Vorbilds. Hauptrollen brauchen deshalb Vorbilder je Stimmung.
- Berliner Dialekt vereinfacht schreiben (`DIALEKT`), sonst nuschelt es. Klammern (Regiebemerkungen) werden nicht gesprochen.
## Besetzung
Runde eins (Seite https://claude.ai/artifact/NjjcFfTpFqzN5t34tr5Bu6): freigegeben sind horcher, hatice, sanne, bolle, milo, kira, juno, vesna, linh, stulle, edda, rosa, nour, quast, addo, lumen, puppe_chef, wache, spaeher1, frau, mann, gaertner.
Runde zwei laeuft auf derselben Seite: ada, tove, krause, zange, kalle, wanda, jupp neu, dazu erz (war nicht markiert). Bewerber in `vorbilder/runde2`, Zaehlung dort ab 0, auf der Seite ab 1. Bei erz ist die dritte Stimme die aus Runde eins.
## Gefuehl gegen Gleichheit (Messung 26.12.)
- Stimmungs-Vorbilder getrennt entwerfen taugt nicht: Aehnlichkeit 0,16 bis 0,55, also andere Menschen.
- `nachbau` ohne Anweisung: Aehnlichkeit 0,69 bis 0,78, aber gleichfoermige Melodie (Streuung 2,5 Halbtoene).
- `nachbau` mit Vorbild UND Anweisung: Melodie bis 4,8 Halbtoene, Aehnlichkeit 0,37 bis 0,65. Mehrere Versuche rechnen und den aehnlichsten nehmen.
- `gespielt` (Entwurfsmodell mit Kodierer des Nachbau-Modells): am lautesten, aber unzuverlaessig, einmal unbrauchbar.
Nutzer vergleicht die ersten beiden Wege auf der Seite (drei Saetze ganz unten).
## Offen
Auswahl aus Runde zwei und den Vergleich uebernehmen, dann `aufnehmen.py <rolle ...>` in Etappen (ueberspringt Fertiges, schreibt nach stimmen/neu), am Ende die Dateien nach stimmen/berlin uebernehmen und stimmen/HINWEIS.md, Abspanntext in schlussbilder.gd und README auf Qwen3-TTS aendern.
