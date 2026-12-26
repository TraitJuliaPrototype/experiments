# late: the trees and the setting. A=base: julia sites 52cd2771f3 (wt/sites-julia, read only). A=late: the stage's julia. A=plain: v1.13.2. A=<other>: wt/<other>.
# The library and the ports are the same in all arms (wt/late-root). ENGINE=on: the bounds check compiled in.
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$H/..; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export A=${A:-late} ENGINE=${ENGINE:-off} JULIA_PKG_OFFLINE=true TMPDIR=$W/late-tmp ROOT=$W/late-root; mkdir -p $TMPDIR $H/logs
case $A in base) JT=$W/sites-julia ;; plain) JT=$R/julia-vanilla ;; late) JT=$W/late-julia ;; *) JT=$W/$A ;; esac; export JT TW_ROOT=$ROOT LIB=${TWLIB:-$ROOT/TraitWorld} WORK=$ROOT/work
export JULIA_DEPOT_PATH=${DEPOT:-$W/late-depot/${DSET:+$DSET-}$A-$(git -C $JT rev-parse --short=7 HEAD)-$ENGINE}:$R/.julia-depot:; mkdir -p ${JULIA_DEPOT_PATH%%:*}
export JULIA_LOAD_PATH="@:@stdlib"; [ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"; export JULIA_SESSION_STORE=${STORE:-0}
# upstream's packages: their environment, and the depot that holds their sources
upstream() { UP=$TMPDIR/work-up-$A; mkdir -p $UP; cp -n $W/price-tmp/work-up-lab/*.{toml,csv} $UP/; export UP JULIA_DEPOT_PATH=${JULIA_DEPOT_PATH%%:*}:$W/ux1-depot-plain:$R/.julia-depot:; }
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $A $(git -C $JT rev-parse --short=10 HEAD)$(git -C $JT diff --quiet HEAD || echo +dirty), TraitWorld $(git -C $LIB rev-parse --short HEAD), engine $ENGINE, sources $(git -C $H rev-parse --short HEAD)"; }
