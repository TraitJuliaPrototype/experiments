#!/bin/bash
# chk1-review: the libraries of alt.py, as copies of the stage's under wt/chk1r-work.   mk.sh <rule[+rule…]>…
H=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H/../../.." && pwd)
for k in "$@"; do M=$W/chk1r-work/alt-$k; rm -rf $M; mkdir -p $M; cp -r $W/chk1-snap/{src,Project.toml,Manifest.toml} $M/; python3 $H/alt.py $k $M/src/bounds.jl && echo made $k; done
