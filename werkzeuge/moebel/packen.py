"""Macht aus der Moebelliste (out/<karte>_mb.txt, _g0.raw, _g1.raw) die Datei karten/<karte>.moebel fuer das Spiel.
Aufruf: python3 packen.py [karte ...]   Aufbau der Datei: gzip( u32 Laenge, JSON, Bitmasken )"""
import sys,os,json,gzip,struct,glob,collections,numpy as np
A='/home/claude/moebel/out'; Z='/home/claude/nach-der-ebbe/karten'
KLEIN={'quadriga':'maps','oberbaum':'maps','kuppel':'maps','teufelsberg':'maps'}
STADT={'alex':'berlin'}
# Bauweise -> Art im Spiel. Was hier fehlt, bleibt stumm.
ART=dict(regal='regal',buecher='buecher',schrank='schrank',kueche='kueche',theke='theke',nudelbar='garkueche',wurstwagen='garkueche',stall='stand',
 kugelkasten='spielautomat',spielkiste='spielautomat',stapelkiste='kiste',crate='kiste',container='container',barrel='fass',barrelL='fass',fass='fass',muell='muell',haufen='haufen',trumm='truemmer',roboterhaufen='haufen',
 auto_='auto',sportwagen='auto',taxi='auto',bus='bus',doppelbus='bus',tram='bahn',bahnwagen='bahn',strassenbahn='bahn',zug='bahn',wagen='bahn',wagen_='karren',rikscha='karren',
 bett='bett',liege='liege',futon='bett',sofa='sofa',stuhl='stuhl',hocker='stuhl',bank='bank',kirchbank='bank',tisch='tisch',tafel='esstisch',kaffeetisch='esstisch',flachtisch='tisch',wanne='wanne',ofen='ofen',feuertonne='feuer',campfire='feuer',
 pult='pult',kasten_='kasten',serverrack='server',generator='generator',fernseher='fernseher',automat='automat',automaten='automat',telefonzelle='telefon',briefkasten='briefkasten',saeulenpost='briefkasten',zeitungsbox='zeitung',
 uhr='uhr',bahnuhr='uhr',litfass='plakat',morris='plakat',neptun='brunnen',platzbrunnen='brunnen',pflanze='pflanze',sonnenblume='blume',rosenkasten='blume',beete='beet',topf='pflanze',baum='baum',baumtot='baum',palme='palme',busch='busch',bambus='busch',urwald='busch',pilz='pilz',
 peitsche='laterne',laterne='laterne',laterneR='laterne',laterne_='laterne',lamp='laterne',gaslaterne='laterne',kandelaber='laterne',brueckenlampe='laterne',poller='poller',ampel='ampel',haengeampel='ampel',strassenschild='schild',kegel='kegel',hydrant='hydrant',
 wrackboot='boot',rowboat='boot',upboat='boot',yacht='boot',feluke='boot',hulk='wrack',anchor='anker',buoy='boje',coil='tau',whale='wal',dampfrohr='rohr',pipeline='rohr',masten='mast',mast='mast',
 sailtent='zelt',huette='huette',iglu='zelt',waschleine='waesche',haengewaesche='waesche',zugwaesche='waesche',rad='rad',katze_='katze',katze='katze',kamel_='kamel',rabe='rabe',pinguin='pinguin',loewe='statue',puppe='puppe',roboter='roboter',
 gemaelde='gemaelde',spiegel_='spiegel',teppich='teppich',schirm='schirm',schaedelwand='schaedel',trommel='trommel',karussell='karussell',pferd='statue',pyramide='pyramide',sphinx_='sphinx',obelisk='obelisk',
 dish='schuessel',antenne='antenne',wassertank='tank',taubenturm='taubenturm',still='brennerei',eisklotz='eis',mondtor='tor',torii='tor',leinwand='leinwand',riesenrad='riesenrad',leuchtturm='leuchtturm',fence='zaun',rock='fels',coral='koralle',weeds='tang',
 treibgut=None,neon='leuchtschrift',schild='leuchtschrift',hneon='leuchtschrift',senk='leuchtschrift',lampion='lampion',mosaiklampen='lampion',noren='vorhang',fernsehturm='fernsehturm',korb='korb',maschendraht='zaun',schornstein='schornstein',serverracks='server')
BEHAELT={'regal','buecher','schrank','kueche','theke','garkueche','stand','kiste','container','fass','muell','haufen','auto','bus','bahn','karren','bett','liege','sofa','tisch','esstisch','ofen','pult','kasten','server','automat','briefkasten','zeitung','boot','wrack','zelt','huette','roboter','truemmer','waesche','telefon','korb'}
ORDNUNG=sorted(set(v for v in ART.values() if v)|{'buecherregal'})
def lies(o):
    n=f'{A}/{STADT.get(o,o)}_nm.txt'
    if not os.path.exists(n): n=f'{A}/{KLEIN.get(o,"welt")}_nm.txt'
    nm={int(p[0],16):p[2] for p in(l.split() for l in open(n)) if len(p)==3}
    F=[];G=[]
    for l in open(f'{A}/{o}_mb.txt'):
        p=l.split()
        if p[0]=='M': w,h=int(p[1]),int(p[2])
        elif p[0]=='F': F.append((nm.get(int(p[1],16),'?').split('.')[0],int(p[2]),int(p[3]),int(p[4]),int(p[5])))
        else: G.append([int(p[1])]+[float(x) for x in p[2:8]]+[int(p[8]),int(p[9]) if len(p)>9 else 0])
    g=[np.fromfile(f'{A}/{o}_g{i}.raw',np.uint16).reshape(h,w) for i in(0,1)]
    return F,np.array(G),g,w,h
def packe(o):
    F,G,g,w,h=lies(o); ng=len(G); wem=np.full(ng+2,-1); S=[]
    for f,a,b,t,_ in F: # aussen vor innen: Aufrufe stehen in Reihenfolge des Betretens
        k=ART.get(f)
        if not k or b<=a: continue
        idx=[i for i in range(a,b) if wem[i]<0 and G[i,7]==0]
        if not idx: continue
        # weit auseinander liegende Teile (Muelltonnen, Regalreihen) bleiben ein Ding
        S.append((k,idx,f)); wem[idx]=len(S)-1
    aus=[];blob=bytearray();N=118 if w>1000 else 44
    lut=np.full(65536,-1,np.int32); lut[1:ng+1]=wem[:ng]
    M=[lut[x] for x in g]; box=[]
    ys={}
    for p in(0,1):
        yy,xx=np.nonzero(M[p]>=0); v=M[p][yy,xx]; o_=np.argsort(v,kind='stable'); v,yy,xx=v[o_],yy[o_],xx[o_]; s=np.r_[0,np.nonzero(np.diff(v))[0]+1,len(v)]
        for a,b in zip(s[:-1],s[1:]):
            if b>a: ys[(p,int(v[a]))]=(yy[a:b],xx[a:b])
    st=collections.Counter()
    for i,(k,idx,f) in enumerate(S):
        q=G[idx]
        if k=='regal' and q[:,8].max()/max(.5,max(q[:,4].max()-q[:,1].min(),q[:,5].max()-q[:,2].min()))>30: k='buecherregal' # dicht an dicht: Buecher
        lo=q[:,1:4].min(0); hi=q[:,4:7].max(0); hausid=int(q[0,0])
        cx,cy=(lo[0]+hi[0])/2,(lo[1]+hi[1])/2
        a,b=ys.get((0,i)),ys.get((1,i)); na=0 if a is None else len(a[0]); nb=0 if b is None else len(b[0])
        nutz=(b,1) if nb>na*1.05+4 else (a,0)  # im Haus erst zu sehen, wenn das Dach offen ist
        if nutz[0] is None or len(nutz[0][0])<14: st['unsichtbar']+=1; continue
        yy,xx=nutz[0]; x0,y0,x1,y1=xx.min(),yy.min(),xx.max()+1,yy.max()+1
        m=np.zeros((y1-y0,x1-x0),np.uint8); m[yy-y0,xx-x0]=1
        bits=np.packbits(m,axis=None,bitorder='little').tobytes()
        aus.append([ORDNUNG.index(k),round(float(cx+N),1),round(float(cy+N),1),round(float(lo[2]),1),round(float(hi[2]),1),int(x0),int(y0),int(x1-x0),int(y1-y0),len(blob),nutz[1],round(float(hi[0]-lo[0]),1),round(float(hi[1]-lo[1]),1)]); blob+=bits; st[k]+=1
    js=json.dumps({'arten':ORDNUNG,'d':aus},separators=(',',':')).encode()
    r=gzip.compress(struct.pack('<I',len(js))+js+bytes(blob),9); open(f'{Z}/{o}.moebel','wb').write(r); print(o,len(aus),len(r)//1024,'KB',dict(st.most_common(60)))
    return aus,M,S
if __name__=='__main__':
    l=sys.argv[1:] or [os.path.basename(f)[:-7] for f in sorted(glob.glob(A+'/*_mb.txt'))]
    for o in l: packe(o)
