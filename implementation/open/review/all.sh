#!/bin/bash
# several files of programs, one after another in pairs:   A=fix tools-local/onnode.sh -c 20 -m 100G -- bash <this> p1 p2 …
H=$(cd "$(dirname "$0")" && pwd); export N=${N:-10}
bash $H/cases.sh $1; shift
for p in "$@"; do bash $H/cases.sh $p & (( ++k % 2 == 0 )) && wait; done; wait
