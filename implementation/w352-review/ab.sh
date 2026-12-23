#!/bin/bash
# w352-review: run.sh on `next` (julia-next) and on the fix (wt/w352-julia), side by side.  ab.sh <program> <threads> <way> ...
H=$(cd "$(dirname "$0")" && pwd); LIB=${LIB:-TraitWorld}; X=${SUFFIX:-}
bash $H/run.sh next$X julia-next $LIB "$@" & bash $H/run.sh fix$X wt/w352-julia $LIB "$@" & wait
