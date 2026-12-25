#!/bin/sh
# stadt.sh <name>            : uebersetzen, grobe Uebersicht, Vorschau, Erreichbarkeit
# stadt.sh <name> aus U V B H NR : Ausschnitt mit offenen Haeusern nach /tmp/k_NR.jpg
# stadt.sh <name> voll       : volle Aufloesung im Hintergrund nach v_<name>/out, danach Varianten und Packen ins Spiel
cd /home/claude/stadt; n=$1; SP=/home/claude/warte/pack; mkdir -p $SP/karten
case "$2" in
 "") gcc -O3 -march=native -ffast-math -w -o $n $n.c -lm -lpthread 2>&1 | head -30; ./$n 8 1 2>&1 | grep -v zeile; python3 sicht.py $n .125; python3 pruef.py $n;;
 aus) mkdir -p tt/out; cd tt; ../$n 2 1 $3 $4 $5 $6 2>&1 | grep -v "zeile\|prims\|kram"; python3 ../blick.py $7 $n $8;;
 voll) mkdir -p v_$n/out v_$n/varianten; cp $n v_$n/$n; cd v_$n; ./$n 1 4 > lauf.log 2>&1
   if [ -f ../$n.var ]; then while read v u w b h; do [ -z "$v" ] && continue; mkdir -p varianten/$v/out; (cd varianten/$v; VAR=$v ../../$n 1 4 $u $w $b $h > lauf.log 2>&1); done < ../$n.var; cp ../${n}_varianten.json varianten/varianten.json; fi
   cd ..; python3 packen_stadt.py $n v_$n/out $SP > v_$n/pack.log 2>&1; python3 - $n <<P
import cv2,sys
n=sys.argv[1];Q=f'v_{n}/out/{n}_panorama';S='$SP/karten/'
cv2.imwrite(S+n+'.webp',cv2.imread(Q+'.png'),[cv2.IMWRITE_WEBP_QUALITY,94]);cv2.imwrite(S+n+'_tiefe.webp',cv2.imread(Q+'_tiefe.png',-1),[cv2.IMWRITE_WEBP_QUALITY,101])
P
   mkdir -p ../warte/$n; for f in $n.stadt $n.webp ${n}_tiefe.webp; do mv $SP/karten/$f ../warte/$n/karten+$f; done
   echo fertig >> v_$n/pack.log;;
esac
