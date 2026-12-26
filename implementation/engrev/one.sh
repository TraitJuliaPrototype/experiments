#!/bin/bash
# cases of real packages, side by side:   [ENGINE=off] bash one.sh <case…>
cd "$(dirname "$0")"; e=${ENGINE:-on}; for c in "$@"; do ../../../../tools-local/onnode.sh -c 6 -m 30G -t 20:00 -- env ENGINE=$e bash $PWD/cases/three.sh $c > logs/three-$c-$e.log 2>&1 & done; wait
