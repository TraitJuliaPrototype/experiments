#!/bin/bash
# tips.jl on v1.13.2, on our build in the product setting and with every function by facts; three processes of each, alternating
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; JT=${JT:-$R/wt/sites-julia}; T=$(mktemp -d)
for i in 1 2 3; do
  $R/julia-vanilla/julia --startup-file=no $D/tips.jl $T/plain-$i; $JT/julia --startup-file=no $D/tips.jl $T/product-$i; $JT/julia --startup-file=no --compile-by-facts=all $D/tips.jl $T/all-$i
done
{ echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), ns, least of 3 processes"
python3 -I - $T <<'P'
import sys
T=sys.argv[1]; R={}; O=[]
for b in('plain','product','all'):
    for i in(1,2,3):
        for l in open(f'{T}/{b}-{i}'):
            k,x=l.rstrip('\n').split('\t'); k in O or O.append(k); R[k,b]=min(R.get((k,b),1e99),float(x))
print(f"{'':62}{'v1.13.2':>11}{'product':>11}{'all':>11}{'product/':>10}{'all/':>7}")
for k in O:
    a,b,c=(R[k,x] for x in('plain','product','all')); print(f"{k:62}{a:11.1f}{b:11.1f}{c:11.1f}{b/max(a,.1):10.2f}{c/max(a,.1):7.2f}")
P
} | tee $D/logs/tips.log
