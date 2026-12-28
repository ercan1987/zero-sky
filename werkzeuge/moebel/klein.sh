# sh klein.sh maps|welt <nr>
set -e; cd /home/claude/moebel; W=/home/claude/nach-der-ebbe/werkzeuge/renderer; mkdir -p k; cp $W/*.h $W/*.c k/
if [ ! -x k/$1.p ] || [ moebel.h -nt k/$1.p ]; then sed -i 's/^ if(nl>=128).*$/ moebel(NAME_);return 0;/' k/$1.c
sed -i 's/^int main(/#define KLEIN\n#define MIW IW\n#define MIH IH\n#define MKX MKX_\n#define MKY MKY_\n#include "..\/moebel.h"\nint main(/' k/$1.c
N='nn'; [ $1 = maps ] && N='nm[SC]'
gcc -O2 -march=native -ffast-math -w "-DNAME_=$N" -DMKX_=$KX -DMKY_=$KY -finstrument-functions -finstrument-functions-exclude-file-list=core.h -o k/$1.p k/$1.c -lm -lpthread; fi
nm k/$1.p > out/$1_nm.txt; ./k/$1.p $2 4 1
