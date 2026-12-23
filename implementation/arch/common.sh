# arch: the trees and the setting (../ne8b/common.sh). JT, LIB: read only.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/t527-julia} LIB=${LIB:-$W/t527-tw} DB=$W/arch-depot
source $AH/../ne8b/common.sh
