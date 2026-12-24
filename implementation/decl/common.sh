# decl: the trees and the setting (../ne8b/common.sh). LIB=wt/decl-tw; before the stage: LIB=wt/sc2-tw on wt/chk4-julia.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/decl-julia} LIB=$W/$(basename ${LIB:-decl-tw}); export DB=${DB:-$W/decl-depot}
source $AH/../ne8b/common.sh
