# engrev: the trees and the setting. ENGINE=on (default)|off; DSET=<name>: a depot of its own.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); R=/p/projects/coen/julia-trait-bound; W=$R/wt; I=$AH/..
source $R/env.sh > /dev/null 2>&1; ulimit -c 0
export ENGINE=${ENGINE:-on} JULIA_PKG_OFFLINE=true TMPDIR=$W/engrev-tmp JULIA_SESSION_STORE=0; mkdir -p $TMPDIR $AH/logs
export JT=$W/turn-julia ROOT=$W/engrev-root LIB=$W/turn-tw
export JULIA_DEPOT_PATH=$W/engrev-depot/${DSET:+$DSET-}$ENGINE:$R/.julia-depot: JULIA_LOAD_PATH="@:@stdlib"; mkdir -p ${JULIA_DEPOT_PATH%%:*}
[ $ENGINE = on ] && export JULIA_LOAD_PATH="@:$I/ne8b/prefs-on:@stdlib"
J="$JT/julia --startup-file=no"
header() { echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD), engine $ENGINE"; }
