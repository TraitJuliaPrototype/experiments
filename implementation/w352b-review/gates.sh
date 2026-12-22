#!/bin/bash
# w352b-review: gates.sh <label> <tree> <gate> ... [EXTRA=VAR=x TH=1]: the gates of w352b's directory and the proposed ones here; log logs/gates-<label>.log
# (w352b's gates are run from an export of experiments w352b: git archive w352b implementation/{gates,w352,w352-review})
H=$(cd "$(dirname "$0")" && pwd); R=$H; while [ ! -f "$R/env.sh" ] && [ "$R" != / ]; do R=$(dirname "$R"); done
source "$R/env.sh" > /dev/null 2>&1; ulimit -c 0; l=$1; T=$2; shift 2; G=$R/wt/w352r-depot/w352b-export/implementation/gates; L=$H/logs/gates-$l.log
export JULIA_DEPOT_PATH=$R/wt/w352r-depot/bg-$l:$R/.julia-depot: JULIA_PKG_OFFLINE=true ${EXTRA:-X=1}
echo "# gates $l $(date -Is) $(hostname) library $(git -C $R/TraitWorld log -1 --format=%h) ${EXTRA:-}" > $L
$R/$T/julia --startup-file=no --project=$R/TraitWorld -e 'using TraitWorld' > /dev/null 2>&1
one() { f=$(ls $G/$1_*.jl $H/gates/$1_*.jl 2>/dev/null | head -1); p=$G/..; grep -q '^# project: TraitWorld' $f && p=$R/TraitWorld; s=$(date +%s); th=1; [ $1 = n178 ] && th=3
  o=$(timeout -k 5 ${GLIMIT:-300} $R/$T/julia -t $th --startup-file=no --project=$p $f 2>&1); rc=$?; echo "$([ $rc = 0 ] && echo PASS || echo "FAIL($rc)") $(basename $f) ($(( $(date +%s) - s )) s) $([ $rc = 0 ] || echo "$o" | grep -aE 'ERROR|error|signal' | head -1 | cut -c1-300)"; }
export -f one; export G H R T GLIMIT; printf '%s\n' "$@" | xargs -P ${PAR:-6} -I{} bash -c 'one {}' | sort -V -k2 >> $L; cat $L
