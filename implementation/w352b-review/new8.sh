export JULIA_PKG_OFFLINE=true; G=wt/w352r-depot/w352b-export/implementation/gates
JULIA_DEPOT_PATH=$PWD/wt/w352r-depot/bg-fix:$PWD/.julia-depot: timeout 100 wt/w352b-julia/julia --startup-file=no --project=TraitWorld $G/n144_*.jl 2>&1 | grep -E "n144_member" | cut -c1-900
for b in next:julia-next w352:wt/w352-julia fix:wt/w352b-julia; do bash wt/w352r-exp/implementation/w352b-review/gates.sh ${b%%:*} ${b#*:} n178 n179 & done; EXTRA=W352R_ASK=1 bash wt/w352r-exp/implementation/w352b-review/gates.sh rnew wt/w352r-julia n178 n144 & wait
