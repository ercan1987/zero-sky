#!/bin/sh
# Rechnet die austauschbaren Kartenteile von Tokio in voller Aufloesung: varianten.sh <programm> <zielordner>
# Zeilen: name U V breite hoehe (Breite und Hoehe durch 8 teilbar)
P=$(readlink -f $1); Z=$2; mkdir -p $Z
while read n u v w h; do mkdir -p $Z/$n/out; echo "$n $u $v $w $h"; (cd $Z/$n && VAR=$n $P 1 4 $u $v $w $h 2>&1 | grep -v zeile); done <<L
basis -7 -58 1504 2000
basis_laternen -70.5 73.5 1104 720
bild_leute -7 -58 1504 2000
bild_himmel -7 -58 1504 2000
bild_werbung -7 -58 1504 2000
hund_da -27 -25 504 504
hund_weg -76 -86 504 504
L
