#!/bin/bash
# a package's precompile report whole: tools-local/onnode.sh -c 4 -m 20G -t 15:00 -- bash <this> <Package> [environment]
source "$(dirname "$0")/common.sh"; $J --project=${2:-$WORK} -e "using $1" 2>&1
