#!/bin/bash
# Julia on this stage's trees     tools-local/onnode.sh -c 4 -m 24G -t 30:00 -- <this> [args]      (P=<project>, JT=<julia tree>)
source "$(dirname "$0")/common.sh"; $J --project=${P:-$ROOT/TraitWorld} "$@"
