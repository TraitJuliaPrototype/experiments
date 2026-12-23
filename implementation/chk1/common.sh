# chk1: the trees and the setting (../ne8b/common.sh). LIB=wt/chk1-tw; before the stage: LIB=wt/chk1-base (fb7d288).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/s475r-julia2} LIB=$W/$(basename ${LIB:-chk1-tw}); export DB=${DB:-$W/chk1-depot}
source $AH/../ne8b/common.sh
