#!/bin/sh
# tk.sh name... : Puppen nacheinander, Fehler ins Protokoll
cd /home/claude/figur; for n in "$@"; do s=$(date +%s); timeout 1500 python3 puppen.py $n > /tmp/tk_$n.log 2>&1; echo "$n $? $(($(date +%s)-s))s $(grep Error /tmp/tk_$n.log|tail -1)" >> /tmp/tk.txt; done
