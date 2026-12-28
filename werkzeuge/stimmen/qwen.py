"""Gemeinsames fuer die gespielten Stimmen (Qwen3-TTS ueber llama.cpp, siehe NEUE_STIMMEN.md).
QWEN = Ordner mit llama.cpp/b/bin/llama-tts und den vier GGUF-Dateien, OHR = Ordner mit faster-whisper-Modell."""
import json,os,re,subprocess as sp,unicodedata
hier=os.path.dirname(os.path.abspath(__file__)); repo=os.path.join(hier,'../..'); Q=os.environ.get('QWEN','/home/claude/stimmen/qwen')
texte=json.load(open(repo+'/stimmen/texte.json')); regie=json.load(open(hier+'/regie.json'))
quelle=open(hier+'/sprechen.py').read(); ns={'re':re}
exec(re.search(r'^ERSATZ=.*$',quelle,re.M).group(0),ns); exec(re.search(r'^def sprechtext.*?(?=^def )',quelle,re.M|re.S).group(0),ns)
exec(re.search(r'^ZAHL=.*?(?=^def beste)',quelle,re.M|re.S).group(0),ns)
fehler=ns['fehler']
def rolle(w): return w if w in regie['rollen'] else 'erz'
# Berlinerisch in einer Schreibweise, die das Modell sicher ausspricht. Im Spiel steht weiter der volle Dialekt
DIALEKT=[('Ick weeß','Ick weeß'),('jesacht','jesagt'),('jejloobt','jeglaubt'),('gloob','glaub'),('denn kam','dann kam'),('denn','dann'),(' ma ',' mal '),('meene','meine'),('meen ','mein '),('keene','keine'),('Keene','Keine'),('keener','keiner'),('Se hätt','Sie hätt'),('jelacht','jelacht'),('nüscht','nichts'),('nich ','nicht '),('nich.','nicht.'),('nich,','nicht,'),('Dit ','Das '),('dit ','das '),('wennde','wenn du'),('triffste','triffst du'),("uff'n",'auf den'),("uff 'nem",'auf nem'),('uffm','aufm'),('uff ','auf '),('wat.','was.'),('haste','hast du'),('Haste','Hast du'),('ooch','auch'),('Kiekste','Kiekst du'),('loofen','laufen'),('Kleener','Kleiner'),('Kleene','Kleine'),('Beenen','Beinen'),('Oge','Auge'),('eenen','einen'),('Allet','Alles'),('hätt et','hätt es'),('Et wurde','Es wurde')]
ZAHLEN=[(r'Spreehai','Schpree-Hai'),(r'\bSpree\b','Schpree'),(r'Codeleserin','Code-Leserin'),(r'\b27b\b','siebenundzwanzig b'),(r'\bS 7\b','S sieben'),(r'\bB 7\b','B sieben'),(r'\b2047\b','zweitausendsiebenundvierzig'),(r'\bca\.','circa'),(r'\b25\b','fünfundzwanzig'),(r'\b2049\b','zweitausendneunundvierzig'),(r'\b2048\b','zweitausendachtundvierzig'),(r'Station 9\b','Station neun'),(r'\bAUS\b','aus')]+[(rf'\b{i} Tote\b',w+' Tote') for i,w in zip(range(2,9),'zwei drei vier fünf sechs sieben acht'.split())]
def sprechtext(t,wer='',ziffern=False): # Regiebemerkungen in Klammern sieht man, man hoert sie nicht
    t=re.sub(r'\s*\([^)]*\)\s*',' … ',t); t=ns['sprechtext'](t).replace('»','').replace('«','').replace(' — ','. ')
    if wer in('bolle','krause'):
        for a,b in DIALEKT: t=t.replace(a,b)
    if not ziffern:
        for a,b in ZAHLEN: t=re.sub(a,b,t)
    return re.sub(r'\s+',' ',re.sub(r'^[ .…]+','',t)).strip()
def rechne(auftraege,modell,kante=600): # (ziel, zufallszahl, vorbild oder None, vorbildtext, anweisung, text)
    n='Base' if modell=='nachbau' else 'VoiceDesign'; m='VoiceDesign' if modell=='entwurf' else 'Base'; # gespielt: Sprechermodell mit Regie, Stimmkodierer vom Nachbau-Modell
    p=f'/tmp/qwen_{os.getpid()}.tsv'
    open(p,'w').write(''.join('\t'.join(str(x) if x else '-' for x in a)+'\n' for a in auftraege))
    r=sp.run([Q+'/llama.cpp/'+('b2' if os.path.exists(Q+'/llama.cpp/b2/bin/llama-tts') else 'b')+'/bin/llama-tts','-m',f'{Q}/Qwen3-TTS-12Hz-1.7B-{n}-Q4_K_M.gguf','--mmproj',f'{Q}/mmproj-Qwen3-TTS-12Hz-1.7B-{m}-bf16.gguf','-p','x','--tts-lang','german','-t','2','-c','4096','-n',str(kante),'--temp','0.9','--top-k','50','--top-p','1.0','--repeat-penalty','1.05'],env={**os.environ,'QWEN_AUFTRAG':p},capture_output=True,text=True)
    if r.returncode: raise SystemExit('llama-tts stuerzt ab (Code %s). Code -4 heisst: fuer einen anderen Prozessor gebaut, siehe NEUE_STIMMEN.md. '%r.returncode+r.stderr[-400:])
_ohr=None
def hoer(datei):
    global _ohr
    if _ohr is None:
        from faster_whisper import WhisperModel; _ohr=WhisperModel(os.environ.get('OHR','/home/claude/stimmen/ohr/w'),device='cpu',compute_type='int8',cpu_threads=2)
    import librosa; x=librosa.load(datei,sr=16000)[0]
    return ' '.join(a.text.strip() for a in _ohr.transcribe(x,language='de',beam_size=2,condition_on_previous_text=False)[0])
_id=None
def stimme(datei): # Stimmabdruck, um Aufnahmen derselben Rolle zu vergleichen
    global _id
    import sherpa_onnx as S, librosa, numpy as np
    if _id is None: _id=S.SpeakerEmbeddingExtractor(S.SpeakerEmbeddingExtractorConfig(model=Q+'/stimmabdruck.onnx',num_threads=2))
    x=librosa.load(datei,sr=16000)[0]; st=_id.create_stream(); st.accept_waveform(16000,x); st.input_finished(); v=np.array(_id.compute(st)); return v/np.linalg.norm(v)
