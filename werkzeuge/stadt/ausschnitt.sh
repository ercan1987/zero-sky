# ausschnitt.sh name U V breite hoehe nummer
cd /home/claude/stadt/tt && ../tokio 2 1 $1 $2 $3 $4 2>&1 | grep -v "zeile\|prims" ; python3 ../blick.py $5 tokio
