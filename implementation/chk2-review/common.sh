# chk2-review: the trees and the setting (../ne8b/common.sh). LIB=chk2-tw (the stage); before it: LIB=ops-tw (5e32228); trials: LIB=chk2r-…
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/ops-julia2} LIB=$W/$(basename ${LIB:-chk2-tw}); export DB=${DB:-$W/chk2r-depot}
source $AH/../ne8b/common.sh
