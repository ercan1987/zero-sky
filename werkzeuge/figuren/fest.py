"""Was starr an einem Knochen haengt: Waffen an der Hand, Geraete am Ruecken, Helme am Kopf"""
import bpy,numpy as np; from scipy.spatial import cKDTree
R='wrist.R'; S2='spine02'
FEST={'krause':{R:'Stock Griff Muffe x'},'bolle':{R:'Stange Huelse Haken Spitze Laterne Flamme Gitter Buegel'},'vesna':{R:'Stiel Blatt'},'hai':{R:'Stiel Motor Glut Zul -Blatt','shoulder01.L':'+Blatt',S2:'Flosse Niet','head':'Kamm'},'klinge':{R:'Griff Parier Klinge Summ Zelle','shoulder01.L':'+Blatt',S2:'Flosse Niet'},
 'schuetze':{R:'Griff Gehaeuse Kappe Lauf Lauf2 Vorder Muendung Trommel Nagel Abzug Visier Glimm','shoulder01.R':'Flosse Niet',S2:'Flasche Ventil Flg'},'horcher':{R:'Stange Isolator Zinke Funke',S2:'Schuessel Strebe Empf Halter Kasten Dach Lueft Antenne Schrank Tuerblatt Innen Platte Uhr Blatt Zeiger Schlitz Lampe Draht Kabel Text','spine01':'Halsring Schraube'},
 'kira':{R:'Lauf Kolben Kappe Kasten Abzug Muendung Speer Spitze Haken Zug Schelle','pelvis.L':'Scheibe Bo Halter Wickel+x Nabe Kurbel Griff Lampe'},'edda':{'head':'Hut Hutband Schleier'},'milo':{'head':'Helm Rand Lampe Birne Kinnriemen'},'mann':{'spine01':'Kabel'},'juno':{'head':'Muschel Polster Kn Buegel Ant',S2:'Brett Taste'}}
TOK={'head':'Hut Kinnband Maske Filter Filterk Maskband Maskl Visier Visierl Knoten Nadel Tuch Muschel Muschell Buegel Schlafm Schlafb Traene Taucherb Taucherg Schnorchel Maskb Kopfl Kopfll Haarreif Bluete Kabelz Stecker Hoer Hoerl Kopfk Anzeige_ Aug_ Ohrk Mund_ Ant Antk Schlitz_ Dutt_ Kinn_ Linse Stirnband Knotenb Kopftuch Band Teller Schirm Abz Kette_',S2:'Rumpf Kragenr_ Hals_ Fuge Niet Schalende Brustl_ Kreis Kreisl Arm Gelenk Armhand Finger Platte_ Etik Rille Tank Ventil_ Kabelr'}
FEST.update({n:TOK for n in('haruto','goro','emi','okabe','hisa','jun','sato','michiko','rika','kenta','nozomi','ringbew','nachtlaeufer','ronin','fumiko','shun','yuki','sumi','daigo','fukuhara','kaede','ren','tanuma','ogata','chiyo','masa','pendler','taucher','bastler','zehn','riese')})
FEST['abholer']={R:'Stange Fang Klemme Funke','head':'',S2:'Platte_ Leiste Strich Text Ruecken Flasche Flaschh Schelle Ventil Hahn Kupplung Leine Rippe Schlauch','spine01':'Kragen Hals_ Helm Tubus Scheibe Tiefe Bolzen Gitter Seite Seitl Lampenarm Lampe Birne Halsring Schraube Stutzen'}
import weltstadt
TOK2={k:v+' '+weltstadt.FEST2.get(k,'') for k,v in TOK.items()}; FEST.update({n:TOK2 for n in weltstadt.WER})
import re as _r
CREW='cass ivo sanne elim nuri ragna wen mika anselm kiel ida chorist'.split(); FEST.update({n:{**TOK2,'head':TOK2['head']+' Finne Blattk','spine01':'Halsring','spine02':TOK2['spine02']+' Platte_ Leiste_ Text Lampl_'} for n in CREW})
def festmachen(n,waffe):
    sc=bpy.context.scene; dg=bpy.context.evaluated_depsgraph_get()
    def pkt(o):
        e=o.evaluated_get(dg); me=e.to_mesh(); m=np.array(o.matrix_world); v=np.array([tuple(x.co) for x in me.vertices]).reshape(-1,3) if me else np.zeros((0,3)); e.to_mesh_clear(); return v@m[:3,:3].T+m[:3,3]
    W=[]
    for k,t in FEST.get(n,{}).items():
        if k==R and waffe: continue
        for o in sc.objects:
            if 'k' in o or o.type not in('MESH','CURVE'): continue
            st=o.name.split('.')[0]
            for w in t.split():
                sg=w[0] if w[0] in '+-' else ''; w=w.lstrip('+-'); xw=w.endswith('+x'); w=w[:-2] if xw else w
                if st!=w: continue
                p=pkt(o)
                if not len(p) or (sg=='-' and p[:,0].mean()>0) or (sg=='+' and p[:,0].mean()<0) or (xw and p[:,0].mean()<.13): continue
                o['k']=k
                if k==R: W.append(p)
    if W: # Wicklungen auf dem Stiel mitnehmen
        t=cKDTree(np.concatenate(W))
        for o in sc.objects:
            if 'k' not in o and o.type in('MESH','CURVE') and o.name.startswith(('Wickel','Seil')):
                p=pkt(o)
                if len(p) and t.query(p)[0].max()<.034: o['k']=R
