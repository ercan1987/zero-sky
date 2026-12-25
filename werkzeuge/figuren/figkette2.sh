#!/bin/sh
cd /home/claude/figur
while ps aux | grep -q "figkett[e].sh"; do sleep 20; done
P="odile bastien pariserin lichtgarde zizi mathis yvette kellner celeste hortense gaspard berthe ossian anatole lucien agnes theo colette minou ada tanzpaar gruftler"
sh tk.sh $P assel; python3 getier.py probe assel; cp /tmp/ti.jpg /tmp/ti_assel.jpg; sh ts.sh $P; python3 getier.py satz assel; echo "satz assel $?" >> /tmp/ts.txt
