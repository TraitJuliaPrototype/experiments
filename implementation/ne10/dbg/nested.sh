cd /p/projects/coen/julia-trait-bound; export HOME=$PWD/wt
for j in julia-vanilla wt/m391r-julia; do for x in usr/bin/julia julia; do [ -x $j/$x ] && { echo $j; JULIA_DEPOT_PATH=$PWD/wt/ne10-depot/nest: $j/$x --startup-file=no wt/ne10-exp/implementation/ne10/dbg/nested.jl; break; }; done; done
