#!/bin/sh
# einbau.sh <stadt> <monster> <figuren...>: Portraets mischen, Bildsaetze und Portraets ins Spiel, Verweise auf alte Saetze umstellen, alte loeschen
o=$1; M=$2; shift 2; R=/home/claude/nach-der-ebbe
cd /home/claude/figur; python3 - $o <<'P'
import cv2,sys
o=sys.argv[1];a=cv2.imread(f'/home/claude/nach-der-ebbe/karten/{o}.webp');cv2.imwrite(f'/home/claude/figur/{o}_bg.png',cv2.resize(a,(2560,1536),interpolation=cv2.INTER_AREA))
P
python3 /tmp/misch.py "$@"; for n in "$@"; do [ -f satz/${n}_0.webp ] || echo "SATZ FEHLT $n"; [ -f portraet/$n.png ] || echo "PORTRAET FEHLT $n"; done
sh /tmp/einb.sh "$@" > /tmp/einb.log 2>&1; python3 $R/werkzeuge/figuren/einbauen.py ${M}_0; python3 /tmp/mpor.py $M
cd $R; python3 werkzeuge/stadt_einbau.py $o "$@" $M
python3 - $o "$@" <<'P'
import sys,re,glob,os
o,N=sys.argv[1],sys.argv[2:]; os.chdir('/home/claude/nach-der-ebbe'); weg=set()
for f in glob.glob(f'skripte/*/{o}.gd')+['skripte/folgen.gd','skripte/reise.gd','skripte/daten.gd']:
    s=open(f).read()
    def q(m):
        if m.group(1) in N and m.group(2)!='0': weg.add(m.group(1)+'_'+m.group(2)); return f'"{m.group(1)}_0"'
        return m.group(0)
    t=re.sub(r'"([a-z]+)_(\d)"(?=[,}])',q,s)
    if t!=s: open(f,'w').write(t); print('umgestellt',f)
p='export_presets.cfg';s=open(p).read()
for w in weg:
    if any(w in open(f).read() for f in glob.glob('skripte/**/*.gd',recursive=True)): print('noch gebraucht',w); continue
    for f in glob.glob(f'figuren/{w}.*'): os.remove(f)
    for e in('webp','json'): s=s.replace(f'figuren/{w}.{e},','')
open(p,'w').write(s); print('alt weg',sorted(weg))
P
timeout 400 /home/claude/tools/godot --headless --path . --import > /tmp/imp.log 2>&1; grep -a "^ERROR" /tmp/imp.log | head -3
timeout 250 /home/claude/tools/godot --headless --path . res://test/pruefe_dialoge.tscn 2>&1 | tail -2
