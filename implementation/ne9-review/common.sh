# ne9-review: the trees and the setting (as ../ne8b/common.sh). JT: the julia tree (default wt/m384-julia); LIB: TraitWorld.
RH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$RH/../../.." && pwd)
export JT=$(cd ${JT:-$W/m384-julia} && pwd) LIB=$(cd ${LIB:-$W/ne9-tw} && pwd) DB=${DB:-$W/ne9r-depot/probe}
source $RH/../ne8b/common.sh
