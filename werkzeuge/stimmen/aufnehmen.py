"""Nimmt die Saetze einer Rolle nach ihren Vorbildern auf. Aufruf: python3 aufnehmen.py horcher hatice [...]
Was in stimmen/berlin/ schon liegt, wird uebersprungen, man kann also jederzeit abbrechen und weitermachen."""
import sys,os,json,subprocess as sp,numpy as np,soundfile as sf; import qwen as q
ZIEL=q.repo+'/stimmen/berlin'; TMP=q.Q+'/roh'; os.makedirs(ZIEL,exist_ok=True); os.makedirs(TMP,exist_ok=True)
VB=json.load(open(q.hier+'/vorbilder/texte.json')); P=q.repo+'/stimmen/protokoll.json'; prot=json.load(open(P)) if os.path.exists(P) else {}
def vorbild(x):
    n=q.regie.get('vorbild',{}).get(x['datei'],q.rolle(x['wer'])); w=f'{TMP}/v_{n}.wav'
    if not os.path.exists(w): sp.run(['ffmpeg','-v','error','-y','-i',f'{q.hier}/vorbilder/{n}.ogg','-ar','24000','-ac','1',w],check=True)
    return w,VB[n]
def fertig(roh,ziel,wer=''): # Stille weg, gleiche Lautheit, weiche Raender
    x,r=sf.read(roh); h=int(.02*r); e=np.sqrt(np.convolve(x**2,np.ones(h)/h,'same')); l=np.where(e>.006)[0]
    if len(l): x=x[max(0,l[0]-int(.05*r)):l[-1]+int(.15*r)]
    n=int(.01*r); x[:n]*=np.linspace(0,1,n); x[-4*n:]*=np.linspace(1,0,4*n); sf.write(TMP+'/f.wav',x,r)
    sp.run(['ffmpeg','-v','error','-y','-i',TMP+'/f.wav','-af',','.join(filter(None,[q.regie.get('klang',{}).get(wer),'loudnorm=I=-18:TP=-1.5:LRA=14'])),'-ar','24000','-ac','1','-c:a','libvorbis','-q:a','4',ziel],check=True); return len(x)/r
def guete(x,f): # klein ist gut: Verstaendlichkeit, Stimmgleichheit, Tempo
    t=q.sprechtext(x['text'],x['wer']); h=q.hoer(f); e=min(q.fehler(v.replace('Hatidsché','Hatice'),h) for v in(t,q.sprechtext(x['text'],x['wer'],True))); a=float(q.stimme(f)@q.stimme(vorbild(x)[0])); d=sf.info(f).duration; z=len(t)/d
    kurz=len(t)<40; return e+max(0,(.35 if kurz else .55)-a)+(.2 if z<(3 if kurz else 6) or z>22 else 0),e,a,d,h
REIHE=sys.argv[1:] or list(q.regie['rollen']); GRUPPE=8
alle=[x for w in REIHE for x in q.texte if q.rolle(x['wer'])==w and not os.path.exists(f"{ZIEL}/{x['datei']}.ogg")]
print(len(alle),'Saetze offen',flush=True)
for a in range(0,len(alle),GRUPPE): # kleine Gruppen, damit nach einem Abbruch wenig verloren ist
    offen=alle[a:a+GRUPPE]; best={}
    for runde in range(3):
        if not offen: break
        q.rechne([(f"{TMP}/{x['datei']}_{runde}.wav",101+runde,*vorbild(x),None,q.sprechtext(x['text'],x['wer'])) for x in offen],'nachbau',900); rest=[]
        for x in offen:
            f=f"{TMP}/{x['datei']}_{runde}.wav"; k=x['datei']
            if os.path.exists(f):
                g=guete(x,f)
                if k not in best or g[0]<best[k][0][0]: best[k]=(g,f)
            if k not in best or (best[k][0][0]>.1 and runde<2): rest.append(x); continue
            g,f=best[k]; s=fertig(f,f'{ZIEL}/{k}.ogg',x['wer']); prot[k]=dict(wer=x['wer'],guete=round(g[0],3),fehler=round(g[1],3),stimme=round(g[2],2),sek=round(s,1),versuche=runde+1,gehoert=g[4]); json.dump(prot,open(P,'w'),ensure_ascii=False,indent=0)
            print(x['wer'],k,'Versuch',runde+1,'Fehler',round(g[1],3),'Stimme',round(g[2],2),round(s,1),'s',flush=True)
        offen=rest
