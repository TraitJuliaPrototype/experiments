#!/bin/bash
# w197-review: the stage's gates n123 and n124 as committed (../gates/), on one julia tree and one library tree; open issue
# 314's session probe (../w197/prog/sessionprobes.jl); the member checks a session of ../w197/prog/hookstate.jl runs
# (JULIA_MEMBER_CHECKS_REPORT=2, where the tree has it), against those of its trimmed build (E-635's logs).
#     tools-local/onnode.sh -c 4 -m 24G -t 0:40:00 -- bash <this> <label> <julia tree> <library tree>
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0
label=$1; T=$R/$2; LIB=$R/$3; J=$T/julia; G=$H/../gates
export JULIA_DEPOT_PATH=$R/wt/w197-review-depot/checks-$label:$R/.julia-depot: JULIA_PKG_OFFLINE=true
L=$H/logs/checks-$label.log
echo "# checks $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia ${T#$R/} built $($J --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)') library ${LIB#$R/} $(git -C $LIB log -1 --format=%h) | gates from experiments $(git -C $H log -1 --format=%h -- ../gates/n123_build_checks_members.jl ../gates/n124_build_has_library_hooks.jl)" > $L
for g in n123_build_checks_members n124_build_has_library_hooks; do
  s=$(date +%s); out=$(nice -n 10 timeout -s KILL 1200 $J --startup-file=no --project=$LIB $G/$g.jl 2>&1); rc=$?
  [ $rc = 0 ] && echo "PASS $g ($(( $(date +%s) - s )) s)" >> $L || echo "FAIL $g (exit $rc, $(( $(date +%s) - s )) s)" >> $L
  echo "$out" | grep -vE '^\s+(flow:|forgotten:)' | grep -vE '^\s+\[[0-9]+\]|^\s+@ ' | tail -30 | sed 's/^/    /' | cut -c1-400 >> $L
done
echo "## open issue 314 in a session" >> $L
nice -n 10 timeout 600 $J --startup-file=no --project=$LIB $H/../w197/prog/sessionprobes.jl 2>&1 | cut -c1-250 | sed 's/^/    /' >> $L
echo "## the member checks of a session of hookstate.jl (JULIA_MEMBER_CHECKS_REPORT=2)" >> $L
JULIA_MEMBER_CHECKS_REPORT=2 nice -n 10 timeout 600 $J --startup-file=no --project=$LIB $H/../w197/prog/hookstate.jl 2>&1 | grep -E '^member (note|checks)' | cut -c1-200 | sed 's/^/    /' >> $L
echo "# end $(date -Is)" >> $L
cat $L
