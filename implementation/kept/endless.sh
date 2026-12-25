#!/bin/bash
# endless.sh <seed>...: the sweep's seeds that do not end: each entry asked by the check, and inferred as a session infers it, with LIMIT seconds; by ARM (../kept-review/env.sh)
source "$(dirname "$0")/../kept-review/env.sh"; head_of; export LIMIT=${LIMIT:-60} KH=$(cd "$(dirname "$0")" && pwd) J TWP T=$(mktemp -d); export -f jl
one() { jl $KH/endless.jl $1 $2 $3 2> /dev/null | tail -1 | grep ended > $T/$1-$2-$3 || echo "no end in $LIMIT s" > $T/$1-$2-$3; }; export -f one
for s in "$@"; do for k in 1 2 3 4; do for h in check session; do echo "$s $k $h"; done; done; done | xargs -P ${P:-12} -L1 bash -c 'one $0 $1 $2'
for s in "$@"; do for h in check session; do echo "seed $s, $h: $(for k in 1 2 3 4; do echo -n "$(cat $T/$s-$k-$h); "; done)"; done; done
