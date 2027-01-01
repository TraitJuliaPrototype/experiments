#!/bin/bash
# Julia's own tests on an arm, a process each.   A=<arm> tools-local/onnode.sh -c 12 -m 80G -t 2:00:00 -- bash <this> [test …]        logs/jltests-<A>.log
source "$(dirname "$0")/common.sh"; L=$H/logs/jltests-$A.log; export JULIA_CPU_THREADS=2 JULIA_LOAD_PATH="@:@v#.#:@stdlib" L JT J; T=$(mktemp -d -p $TMPDIR); export T
one() { cd $JT/test; timeout -s KILL 4000 $J -e "Base.runtests([\"$1\"]; ncores = 2)" > $T/${1//\//_} 2>&1; c=$?; { echo "== $1 (exit $c)"; grep -a "Overall\|SUCCESS\|FAILURE\|Test Failed\|Error During Test\|Expression:" $T/${1//\//_} | cut -c1-240 | head -40; } > $T/${1//\//_}.s; }; export -f one
header > $L; ts=(${*:-core subtype arrayops broadcast tuple sets dict iterators show Compiler/inference Compiler/AbstractInterpreter Compiler/invalidation})
printf '%s\n' ${ts[@]} | xargs -P 6 -I{} bash -c 'one {}'; for t in ${ts[@]}; do cat $T/${t//\//_}.s; done >> $L; rm -rf $T; cat $L
