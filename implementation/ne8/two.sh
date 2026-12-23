#!/bin/bash
# ne8 (E-720): some cases from the image and in the checking session.
#     tools-local/onnode.sh -c 4 -t 0:30:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/two.sh <label> <case>…
H=$(cd "$(dirname "$0")" && pwd); l=$1; shift
ERRLINES=6 bash $H/probe.sh image-$l "$@"; FROM=source bash $H/probe.sh source-$l "$@"
