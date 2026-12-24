# the settings of every script here: julia (read only), stage sch's root of links, a depot of its own over sch's
R=/p/projects/coen/julia-trait-bound; Q=$R/experiments/implementation/quick; W=$R/wt/quick-work; X=$R/wt/sch-root
export JULIA_DEPOT_PATH=$R/wt/quick-depot:$R/wt/sch-depot-main:$R/.julia-depot JULIA_PKG_OFFLINE=true TMPDIR=$W/tmp JULIA_PKG_PRECOMPILE_AUTO=0
JR=$R/wt/ops-julia2; J="$JR/julia --startup-file=no"; T=/usr/bin/time
now() { date +%s.%N; }; el() { printf '%.2f' "$(echo "$(now) - $1" | bc)"; }
