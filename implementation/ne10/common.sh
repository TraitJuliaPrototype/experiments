# ne10: the trees and the setting (as ../ne8b/common.sh). JT: the julia tree (default wt/m391r-julia); LIB: TraitWorld.
NH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$NH/../../.." && pwd)
export HOME=${HOME:-$W} JT=$(cd ${JT:-$W/m391r-julia} && pwd) LIB=$(cd ${LIB:-$W/ne10-tw} && pwd) DB=${DB:-$W/ne10-depot}
source $NH/../ne8b/common.sh
