# chk4: the trees and the setting (../ne8b/common.sh). LIB=wt/chk4-tw; before the stage: LIB=wt/chk3-tw (76fc0f6).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/chk4-julia} LIB=$W/$(basename ${LIB:-chk4-tw}); export DB=${DB:-$W/chk4-depot}
source $AH/../ne8b/common.sh
