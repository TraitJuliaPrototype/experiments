#!/bin/bash
cd "$(dirname "$0")"; for L in chk1-snap chk1-base; do for a in nothing string own; do ( export LIB=$L; source ./common.sh; timeout 600 $J --project=$LIB order2.jl $a > logs/order2-$a-$(basename $LIB).log 2>&1 ) & done; done; wait; grep -h . logs/order2-*.log | grep "^nothing\|^string\|^own" | cut -c1-420
