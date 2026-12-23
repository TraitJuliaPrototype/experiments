#!/bin/bash
# ne8 (E-720): the extension and submodule cases, after and before (ne7), from the image and in the checking session; keepcost.jl.
#     tools-local/onnode.sh -c 4 -t 1:00:00 -m 24G -- bash wt/ne8-exp/implementation/ne8/iso.sh <label>
l=$1
H=$PWD/wt/ne8-exp/implementation/ne8; W=$PWD/wt
C=${CASES:-"ext extmeth extarg extargbad extfine extnone twosuba twosubb forward constcall constbad basedefs"}
( source $H/common.sh; { header; $J --project=$H/env $H/keepcost.jl $R/TraitTables/src/TableCore.jl; } 2>&1 | filt > $H/logs/keepcost-$l.log )
bash $H/probe.sh image-$l $C
FROM=source bash $H/probe.sh source-$l $C
export LIB=$W/ne7-tw DEPOT=$W/ne8-depot-ne7
FROM=source bash $H/probe.sh beforesource-$l $C
bash $H/probe.sh before-$l $C
