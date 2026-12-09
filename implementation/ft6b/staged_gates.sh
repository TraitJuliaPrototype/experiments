#!/bin/bash
# FT-6b's staged gates (gates/, kept here until the main session moves them to ../gates/): n88_member_family_check.
#     tools-local/onnode.sh -c 4 -t 0:20:00 -- bash experiments/implementation/ft6b/staged_gates.sh <label>
H=$(cd "$(dirname "$0")" && pwd); R=$(cd "$H/../../.." && pwd); label=$1
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true JULIA_SESSION_STORE=0
log=$H/logs/staged-gates-$label.log
echo "# FT-6b staged gates $label $(date -Is) | julia $(git -C $R/wt/ft3-julia log -1 --format=%h) tw $(git -C $R/wt/ft3-tw log -1 --format=%h)" > "$log"
for g in $H/gates/*.jl; do
  out=$(nice -n 10 "$R/wt/ft3-julia/julia" --startup-file=no "$g" 2>&1 < /dev/null); rc=$?
  [ $rc = 0 ] && echo "PASS $(basename $g)" >> "$log" || { echo "FAIL $(basename $g) (exit $rc)" >> "$log"; echo "$out" | grep -v "^ \|^Stack" | tail -4 | sed 's/^/    /' >> "$log"; }
done
cat "$log"
