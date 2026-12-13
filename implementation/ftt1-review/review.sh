#!/bin/bash
# The review of FT-T1: the review's rows U1 to U8 and the stage's T1 to T7; the probes (probes.jl); the membership walk at
# `using TraitWorld`, heads and stage (JULIA_MEMBERSHIP_LOG, GT-42). On julia ftt1 and TraitWorld ftt1.
#     tools-local/onnode.sh -c 4 -t 0:40:00 -- bash <this> <label> [rows] [probes] [walk]
R=/p/projects/coen/julia-trait-bound; E=$(cd "$(dirname "$0")/../.." && pwd); label=$1; shift; ulimit -c 0
source "$R/env.sh" > /dev/null 2>&1; export JULIA_PKG_OFFLINE=true
J=$R/wt/ftt1-julia/julia; LIB=$R/wt/ftt1-tw; MR=$E/implementation/must-refuse; H=$E/implementation/ftt1-review
export JULIA_DEPOT_PATH=$R/wt/ftt1-review-depot:$R/wt/ftt1-depot:$R/.julia-depot:
L=$H/logs/review-$label.log
echo "# review $label $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) | julia $(git -C $R/wt/ftt1-julia log -1 --format=%h) TraitWorld $(git -C $LIB log -1 --format=%h) experiments $(git -C $E log -1 --format=%h)" > $L
for a in "${@:-rows probes walk}"; do for b in $a; do
  case $b in
    rows) echo "## rows" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $MR/run.jl -v ${ROWS:-U1 U2 U3 U4 U5 U6 U7 U8 T1 T2 T3 T4 T5 T6 T7} >> $L 2>&1 ;;
    probes) echo "## probes" >> $L; nice -n 10 $J --startup-file=no --project=$LIB $H/probes.jl >> $L 2>&1 ;;
    walk)
      for st in heads ftt1; do
        case $st in heads) JJ=$R/julia-next/julia; LL=$R/TraitWorld; DEP=$R/wt/ftt1-depot-mheads ;; ftt1) JJ=$J; LL=$LIB; DEP=$R/wt/ftt1-depot-mftt1 ;; esac
        W=$H/logs/walk-$st-$label.txt
        JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $JJ --startup-file=no --project=$LL -e 'using TraitWorld' > /dev/null 2>&1
        JULIA_MEMBERSHIP_LOG=1 JULIA_DEPOT_PATH=$DEP:$R/.julia-depot: nice -n 10 $JJ --startup-file=no --project=$LL -e '
          t = time(); using TraitWorld; t = time() - t
          s = [ccall(:jl_membership_stat, Csize_t, (Cint,), i) for i in 0:6]
          println(stderr, "# total: load ", round(t, digits = 3), " s; declares replays visits morespec_skips spec_invalidations cache_lowerings latest_only_clears = ", Int.(s))' 2> $W
        echo "## walk $st: $(grep -c '^membership ' $W) memberships walked; $(tail -1 $W)" >> $L
      done ;;
  esac
done; done
echo "# end $(date -Is) load $(cut -d' ' -f1-3 /proc/loadavg)" >> $L
grep -E '^(U|T)[0-9] |^rows:|^## walk' $L
