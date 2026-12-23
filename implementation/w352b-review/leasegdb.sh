#!/bin/bash
# where lease.jl stands on plain Julia; log logs/lease-gdb.log
cd "$(dirname "$0")/../../../.."; O=wt/w352r-exp/implementation/w352b-review; timeout 60 julia-vanilla/julia -t 8 --startup-file=no $O/prog/lease.jl 12 15 & P=$!; sleep 25; J=$(pgrep -P $P | head -1)
gdb -p $J -batch -ex 'thread apply all bt 30' 2>/dev/null | grep -aE '^#|^Thread' | sed 's/ (.*) at / at /' | cut -c1-150 > $O/logs/lease-gdb.log; kill $J; grep -cE 'jl_engine_reserve' $O/logs/lease-gdb.log; grep -cE '_jl_mutex_wait' $O/logs/lease-gdb.log; grep -cE 'concrete_eval_call' $O/logs/lease-gdb.log
