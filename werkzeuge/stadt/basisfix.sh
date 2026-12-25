#!/bin/sh
# basisfix.sh stadt "name u v b h" ... : Ausbesserungen der Grundfassung rechnen (vorher stadt.sh <stadt> laufen lassen), neu packen, in die Ablage legen
cd /home/claude/stadt; n=$1; shift; J=""
for q in "$@"; do set -- $q; mkdir -p v_$n/varianten/$1/out; (cd v_$n/varianten/$1; ../../../$n 1 4 $2 $3 $4 $5 > lauf.log 2>&1); J="$J $1:$2:$3"; done
python3 - $n $J <<'P'
import json,shutil,sys
n=sys.argv[1];v=f'/home/claude/stadt/v_{n}/';a=json.load(open(v+f'out/{n}.json'));b=json.load(open(f'/home/claude/stadt/out/{n}.json'));assert a['dinge']==b['dinge'],'Reihenfolge';a['marks']=b['marks'];json.dump(a,open(v+f'out/{n}.json','w'))
for e in('grid','hz'):shutil.copy(f'/home/claude/stadt/out/{n}_{e}.raw',v+'out/')
j=json.load(open(v+'varianten/varianten.json'));neu={}
for q in sys.argv[2:]:k,u,w=q.split(':');neu[k]={'mitte':[float(u),float(w)]}
json.dump({**neu,**{k:x for k,x in j.items() if k not in neu}},open(v+'varianten/varianten.json','w'))
P
SP=/home/claude/warte/pack; mkdir -p $SP/karten; python3 packen_stadt.py $n v_$n/out $SP > v_$n/pack.log 2>&1; mv $SP/karten/$n.stadt ../warte/$n/karten+$n.stadt; grep "UNSICHT\|Error\|fertig" v_$n/pack.log
