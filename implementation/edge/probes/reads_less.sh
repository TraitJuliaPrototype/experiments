#!/bin/bash
# what the condition `closed_reads_less` is for (codeinst_as_edge): a case of gate n263 with it and without it.   A=edge tools-local/onnode.sh -c 2 -m 20G -t 20:00 -- bash <this>
source "$(dirname "$0")/../common.sh"; export JULIA_LOAD_PATH="@:$I/ne10/prefs-on:@stdlib"; cd $I/chk3; header
$J --project=$LIB load.jl $I/chk2-review/many2.jl r2-undecl-later-right W,X,L 2>/dev/null | tail -1 | cut -c1-700 | sed 's/^/with the rule: /'
$J --project=$LIB -L $H/probes/reads_less_off.jl load.jl $I/chk2-review/many2.jl r2-undecl-later-right W,X,L 2>/dev/null | tail -1 | cut -c1-900 | sed 's/^/without:       /'
