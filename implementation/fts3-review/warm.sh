#!/bin/bash
# The review of FT-S3: (1) row Z7n alone in a process of its own, the stop on and off; (2) E-581's profile by owner on the
# stage's build with the check run once before the profile (TableCore, ODECore).
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label>
R=/p/projects/coen/julia-trait-bound; E=$(cd "$(dirname "$0")/../.." && pwd); label=$1; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/wt/fts3-julia/julia; LIB=$R/wt/fts3-tw; MR=$E/implementation/must-refuse; H=$E/implementation/fts3-review
L=$H/logs/warm-$label.log
echo "# warm $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/fts3-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h)" > $L
echo "## Z7n alone, the stop on" >> $L
JULIA_DEPOT_PATH=$R/wt/fts3-review-depot:$R/wt/fts3-depot:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$LIB $MR/run.jl -v Z7n >> $L 2>&1
echo "## Z7n alone, the stop off" >> $L
JULIA_DEPOT_PATH=$R/wt/fts3-review-depot:$R/wt/fts3-depot:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$LIB $MR/run_ctl.jl -v Z7n >> $L 2>&1
for l in tables:TraitTables:TableCore odecore:ODECore:ODECore; do
  IFS=: read lab pkg mod <<< "$l"
  O=$H/logs/profile-warm-$lab-fts3-$label.txt
  JULIA_DEPOT_PATH=$R/wt/fts3-depot-fts3:$R/.julia-depot: nice -n 10 $J --startup-file=no --project=$E/implementation/fts3/env-$lab-fts3 $H/profile_warm.jl $pkg $mod $lab-fts3-warm > $O 2>&1
  echo "## profile warm $lab exit $?: $(grep -m1 '^warm-up' $O); $(grep -m1 '^check:' $O)" >> $L
done
grep -E "^(Z7n|##)" $L
