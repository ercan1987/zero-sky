cd /home/claude/r2
for i in 0 1 2 3 4 5 6 7 8 9; do ./welt $i 1 4 >> wfinal.log 2>&1; echo fertig $i >> wfinal.log; done
