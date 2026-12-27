# opt (E-1013): the trees and the setting; everything short-lived is in $U (/p/tmp)
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); L=$D/../logs; R=/p/projects/coen/julia-trait-bound; U=/p/tmp/$USER/tw/opt; source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export JULIA_PKG_OFFLINE=true TMPDIR=$U/tmp JULIA_SESSION_STORE=0 JT=${JT:-$R/wt/opt-julia} ROOT=$R/wt/opt-root JULIA_LOAD_PATH=$([ -n "${LP:-}" ] && echo "$JULIA_LOAD_PATH" || echo "@:@stdlib"); mkdir -p $TMPDIR $L
export TW_ROOT=$ROOT JULIA_DEPOT_PATH=${DEPOT:-$U/depot}:$R/.julia-depot:
J="$JT/julia --startup-file=no --project=$ROOT/work"
header() { echo "node $(hostname), load $(cut -d' ' -f1-3 /proc/loadavg), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $R/wt/opt-tw rev-parse --short HEAD)$(git -C $R/wt/opt-tw diff --quiet HEAD || echo " with library-fix.patch"), TraitTables $(git -C $R/wt/opt-root/TraitTables rev-parse --short HEAD), TraitCSV $(git -C $R/wt/opt-root/TraitCSV rev-parse --short HEAD), TraitMakie $(git -C $R/wt/opt-root/TraitMakie rev-parse --short HEAD)"; }
