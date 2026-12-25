#!/bin/sh
# stand.sh weg <stadt...> : noch nicht fertige Staedte beiseite legen (alter Stand aus git); stand.sh her <stadt...> : zurueckholen
cd /home/claude/nach-der-ebbe; w=$1; shift; mkdir -p /home/claude/warte
for o in "$@"; do W=/home/claude/warte/$o; mkdir -p $W
 for f in skripte/gross/$o.gd skripte/gross/$o.gd.uid skripte/staedte/$o.gd karten/$o.stadt karten/$o.webp karten/${o}_tiefe.webp; do b=$(echo $f | tr / +)
  if [ $w = weg ]; then if [ -f $f ] && ! git diff --quiet HEAD -- $f 2>/dev/null || { [ -f $f ] && ! git ls-files --error-unmatch $f >/dev/null 2>&1; }; then mv $f "$W/$b"; git checkout -q HEAD -- $f 2>/dev/null; fi
  else [ -f "$W/$b" ] && mv "$W/$b" $f; fi; done
 # Gastmarken in folgen.gd
 case $o in istanbul) a=g3;; london|paris) a=g4;; kairo) a=g4;; dubai) a=p6;; shanghai) a=g3;; *) a=nixnix;; esac
 if [ $w = weg ]; then sed -i "s/^\(\t\"$o\": {\"\)weg7\"/\1$a\"/" skripte/folgen.gd; else sed -i "s/^\(\t\"$o\": {\"\)$a\"/\1weg7\"/" skripte/folgen.gd; fi
done; git status --short | grep -v figuren | grep -v portraits; true
