# chk2: the trees and the setting (../ne8b/common.sh). LIB=wt/chk2-tw; before the stage: LIB=wt/chk1-tw (5987069).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/ops-julia2} LIB=$W/$(basename ${LIB:-chk2-tw}); export DB=${DB:-$W/chk2-depot}
source $AH/../ne8b/common.sh
