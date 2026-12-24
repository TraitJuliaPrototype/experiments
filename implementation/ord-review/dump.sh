#!/bin/bash
# dump.jl on both trees: the sysimage alone (and vanilla's), and with the five typed packages and the library loaded.   onnode.sh -c 12 -m 60G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$W/dump; mkdir -p $o
for t in base stage vanilla; do ( tree $t; $J $H/dump.jl $o/sys-$t > $o/sys-$t.log 2>&1 ) & done
for t in base stage; do ( tree $t; export JULIA_LOAD_PATH="@:$R/wt/comp-exp/implementation/ne10/prefs-on:$R/wt/ord-work/env-real:@stdlib"; $J --project=$R/wt/ord-work/env-typed-chk1-snap $H/dump.jl $o/comp-$t TraitWorld Uncertain RingBuffers SortedMaps Numerics TextTables > $o/comp-$t.log 2>&1 ) & done; wait
wc -l $o/*
