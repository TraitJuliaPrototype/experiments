# ord: comp's settings with this stage's own trees. comp's packages, setup.py and engine preference are read from this checkout's implementation/comp.
D=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); export R=/p/projects/coen/julia-trait-bound
export WORK=$R/wt/ord-work DB=$R/wt/ord-depot LOGS=$D/logs
source $D/../comp/common.sh; C=$D/../comp; LOGS=$D/logs
[ -d $WORK/env-typed-$LN ] && [ -z "${SETUP:-}" ] || python3 $C/setup.py $WORK $LIB
