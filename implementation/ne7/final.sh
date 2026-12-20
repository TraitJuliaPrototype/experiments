#!/bin/bash
# ne7's final runs (E-701, E-702): the corpus with the new rows, then TableCore and ODECore, on the stage's head. One job.
#     tools-local/onnode.sh -c 4 -t 2:00:00 -m 24G -- bash wt/ne7-exp/implementation/ne7/final.sh <label>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/rows.sh $1
bash $H/cores.sh $1
