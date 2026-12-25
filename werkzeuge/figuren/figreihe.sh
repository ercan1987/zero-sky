#!/bin/sh
cd /home/claude/figur
stadt() { M=$1; shift; echo "== $M $(date +%H:%M)" >> /tmp/tk.txt; sh tk.sh "$@"; [ $M != - ] && sh tk.sh $M; echo "== $M $(date +%H:%M)" >> /tmp/ts.txt; sh ts.sh "$@"; [ $M != - ] && { timeout 1500 python3 getier.py satz $M > /tmp/ts_$M.log 2>&1; echo "satz $M $?" >> /tmp/ts.txt; }; }
while pgrep -f "/tmp/figkette2.sh" >/dev/null; do sleep 10; done
stadt - graf solange
stadt molch cemal defne teemann kaper nesrin ferhat zeynep halil mihrimah ilyas asli barbaros safiye emre ece hayri angler drehende badegast haendlerin oksana perihan selim
stadt skorpion samira yunus fellache graeber farouk hagedorn reisender nura hamdi mariam zaid tarek hassan salma sayed ziko basari kairenerin koch idris layla
stadt goldfalke karim pagenbot mona noura durst urs latifa moza khalfan viktor amal whitcombe ibtisam lulu goldhaendler kunde emirati eisleute faisal solberg
stadt affe anaya rao kabelwolf bootsfrau meera ismail bote mathur sunil gauri fatima cyrus lata devika bobby harish razia nandu chotu leela passant farhan vasanti
stadt grille shen wei arbeiter pfaender zhong ruan bao meijing fuyu zhou xu nainai ming lao oper liu chen qiu tante anwohner lin tao
stadt jaguar luana onca pranke taenzerin valdir rosangela otavio iracema tiao nazare bira duda zeca dalva jonas amaro helena marlon matemann bewohner caua ivone
