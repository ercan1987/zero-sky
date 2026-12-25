#!/bin/sh
cd /home/claude/figur; for n in "$@"; do s=$(date +%s); timeout 1500 python3 saetze.py ${n}_0 > /tmp/ts_$n.log 2>&1; r=$?; [ $r = 0 ] && rm -f puppen/$n.npz; echo "satz $n $r $(($(date +%s)-s))s $(grep Error /tmp/ts_$n.log|tail -1)" >> /tmp/ts.txt; done
