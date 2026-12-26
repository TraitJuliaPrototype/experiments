#!/bin/bash
# traits.jl in both settings, three processes of each, side by side, each on a core of its own
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; JT=${JT:-$R/wt/sites-julia}; T=$(mktemp -d); LIB=${LIB:-$R/TraitWorld}
DP=${DEPOT:-$R/wt/advice-depot}; export JULIA_DEPOT_PATH=$DP:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_NUM_PRECOMPILE_TASKS=3; mkdir -p $DP
J="$JT/julia --startup-file=no --project=$LIB"; $J -e 'using TraitWorld' > $T/p1 2>&1 & $J --compile-by-facts=all -e 'using TraitWorld' > $T/p2 2>&1 & wait
for i in 1 2 3; do $J $D/traits.jl $T/product-$i 2>$T/e1-$i & $J --compile-by-facts=all $D/traits.jl $T/all-$i 2>$T/e2-$i & done; wait; head -5 $T/e1-1 $T/e2-1 >&2
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD), ns, least of 3 processes"
python3 -I - $T <<'P'
import sys
T=sys.argv[1]; R={}; O=[]
for b in('product','all'):
    for i in(1,2,3):
        for k,x in (l.rstrip('\n').split('\t') for l in open(f'{T}/{b}-{i}')):
            k0=k if k[0]!=' ' else (O[-1] if 0 else k)
            R.setdefault(b,{}).setdefault(i,[]).append((k,float(x)))
P=[[min(R[b][i][n][1] for i in R[b]) for n in range(len(R[b][1]))] for b in('product','all')]
print(f"{'':62}{'product':>11}{'all':>11}")
for n,(k,_) in enumerate(R['product'][1]): print(f"{k:62}{P[0][n]:11.1f}{P[1][n]:11.1f}")
P
} | tee $D/logs/traits.log
