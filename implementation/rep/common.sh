# rep: comp's packages and settings on this stage's trees.  LIB=wt/chk2-tw for the base (default: the stage's library).
RH=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); W=$(cd "$RH/../../.." && pwd)
export JT=${JT:-$W/ops-julia2} LIB=$W/$(basename ${LIB:-rep-tw}) LOGS=${LOGS:-$RH/logs} WORK=${WORK:-$W/rep-work} DB=${DB:-$W/rep-depot-comp}
export TMPDIR=${REPTMP:-$W/rep-tmp}; mkdir -p $TMPDIR
source $RH/../comp/common.sh
