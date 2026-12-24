#!/bin/bash
# probe.sh <log name> <script> [arguments]: run.sh in the project of the ports (sc2-root/work)
PROJ=/p/projects/coen/julia-trait-bound/wt/sc2-root/work bash "$(dirname "$0")/run.sh" "$@"
