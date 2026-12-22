#!/bin/bash
# w352-review: the member hook's gates on `next` and the fix with TraitWorld fcf25c3 (the library `unified` holds), and the
# trimmed builds' member gates. Log logs/gates-<label>.log
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; G=$H/../gates
one() { l=$1; T=$2; L=$H/logs/gates-$l.log; shift 2; export JULIA_DEPOT_PATH=$R/wt/w352r-depot/gates-$l:$R/.julia-depot: JULIA_PKG_OFFLINE=true
  echo "# gates $l $(date -Is) $(hostname) library $(git -C $R/TraitWorld log -1 --format=%h)" > $L
  for g in "$@"; do f=$(ls $G/${g}_*.jl); p=$H/..; grep -q '^# project: TraitWorld' $f && p=$R/TraitWorld; s=$(date +%s)
    o=$(timeout -k 5 ${GLIMIT:-400} nice -n 10 $R/$T/julia --startup-file=no --project=$p $f 2>&1); rc=$?; echo "$([ $rc = 0 ] && echo PASS || echo FAIL) $(basename $f) ($(( $(date +%s) - s )) s) $([ $rc = 0 ] || echo "$o" | grep -E 'ERROR|error' | tail -1 | cut -c1-300)" >> $L; done; }
case ${1:-} in fixes) export W352R_ROOT=1 W352R_GEN=1 W352R_HOLD=1 W352R_BITS=1; one r-allfixes wt/w352r-julia n142 n143 n144 n24 n70 n90 n91 n92 n92b n98 n122 n130 n136 n137 n139 n140;; build) one fixb141 wt/w352-julia n141;; *) one next julia-next n142 n143 n144 & one fix wt/w352-julia n142 n143 n144 n24 n70 n84 n90 n91 n92 n92b n98 n122 n130 n136 n137 n139 n140 & one fixb wt/w352-julia n123 n131 n138 & wait;; esac
