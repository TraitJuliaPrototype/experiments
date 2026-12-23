#!/bin/bash
# ne8-review (E-760): the probe table's arms: the stage and the checking session on w352-julia and on ne5r-julia, and the
# trial fix (`trial.diff`).    tools-local/onnode.sh -c 40 -t 1:30:00 -m 120G -- bash <this> <label>
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd); l=$1
python3 $H/mkpkgs.py $W/ne8r-depot/pkgs > /dev/null
( bash $H/probe.sh $l-image; FROM=source bash $H/probe.sh $l-session ) > /dev/null &
( JT=$W/ne5r-julia bash $H/probe.sh $l-image-ne5r; JT=$W/ne5r-julia FROM=source bash $H/probe.sh $l-session-ne5r ) > /dev/null &
LIB=$W/ne8r-tw bash $H/probe.sh $l-trial > /dev/null &
LIB=$W/ne7-tw FROM=source bash $H/probe.sh $l-session-ne7 > /dev/null &
wait
for a in image session image-ne5r session-ne5r session-ne7 trial; do echo "== $a"; grep 'LoadError: B\|WRONG\|PASS HELD\|stricter\|no answer\|wrong acc\|none-\|^  (the' $H/logs/probe-$l-$a.log | cut -c1-170; done
