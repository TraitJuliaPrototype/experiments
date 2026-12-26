#!/bin/bash
# corpus.sh <MEM>...: the must-refuse corpus (../must-refuse/run.jl) in a session whose compiler has the trial; a line per row in logs/corpus-<MEM>.log, and the rows whose verdict is another than the first mode's
#   tools-local/onnode.sh -c 4 -t 40:00 -- bash <here>/corpus.sh base pre
source "$(dirname "$0")/env.sh"
$J --startup-file=no --project=$TWP -e 'using TraitWorld'
one() { mode_of $1; { head_of; $J --startup-file=no --project=$TWP -e 'while !isempty(ARGS); include(popfirst!(ARGS)); end' $([ $MEM = built ] || echo $H/trial.jl) $H/../must-refuse/run.jl; } > $H/logs/corpus-${ARM:-$1}.log 2>&1; }
for m in "$@"; do one $m & done; wait
for m in "$@"; do echo "== $m"; grep -av "^MEM" $H/logs/corpus-$m.log | tail -4; diff <(grep -av "^MEM" $H/logs/corpus-$1.log | tail -n +2) <(grep -av "^MEM" $H/logs/corpus-$m.log | tail -n +2) | head -40; done
