#!/bin/bash
# A run under a time and a memory limit (W-195a, W-195b): the command runs as a child of lim.py, which every 0.1 s walks
# the process tree below it (the children of each process, `/proc/<pid>/task/*/children`, so that a child in a session of
# its own, started by `setsid`, is included), sums the resident memory, and at either limit kills the whole tree (TERM,
# 3 s, KILL; every process seen during the run is killed too). A process that leaves the tree (its parent exits first and
# init adopts it) is no longer found: the run's own watchdogs (the build's, gates n119 to n121's guard) cover those.
#     lim.sh <seconds> <GB> -- command [args...]
# Exit status: the command's; 124 at the time limit, 125 at the memory limit, each with a last line on stderr
# `LIMIT: killed at the time limit (<s> s)` or `LIMIT: killed at the memory limit (<GB> GB, <peak> MB)`.
# The peak (MB) is written on stderr as `LIMIT: peak <MB> MB, <s> s` when the command ends by itself.
exec python3 -I "$(dirname "$0")/lim.py" "$@"
