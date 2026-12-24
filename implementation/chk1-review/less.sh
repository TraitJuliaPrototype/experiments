#!/bin/bash
cd "$(dirname "$0")"; source ./common.sh; timeout 420 $J --project=$LIB less.jl > logs/less.log 2>&1; echo "exit $?" >> logs/less.log
