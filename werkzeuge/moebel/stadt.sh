# sh stadt.sh <programm>  -> out/<name>_g0.raw, _g1.raw, _mb.txt, _nm.txt
set -e; cd /home/claude/moebel; rm -rf q_$1; mkdir -p q_$1 out; cp /home/claude/nach-der-ebbe/werkzeuge/stadt/*.h /home/claude/nach-der-ebbe/werkzeuge/stadt/$1.c q_$1/
printf '\n#define MIW IW\n#define MIH IH\n#define MKX 48.f\n#define MKY 24.f\n#include "../moebel.h"\n#define lauf(n,c,v) moebel(n)\n' >> q_$1/lauf.h
gcc -O2 -march=native -ffast-math -w -finstrument-functions -finstrument-functions-exclude-file-list=core.h -o q_$1/p q_$1/$1.c -lm -lpthread
nm q_$1/p > out/$1_nm.txt; ./q_$1/p 4 1 
