#!/bin/bash
# m368 (E-827): first.jl on `next`, on another build of the same commit, and on the fix. TW_ROOT is set by env.sh.
#     tools-local/onnode.sh -c 2 -m 12G -t 0:20:00 -- bash <this>
R=$TW_ROOT; M=$R/wt/m368-exp/implementation/m368; L=$M/logs/first.log; echo "# first $(date -Is) $(hostname) load $(cut -d' ' -f1-3 /proc/loadavg) next $(git -C $R/wt/w352c-julia log -1 --format=%h) fix $(git -C $R/wt/m368-julia log -1 --format=%h); next2: julia-next, another build of the commit of next: user instructions, two runs each" > $L
for P in types calls methods; do for N in 0 2000 8000; do [ $P-$N = methods-8000 ] && N=4000; for c in next:wt/w352c-julia next2:julia-next fix:wt/m368-julia; do IFS=: read n t <<< $c; export JULIA_DEPOT_PATH=$R/wt/m368-depot-$n:$R/.julia-depot:
o=; for k in 1 2; do perf stat -x, -e instructions:u -o /tmp/q$$ $R/$t/julia -t1 --startup-file=no $M/prog/first.jl $P $N 2>>/tmp/e$$; o="$o $(grep instr /tmp/q$$ | awk -F, '{printf "%.4f", $1/1e9}')"; done; echo "$P $N $n: $o G" >> $L; done; done; done; rm -f /tmp/q$$; cat $L
