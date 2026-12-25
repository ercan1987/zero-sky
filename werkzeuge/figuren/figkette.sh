#!/bin/sh
cd /home/claude/figur
while ps aux | grep -q "tk.s[h] sterling"; do sleep 20; done
rm -f portraet/sterling.png portraet/sterling_roh.png
sh tk.sh sterling kaiman nebelhund
for t in kaiman nebelhund; do timeout 1500 python3 getier.py probe $t > /tmp/pr_$t.log 2>&1; cp /tmp/ti.jpg /tmp/ti_$t.jpg; done
sh ts.sh sterling maeve bieter eintreiber lou opal benny gus ruth halima florence earl priya stavros dez brueckler dachlaeufer mieterin dot ezra
for t in kaiman nebelhund; do timeout 1500 python3 getier.py satz $t > /tmp/ts_$t.log 2>&1; echo "satz $t $?" >> /tmp/ts.txt; done
sh tk.sh imogen pip lotse ratte marsh fenn winnie cyril mabel amara barnaby rashid kit constance reginald enid gardist schlicker schirmdame abgeordneter
sh ts.sh imogen pip lotse ratte marsh fenn winnie cyril mabel amara barnaby rashid kit constance reginald enid gardist schlicker schirmdame abgeordneter
