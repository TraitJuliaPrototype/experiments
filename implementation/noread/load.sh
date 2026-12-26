#!/bin/bash
# the library precompiled and loaded
H=$(cd "$(dirname "$0")" && pwd); source $H/common.sh; header
time $J --project=$WORK -e 'using TraitWorld'; time $J --project=$WORK -e 'using TraitWorld'
