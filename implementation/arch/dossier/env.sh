# env.sh: E-991's trees. ARM=next (julia f62ad2edb9, TraitWorld 1a8859d, the ports of wt/ends-root) or plain (v1.13.2, upstream's packages of E-971)
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$R/wt/arch-tmp; ARM=${ARM:-next}; W=$R/wt/arch-tmp/$ARM; mkdir -p $W/work $R/wt/arch-depot/dossier-$ARM
case $ARM in
next) JT=$R/wt/ends-julia; export JULIA_DEPOT_PATH=$R/wt/arch-depot/dossier-next:$R/.julia-depot:
  for d in TraitCSV TraitTables TraitMakie TraitDifferentialEquations TraitWorld; do ln -sfn $(readlink -f $R/wt/ends-root/$d) $W/$d; done
  [ -e $W/work/Manifest.toml ] || cp $R/wt/ends-root/work/*.{toml,csv} $W/work/;;
plain) JT=$R/julia-vanilla; export JULIA_DEPOT_PATH=$R/wt/arch-depot/dossier-plain:$R/wt/ux1-depot-plain:$R/.julia-depot:
  [ -e $W/work/Manifest.toml ] || cp $R/wt/ux1-root/work-plain/*.{toml,csv} $W/work/;;
esac
J="$JT/julia --startup-file=no --project=$W/work"
head_of() { echo "$(hostname), load $(cut -d' ' -f1-3 /proc/loadavg) of $(nproc --all), $(date -Is), $ARM: julia $(git -C $JT log -1 --format=%h), TraitWorld $(git -C $R/wt/ends-tw log -1 --format=%h)"; }
sampled() { local o=$1; shift; perf record -k CLOCK_MONOTONIC -o $o.data -F 499 -e cycles:u --call-graph fp "$@"; }
split() { perf script -i $1.data -F comm,pid,tid,time,event,ip,sym,dso 2>/dev/null | python3 $D/where.py "${@:2}"; }
