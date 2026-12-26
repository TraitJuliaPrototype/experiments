#!/bin/bash
# finding 1047: the image's code that is there twice, in the product setting's image and in `all`'s, v1.13.2's beside them: logs/twice<-label>.log.   tools-local/onnode.sh -c 1 -m 8G -t 10:00 -- bash <this> "<arm…>" [label]
H=$(cd "$(dirname "$0")" && pwd); for a in $1; do for f in "" --compile-by-facts=all; do [ $a = plain ] && [ -n "$f" ] && continue; ( export A=$a; source $H/common.sh; echo "== ${f:-product}"; header; $J $f $H/probes/twice.jl 2>&1 | cut -c1-330 ); done; done > $H/logs/twice${2:+-$2}.log; cat $H/logs/twice${2:+-$2}.log
