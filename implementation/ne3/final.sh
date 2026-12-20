#!/bin/bash
# E-655's final runs in one job: the four precompile arms (gt39.sh heads ne3), then the fresh-process proxy (cold.sh).
#     tools-local/onnode.sh -c 4 -m 24G -t 1:30:00 -- bash wt/ne3-exp/implementation/ne3/final.sh <tag>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/gt39.sh $1 heads ne3
bash $H/cold.sh $1
