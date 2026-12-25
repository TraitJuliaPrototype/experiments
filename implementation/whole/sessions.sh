#!/bin/bash
# the target session in the arms by turns, <rounds> times after one that warms the caches (a job of its own: ../whole/session.sh each); logs/session/
#     ENGINE=off tools-local/onnode.sh -c 4 -m 30G -t 3:00:00 -- bash <this> 5 base stage ahead
D=$(cd "$(dirname "$0")" && pwd); r=$1; shift; export ENGINE=${ENGINE:-off}
one() { a=$1; k=$2; if [ $a = ahead ]; then AHEAD=1 STAGE=stage bash $D/session.sh $k; else STAGE=$a bash $D/session.sh $k; fi; }
for a in "$@"; do one $a 0 > /dev/null; done
for k in $(seq $r); do for a in "$@"; do echo "$a $k errors $(one $a $k)"; done; done
