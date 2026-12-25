#!/bin/sh
cd /home/claude/stadt
while ps aux | grep -q "stadtkette[2].sh"; do sleep 30; done
for n in "$@"; do sh stadt.sh $n voll; done
