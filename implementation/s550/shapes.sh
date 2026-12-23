#!/bin/bash
# E-942 (a): the shapes, normal and strict.  tools-local/onnode.sh -c 8 -m 30G -t 0:30:00 -- bash <this>
D=$(cd "$(dirname "$0")" && pwd); bash $D/one.sh shapes shapes.jl with; JULIA_TW_STRICT=1 bash $D/one.sh shapes shapes.jl with
tail -n 2 $D/logs/shapes-with.log; tail -n 2 $D/logs/shapes-strict-with.log
