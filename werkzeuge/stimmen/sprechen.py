"""Spricht alle Texte aus stimmen/texte.json, prueft jede Aufnahme mit einer Spracherkennung und behaelt die beste.
Aufruf: MODELL=/pfad/zu/supertonic3 OHR=/pfad/zu/whisper-small-ct2 python3 werkzeuge/stimmen/sprechen.py [nur-sprecher ...]
Braucht: sherpa-onnx, faster-whisper, librosa, soundfile, ffmpeg mit rubberband und libvorbis."""
import sherpa_onnx as S, numpy as np, soundfile as sf, librosa, json, os, re, subprocess as sp, sys, time
from faster_whisper import WhisperModel
hier=os.path.dirname(os.path.abspath(__file__)); ziel=os.path.join(hier,'../../stimmen'); M=os.environ['MODELL']+'/'; TMP='/tmp/stimmen'; os.makedirs(TMP,exist_ok=True)
F1,F2,F3,F4,F5,M1,M2,M3,M4,M5=range(10)
# Mischung der eingebauten Stimmen, Tempo, Halbtoene, Klang
ROLLEN={
'erz':({F1:.6,F5:.4},.95,0,'raum'),'regler':'erz','pult':'erz',
'hatice':({F3:.7,F5:.3},1.0,-1.2,''),'kira':({F2:.75,F4:.25},.88,-.6,''),'juno':({F4:.6,F1:.4},.97,1.0,''),
'linh':({F5:.6,F3:.4},.99,.4,''),'edda':({F1:.5,F3:.5},.98,-.5,'kuppel'),'vesna':({F5:.8,F2:.2},.93,-1.6,''),
'frau':({F4:1},.92,.3,''),'milo':({F2:.5,F4:.5},.92,2.6,'kind'),
'bolle':({M1:.5,M5:.5},1.0,-.8,''),'stulle':({M1:.6,M3:.4},1.0,0,''),'zange':({M3:.75,M2:.25},.89,-.5,''),
'krause':({M5:.5,M4:.5},.92,-.6,'alt'),'mann':({M2:1},1.0,0,''),'gaertner':({M4:.7,M3:.3},.97,1.0,'kuppel'),
'wache':({M5:.6,M3:.4},1.05,-1.6,''),'horcher':({M4:1},.88,-1,'aufzug'),
'rosa':({F3:.5,F2:.5},.93,-1.8,''),'lumen':({M4:.6,M2:.4},.86,.6,'raum'),'quast':({M3:.5,M5:.5},.94,1.2,'alt'),'addo':({F5:.5,F3:.5},.88,-1.4,'alt'),'jupp':({M1:.7,M4:.3},1.06,.8,'raum'),
'nour':({F1:.4,F5:.6},1.0,.9,''),'kalle':({M2:.6,M1:.4},.97,-1.4,''),'wanda':({F2:.5,F1:.5},1.04,-.4,''),'puppe_chef':({F1:.7,F4:.3},.95,1.4,'blech'),'spaeher1':({M5:.7,M1:.3},.98,-2.0,''),
'ada':({F3:.55,F5:.45},.84,-1.0,'altfrau'),'tove':({F2:.4,F4:.6},.97,3.4,'kind'),'sanne':({F1:.5,F2:.5},1.06,.3,'funk'),
**{k:'erz' for k in('a_kapsel','a_uhr','a_server','a_neptun','a_anzeige','a_archiv','a_altar','a_plakat')}}
KLANG={'':'','blech':'highpass=f=240,lowpass=f=5200,acrusher=bits=10:mix=0.22:mode=log,aecho=0.8:0.5:9|14:0.28|0.18,','raum':'aecho=0.9:0.5:28|41:0.10|0.07,','kuppel':'aecho=0.9:0.5:37|59:0.13|0.09,','altfrau':'vibrato=f=5.0:d=0.07,highpass=f=170,lowpass=f=6200,aecho=0.9:0.5:9:0.12,','funk':'highpass=f=380,lowpass=f=3200,acrusher=bits=9:mix=0.30:mode=log,','alt':'vibrato=f=5.2:d=0.05,highpass=f=110,','kind':'highpass=f=160,',
'aufzug':'highpass=f=280,lowpass=f=3400,acrusher=bits=9:mix=0.35:mode=log,aecho=0.8:0.6:11|17:0.35|0.25,'}
NAMEN=[k for k,v in ROLLEN.items() if not isinstance(v,str)]
b=open(M+'voice.bin','rb').read(); w=np.frombuffer(b[48:],dtype=np.float32); A=w[:128000].reshape(10,-1); B=w[128000:].reshape(10,-1)
m=lambda X:np.stack([sum(X[i]*g for i,g in ROLLEN[n][0].items()) for n in NAMEN]).astype(np.float32)
open(TMP+'/rollen.bin','wb').write(np.array([len(NAMEN),50,256,len(NAMEN),8,16],dtype=np.int64).tobytes()+m(A).tobytes()+m(B).tobytes())
tts=S.OfflineTts(S.OfflineTtsConfig(model=S.OfflineTtsModelConfig(supertonic=S.OfflineTtsSupertonicModelConfig(M+'duration_predictor.onnx',M+'text_encoder.onnx',M+'vector_estimator.onnx',M+'vocoder.onnx',M+'tts.json',M+'unicode_indexer.bin',TMP+'/rollen.bin'),num_threads=2,provider='cpu')))
ohr=WhisperModel(os.environ['OHR'],device='cpu',compute_type='int8',cpu_threads=2)
ERSATZ=[("Hatice","Hatidsché"),("…","..."),("ENDE VON KAPITEL 1\n","Ende von Kapitel eins. "),("SCHIRM ENDE","Schirm Ende"),("'tschuldige","Tschuldige"),("'nen","nen"),("'ne ","ne "),("war'n se","warn se"),("hab's","habs"),("uff'n","uffn"),("war's","wars"),("wie's","wies"),("hätt et","hätt ett"),("Et wurde","Ett wurde"),("»",""),("«",""),("der... Rein","der. Rein"),("Psst.","Pst!"),("null","Null")]
def sprechtext(t):
    for a,c in ERSATZ: t=t.replace(a,c)
    if sum(c.isupper() for c in t)>.7*sum(c.isalpha() for c in t): t=re.sub(r'(^|[.!?] )(\w)',lambda m:m.group(1)+m.group(2).upper(),t.lower()) # Bildschirmtexte in Grossbuchstaben
    return t.strip()
def rein(x,r): # Stille am Rand weg, weiche Raender
    l=np.where(np.abs(x)>.008)[0]
    if len(l)==0: return x
    x=x[max(0,l[0]-int(.03*r)):l[-1]+int(.09*r)].copy(); n=int(.008*r); x[:n]*=np.linspace(0,1,n); x[-3*n:]*=np.linspace(1,0,3*n); return x
def sag(t,rolle):
    g=S.GenerationConfig(); g.sid=NAMEN.index(rolle); g.num_steps=16; g.speed=ROLLEN[rolle][1]; g.silence_scale=1.0; g.extra={'lang':'de'}
    a=tts.generate(t,g); return rein(np.array(a.samples,dtype=np.float32),a.sample_rate),a.sample_rate
def hoer(x,r):
    s,_=ohr.transcribe(librosa.resample(x,orig_sr=r,target_sr=16000),language='de',beam_size=2,condition_on_previous_text=False); return ' '.join(a.text.strip() for a in s)
ZAHL={'null':'0','zwei':'2','drei':'3','vier':'4','fünf':'5','neun':'9','zehn':'10','elf':'11','vierzehn':'14','fünfzig':'50','sechzig':'60','achtzig':'80','neunzig':'90','hundert':'100','zweihundert':'200','vierhundert':'400','dreißig':'30','vierzig':'40','achtundvierzig':'48','hundertzwanzig':'120','tausend':'1000','hunderttausend':'100000','siebzehntausend':'17000','sechs':'6','acht':'8','sieben':'7','zwölf':'12'}
def glatt(t):
    t=re.sub(r'(\d)\.(\d{3})',r'\1\2',t.lower().replace('ß','ss'))
    return ''.join(ZAHL.get(x,x) for x in re.sub(r'[^a-zäöü0-9 ]',' ',t).split())
def fehler(a,c): # Zeichenabstand ohne Leerzeichen: getrennt geschriebene Woerter zaehlen nicht
    a,c=glatt(a),glatt(c); d=list(range(len(c)+1))
    for i,x in enumerate(a,1):
        p=d[:]; d[0]=i
        for j,y in enumerate(c,1): d[j]=min(p[j]+1,d[j-1]+1,p[j-1]+(x!=y))
    return d[-1]/max(1,len(a))
def beste(t,rolle,mal):
    b=None
    for v in range(mal):
        x,r=sag(t,rolle); h=hoer(x,r); e=fehler(t.replace('Hatidsché','Hatice'),h); tempo=len(t)/(len(x)/r); q=e+(.1 if not 8<tempo<21 else 0)+(.2 if np.abs(x).max()>.98 else 0)
        if b is None or q<b[0]: b=(q,x,r,h)
        if v>=1 and b[0]<=.03: break
    return b
if __name__=='__main__':
    L=json.load(open(ziel+'/texte.json')); nur=sys.argv[1:]; pr=ziel+'/protokoll.json'; P=json.load(open(pr)) if os.path.exists(pr) else {}
    for nr,e in enumerate(L):
        aus=f"{ziel}/berlin/{e['datei']}.ogg"; rolle=ROLLEN[e['wer']]; rolle=rolle if isinstance(rolle,str) else e['wer']
        if (os.path.exists(aus) and e['wer'] not in nur and e['datei'] not in nur) or (nur and e['wer'] not in nur and e['datei'] not in nur): continue
        teile=[]; q=0; gehoert=''
        for t in re.split(r'(\([^)]*\))',e['text']): # Klammern liest die Erzaehlerin
            if not re.search(r'\w',t): continue
            wer='erz' if t.startswith('(') else rolle; q1,x,r,h=beste(sprechtext(t.strip('() ')),wer,4); q=max(q,q1); gehoert+=h+' '
            _,_,st,k=ROLLEN[wer]; p=2**(st/12); sf.write(TMP+'/a.wav',x,r)
            f=(f"rubberband=pitch={p}{':formant=preserved' if k!='kind' else ''}," if st else '')+'adeclick,equalizer=f=6800:t=q:w=2:g=-1.5,'+KLANG[k]+'apad=pad_dur=0.25'
            sp.run(['ffmpeg','-y','-v','error','-i',TMP+'/a.wav','-af',f,'-ar','44100','-ac','1',TMP+'/b.wav'],check=True); teile.append(sf.read(TMP+'/b.wav',dtype='float32')[0])
        sf.write(TMP+'/c.wav',np.concatenate(teile),44100)
        # gleiche Lautheit: erst messen, dann um genau diesen Betrag anheben
        lo=sp.run(['ffmpeg','-v','info','-i',TMP+'/c.wav','-af','loudnorm=print_format=json','-f','null','-'],capture_output=True,text=True).stderr; lo=float(json.loads(lo[lo.rindex('{'):])['input_i'])
        sp.run(['ffmpeg','-y','-v','error','-i',TMP+'/c.wav','-af',f'volume={-17-lo}dB,alimiter=limit=0.84:level=false','-c:a','libvorbis','-q:a','1',aus],check=True)
        P[e['datei']]={'wer':e['wer'],'fehler':round(q,3),'text':e['text'],'gehoert':gehoert.strip(),'lang':round(sum(map(len,teile))/44100,2)}
        json.dump(P,open(pr,'w'),ensure_ascii=False,indent=1); print(nr,e['wer'],round(q,3),'' if q<.06 else '| '+e['text']+' => '+gehoert,flush=True)
