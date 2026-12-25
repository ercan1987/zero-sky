#!/bin/sh
# nachpack.sh <name> [variante ...] : genannte Varianten neu rechnen (Bereiche aus <name>.var) und neu packen
cd /home/claude/stadt; n=$1; shift; for v in "$@"; do grep "^$v " $n.var | tail -1 | while read x u w b h; do mkdir -p v_$n/varianten/$v/out; (cd v_$n/varianten/$v; VAR=$v ../../../$n 1 4 $u $w $b $h > lauf.log 2>&1); done; done
cp ${n}_varianten.json v_$n/varianten/varianten.json; python3 packen_stadt.py $n v_$n/out /home/claude/nach-der-ebbe > v_$n/pack.log 2>&1; python3 - $n <<'P'
import cv2,sys
n=sys.argv[1];Q=f'v_{n}/out/{n}_panorama';S='/home/claude/nach-der-ebbe/karten/'
cv2.imwrite(S+n+'.webp',cv2.imread(Q+'.png'),[cv2.IMWRITE_WEBP_QUALITY,94]);cv2.imwrite(S+n+'_tiefe.webp',cv2.imread(Q+'_tiefe.png',-1),[cv2.IMWRITE_WEBP_QUALITY,101])
P
tail -12 v_$n/pack.log
