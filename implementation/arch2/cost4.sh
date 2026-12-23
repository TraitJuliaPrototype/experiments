#!/bin/bash
# The build of the demonstrators' instances from nothing: the packages loaded from source (`--compiled-modules=no`), so that no image holds the code already
# (cost.sh's `build` arm finds most of it in the package's image). Without a check at the module's end (`JULIA_TW_PACKAGE_CHECK` not set).
export SETTING=${2:-off}; cd "$(dirname "$0")"; source common.sh; cd $AH; export ROOT=$(cd ../../../.. && pwd); E0=$DB/env-demo; unset JULIA_TW_PACKAGE_CHECK
{ header; for r in 1 2; do for x in "ODECore app-ode" "TableCore app-table"; do set -- $x
  $J --compiled-modules=no --project=$E0 cost-members.jl build $1 - cost/$2.jl cost/$1.txt 2>&1 | grep '^COST\|^ERROR' | cut -c1-300; done; done; } > logs/cost4-1.log 2>&1
