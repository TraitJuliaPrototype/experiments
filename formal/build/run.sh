#!/bin/bash
# One file of programs on the build: logs/<name>.log     tools-local/onnode.sh -c 4 -t 0:30:00 -- <this> <name>
source "$(dirname "$0")/common.sh"
{ header; $J $H/$1.jl; } > $H/logs/$1.log 2>&1
