#!/bin/bash
# E-582 (FT-S3): the profile by owner on the stage's trees, two runs, and E-579's precompile cost against the heads, two runs
# each, both settings, in one job on one node.  tools-local/onnode.sh -c 4 -t 1:30:00 -- bash <this> <tag>
H=$(cd "$(dirname "$0")" && pwd)
bash $H/profile.sh $1a fts3
bash $H/profile.sh $1b fts3
bash $H/gt39.sh $1 heads fts3
