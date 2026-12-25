#!/bin/bash
# j.sh [julia arguments]: the stage's julia in its root and depot, in the project WORK
source "$(dirname "$0")/env.sh"; cd ${AT:-$WORK}
exec $J --startup-file=no --project=$WORK "$@"
