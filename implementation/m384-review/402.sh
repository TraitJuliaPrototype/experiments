#!/bin/bash
# E-784, finding 402: the pair of types at which the debug runtime's quick answer and full one differ.
#   tools-local/onnode.sh -c 4 -t 20:00 -m 24G -- bash wt/m384r-exp/implementation/m384-review/402.sh <file.jl or empty>
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=$(cd "$H/../../../.." && pwd); source $R/env.sh > /dev/null 2>&1; ulimit -c 0
JT=$R/wt/m384-julia; D=$R/wt/m384r-depot; S=$D/sys-debug.so
[ -f $S ] || gcc -shared -o $S -Wl,--whole-archive $JT/usr/lib/julia/sys-o.a -Wl,--no-whole-archive -L$JT/usr/lib -L$JT/usr/lib/julia -Wl,-rpath,$JT/usr/lib -ljulia-debug -ljulia-internal-debug -lstdc++ -lm 2>&1 | tail -5
export JULIA_DEPOT_PATH=$D/dbg:$R/.julia-depot: JULIA_PKG_OFFLINE=true JULIA_PKG_PRECOMPILE_AUTO=0
cat > $D/402.gdb <<'G'
set pagination off
set confirm off
handle SIGSEGV SIGUSR1 SIGUSR2 SIGPIPE nostop noprint pass
break __assert_fail
run
bt 14
frame function ijl_subtype_env
print subtype
print obvious_subtype
print jl_membership_query_world
call (void)jl_(x)
call (void)jl_(y)
kill
quit
G
gdb -q -batch -x $D/402.gdb --args $JT/usr/bin/julia-debug -J $S --startup-file=no --compiled-modules=no --project=$R/TraitWorld ${1:--e 'using TraitWorld'} 2>&1 | grep -v "New Thread\|Thread debugging\|Thread.*exited" | cut -c1-600 | tail -60 > $H/logs/402.log
