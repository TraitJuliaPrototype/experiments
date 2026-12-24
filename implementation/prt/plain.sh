#!/bin/bash
# plain.sh : a session before and after a check (criterion 5).   tools-local/onnode.sh -c 2 -m 16G -- bash <this>
source /p/projects/coen/julia-trait-bound/wt/prt-exp/implementation/prt/env.sh
bash $PH/j.sh $PH/logs/plain.log $PH/plain/session.jl
