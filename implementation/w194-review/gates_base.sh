#!/bin/bash
# W-194 review (items 5, 6): the stage's gates n119 to n121 on the fix and vanilla, n120 and n121 on next (n119 on next:
# the stage's logs); Base's `ambiguous` and `detect_ambiguities(Base)` (its pairs printed) on the three trees;
# `Compiler/inference` on the fix and vanilla. Each under `timeout`; the job's memory limit bounds them.
#     tools-local/onnode.sh -c 4 -m 24G -t 1:00:00 -- bash <this>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
G=$H/../gates
L=$H/logs/gates_base.log; echo "# gates_base $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" > $L
gate() { # label tree gate
  s=$(date +%s); out=$(nice -n 10 timeout -s KILL 1200 $R/$2/julia --startup-file=no $G/$3.jl 2>&1); rc=$?
  { [ $rc = 0 ] && echo "PASS $1 $3 ($(( $(date +%s) - s )) s)" || echo "FAIL $1 $3 (exit $rc, $(( $(date +%s) - s )) s)"; echo "$out" | grep -vE '^\s+(@|\[[0-9]+\])' | tail -22 | sed 's/^/    /'; } >> $L
}
for t in "fix wt/w194-julia" "vanilla julia-vanilla"; do set -- $t
  for g in n119_named_recursion_ends n120_named_recursion_image n121_named_recursion_trim; do gate $1 $2 $g; done
done
for g in n120_named_recursion_image n121_named_recursion_trim; do gate next julia-next $g; done
for t in "fix wt/w194-julia" "next julia-next" "vanilla julia-vanilla"; do set -- $t; J=$R/$2/julia
  f=$H/logs/base-$1-ambiguous.log; s=$(date +%s)
  nice -n 10 timeout -s KILL 900 $J --startup-file=no -e 'Base.runtests(["ambiguous"]; ncores=1)' > $f 2>&1; rc=$?
  echo "$1 ambiguous | exit $rc | $(( $(date +%s) - s )) s | $(grep -A3 -E '^Test Summary' $f | tail -2 | tr -s ' ' | tr '\n' ' ')" >> $L
  nice -n 10 timeout -s KILL 900 $J --startup-file=no -e 'using Test; a = Test.detect_ambiguities(Base); println("detect_ambiguities(Base): ", length(a)); for (m1, m2) in a; println("  pair: ", m1, "  <>  ", m2); end' >> $L 2>&1
done
for t in "fix wt/w194-julia" "vanilla julia-vanilla"; do set -- $t; J=$R/$2/julia
  f=$H/logs/base-$1-Compiler_inference.log; s=$(date +%s)
  nice -n 10 timeout -s KILL 1200 $J --startup-file=no -e 'Base.runtests(["Compiler/inference"]; ncores=1)' > $f 2>&1; rc=$?
  echo "$1 Compiler/inference | exit $rc | $(( $(date +%s) - s )) s | $(grep -A3 -E '^Test Summary' $f | tail -2 | tr -s ' ' | tr '\n' ' ')" >> $L
done
cat $L
