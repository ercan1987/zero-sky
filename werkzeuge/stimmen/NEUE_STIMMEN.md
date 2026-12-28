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
Runde zwei: ada 2, tove 0, krause 1, zange 2, kalle 1, wanda 2, jupp 1, erz 1 (maennlicher Erzaehler), Zaehlung ab 0 in `vorbilder/runde2`.
## Gefuehl gegen Gleichheit (Messung 26.12., vom Nutzer entschieden: gleichmaessig)
- Stimmungs-Vorbilder getrennt entwerfen taugt nicht: Aehnlichkeit 0,16 bis 0,55, also andere Menschen.
- `nachbau` ohne Anweisung (GEWAEHLT): Aehnlichkeit 0,69 bis 0,9, stabile Person.
- `nachbau` mit Vorbild UND Anweisung: lebendiger, Aehnlichkeit nur 0,37 bis 0,65.
- `gespielt` (Entwurfsmodell mit Kodierer des Nachbau-Modells): unzuverlaessig.
## Stand
Alle 339 Berliner Saetze sind aufgenommen (52 Minuten, 23 MB) und liegen in stimmen/berlin. Aussprache-Korrekturen stehen in `qwen.py` (ZAHLEN, DIALEKT): Zahlen ausschreiben, Spree als Schpree.

## Wenn keine Aufnahmen herauskommen
`llama-tts` ist für den Prozessor gebaut, auf dem es übersetzt wurde. Auf einem anderen Rechner stürzt es sofort ab (Code -4). Dann neu bauen, ohne Anpassung an den Prozessor:
`cmake -B b2 -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=OFF -DGGML_AVX=ON -DGGML_AVX2=ON -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_BMI2=ON -DGGML_AVX512=ON -DGGML_AVX512_VNNI=ON && cmake --build b2 --target llama-tts -j2`. `qwen.py` nimmt `b2`, wenn es da ist. Rechne mit ein bis zwei Minuten je Satz.
