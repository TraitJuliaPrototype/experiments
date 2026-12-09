#!/bin/bash
# FT-6's gates while they are kept in ft6/gates/ (README): n86_base_declared (with the library) and n87_trim_base_fixes.
#     tools-local/onnode.sh -c 8 -t 1:00:00 -- bash experiments/implementation/ft6/staged_gates.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1
log=$H/logs/staged-gates-$label.log
echo "# FT-6 staged gates $label $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" > "$log"
for g in n86_base_declared n87_trim_base_fixes; do
  proj=; grep -q '^# project: TraitWorld' "$H/gates/$g.jl" && proj=--project=$R/wt/ft3-tw
  out=$(nice -n 10 "$R/wt/ft3-julia/julia" --startup-file=no $proj "$H/gates/$g.jl" 2>&1 < /dev/null); rc=$?
  [ $rc = 0 ] && echo "PASS $g" >> "$log" || { echo "FAIL $g (exit $rc)" >> "$log"; echo "$out" | tail -25 | sed 's/^/    /' >> "$log"; }
  echo "$out" | grep -v "^NOT LISTED\|^LISTED" | tail -3 | sed 's/^/    /' >> "$log"
done
cat "$log"
