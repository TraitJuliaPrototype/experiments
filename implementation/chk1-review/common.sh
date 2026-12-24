# chk1-review: the trees and the setting (as ../chk1/common.sh). LIB=wt/chk1-snap (a431829, the stage); before: LIB=wt/chk1-base (5987069).
AH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$AH/../../.." && pwd)
export JT=${JT:-$W/ftb-julia2} LIB=${LIB:-chk1-snap}; case $LIB in /*) ;; *) LIB=$W/$LIB ;; esac; export LIB; export DB=${DB:-$W/chk1r-depot}
source $AH/../ne8b/common.sh
