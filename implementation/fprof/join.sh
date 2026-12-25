#!/bin/bash
# join.sh: join.jl under `all`; seconds.
D=$(cd "$(dirname "$0")" && pwd); export A=stage; source $D/../price/common.sh
{ header; $J --compile-by-facts=all $D/join.jl; } > $D/logs/join.log 2>&1
