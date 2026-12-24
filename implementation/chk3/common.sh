# chk3: the trees and the setting (../ne8b/common.sh). LIB=wt/chk3-tw; before the stage: LIB=wt/chk2-tw (68f0c7b).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/ops-julia2} LIB=$W/$(basename ${LIB:-chk3-tw}); export DB=${DB:-$W/chk3-depot}
source $AH/../ne8b/common.sh
