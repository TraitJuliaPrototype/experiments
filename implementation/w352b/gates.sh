#!/bin/bash
# w352b (E-746): this stage's gates on next, w352 and the fix, then the gates of TEN ten times on the last build, four at a time.
#     tools-local/onnode.sh -c 16 -m 60G -t 1:30:00 -- bash implementation/w352b/gates.sh      -> logs/gates$S.log
#     (S: the log's suffix; BUILDS, GATES, TEN; TEN= for none)
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; G=$H/../gates; L=$H/logs/gates${S:-}.log
B=${BUILDS:-next:julia-next w352:wt/w352-julia fix:wt/w352b-julia}; read -r -a BS <<< "$B"; IFS=: read ll lt <<< "${BS[-1]}"
one() { # label tree gate run
  local s=$(date +%s) o rc
  o=$(JULIA_DEPOT_PATH=$R/wt/w352b-depot/g-$1:$R/.julia-depot: JULIA_PKG_OFFLINE=true timeout -k 5 400 $R/$2/julia --startup-file=no --project=$R/wt/w352b-tw $G/$3_*.jl 2>&1); rc=$?
  echo "$1 $3 $4: $([ $rc = 0 ] && echo PASS || echo "FAIL ($rc)") ($(( $(date +%s) - s )) s) $(echo "$o" | grep -aE '^  [^ !@J]|signal|rror:|FAIL|PASS' | head -6 | tr '\n' ' ' | cut -c1-600)"; }
echo "# gates | $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
for b in $B; do IFS=: read l t <<< $b
  echo "#   $l: $t built $($R/$t/julia --startup-file=no -e 'print(Base.GIT_VERSION_INFO.commit_short)')" >> $L
  ( for g in ${GATES:-n145 n146 n155 n156}; do one $l $t $g 0; done > $H/logs/tmp.g-$l ) & done; wait
for b in $B; do cat $H/logs/tmp.g-${b%%:*}; done >> $L; rm -f $H/logs/tmp.g-*
echo "# ten times | $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
export -f one; export R G
for g in ${TEN-n155 n156}; do for k in $(seq 10); do echo $g $k; done; done | xargs -r -P 4 -L 1 bash -c "one $ll $lt \$0 \$1" | sort -V >> $L
