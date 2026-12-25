#!/bin/sh
# pruefen.sh <stadt>: Platz, Umzug, gruendlich
o=$1; for m in "platz 420 $o" "umzug 200 $o" "gruendlich 580 $o ${2:-8}"; do set -- $m; echo "== $m"; sh /tmp/bot3.sh "$@" | grep -v " \[[0-9]*\] " | grep -E "FEHLER|BOT|SCRIPT|Siege|geladen|fertig|gesehen|nie:|umzug" | cut -c1-1800; done
