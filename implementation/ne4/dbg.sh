#!/bin/bash
# a diagnostic script of this directory, the engine compiled in: dbg.sh <script.jl> <label>
source "$(dirname "$0")/common.sh"
{ header; timeout 600 nice -n 10 $J --project=${PROJ:-$LIB} $H/$1; echo "exit $?"; } 2>&1 | filt > $H/logs/dbg-$2.log
