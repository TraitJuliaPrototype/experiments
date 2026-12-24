#!/bin/bash
cd "$(dirname "$0")"; for L in chk1-snap chk1-base; do for i in 0 1; do ( export LIB=$L; source ./common.sh; timeout 900 $J --project=$LIB order.jl $i > logs/order-$i-$(basename $LIB).log 2>&1; echo "exit $?" >> logs/order-$i-$(basename $LIB).log ) & done; done; wait; tail -n 5 logs/order-*.log | cut -c1-300
