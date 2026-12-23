# arch2: the trees and the setting (../ne8b/common.sh). JT, LIB: read only.
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/s475r-julia2} LIB=${LIB:-$W/b5s1-tw} DB=$W/arch2-depot
source $AH/../ne8b/common.sh
