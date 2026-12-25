"""python3 werkzeuge/stadt_einbau.py <stadt> <figur> ... : alte kleine Karte entfernen, neue Figuren vom Hauptpaket ausnehmen, Bildguete der Figuren setzen"""
import sys,os,re,glob
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); o=sys.argv[1]; N=sys.argv[2:]
for f in [f'szenen/karten/{o}.tscn',f'karten/{o}.json',f'karten/{o}_dinge.webp',f'karten/{o}_dinge.webp.import']:
    if os.path.exists(f): os.remove(f); print('weg',f)
p='export_presets.cfg'; s=open(p).read(); m=re.search(r'exclude_filter="([^"]*)"',s); L=m.group(1).split(',')
for n in N:
    for e in(f'figuren/{n}_0.webp',f'figuren/{n}_0.json'):
        if e not in L: L.append(e)
    i=f'figuren/{n}_0.webp.import'
    if os.path.exists(i): t=open(i).read(); open(i,'w').write(re.sub(r'compress/lossy_quality=[0-9.]+','compress/lossy_quality=0.78',t))
    else: print('fehlt',i)
s=s.replace(m.group(0),'exclude_filter="'+','.join(L)+'"'); open(p,'w').write(s)
