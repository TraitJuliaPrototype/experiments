# engrev: the trees and the setting of the stage that runs it: ../sole/common.sh (STAGE=turn: the build the review read). ENGINE=on (default)|off; DSET=<name>: a depot of its own.
EH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); source "$EH/../sole/common.sh"; AH=$EH; mkdir -p $AH/logs
header() { echo "node $(hostname), $(date -Is), julia $(git -C $JT rev-parse --short=10 HEAD), TraitWorld $(git -C $LIB rev-parse --short HEAD)$(git -C $LIB diff --quiet HEAD || echo +dirty), engine $ENGINE"; }
