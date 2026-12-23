#!/bin/bash
# m368 (E-827): the instructions of a process that loads the library from its image, on `next` and the fix.
#     tools-local/onnode.sh -c 2 -m 12G -t 0:10:00 -- bash <this>
R=$TW_ROOT; L=$R/wt/m368-exp/implementation/m368/logs/load.log; echo "# load $(date -Is) $(hostname) next $(git -C $R/wt/w352c-julia log -1 --format=%h) fix $(git -C $R/wt/m368-julia log -1 --format=%h): a process that loads the package from its image and ends (-t1)" > $L
for c in next:wt/w352c-julia fix:wt/m368-julia; do IFS=: read n t <<< $c; export JULIA_DEPOT_PATH=$R/wt/m368-depot-$n:$R/.julia-depot: JULIA_LOAD_PATH=$R/wt/m368-depot-$n/pkgs:@stdlib
for P in "" "using TraitWorld" "using TraitWorld, MD; MD"; do $R/$t/julia --startup-file=no -t1 -e "$P" >/dev/null 2>&1; perf stat -r 5 -x, -e instructions:u -o /tmp/ps$$ $R/$t/julia -t1 --startup-file=no -e "$P" >/dev/null 2>&1; echo "$n: '$P' $(grep instr /tmp/ps$$ | awk -F, '{printf "%.3f G instructions", $1/1e9}')" >> $L; done; done; rm -f /tmp/ps$$; cat $L
