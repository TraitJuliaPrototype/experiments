#!/bin/bash
# criterion (c): the types, effects and G2 bits of every cached instance, base against stage (ord-review's dump.jl; plaincmp.py): the
# system image, the standard libraries, comp's packages and the ports with what they load.   onnode.sh -c 12 -m 80G -t 1:00:00 -- bash <this>
source "$(dirname "$0")/common.sh"; o=$W/plain; mkdir -p $o; D=$H/../ord-review
STD="Dates Distributed DelimitedFiles LibGit2 LinearAlgebra Logging Markdown Pkg Printf Profile REPL Random SHA Serialization SharedArrays Sockets SparseArrays Statistics TOML Tar Test UUIDs Unicode"
for a in base stage; do
  ( tree $a; $J $D/dump.jl $o/sys-$a > $o/sys-$a.log 2>&1 ) & ( tree $a; $J $D/dump.jl $o/std-$a $STD > $o/std-$a.log 2>&1 ) &
  ( tree $a; pk comp; $J --project=$P $D/dump.jl $o/comp-$a Lab TraitWorld > $o/comp-$a.log 2>&1 ) & ( tree $a; pk ports; $J --project=$P $D/dump.jl $o/ports-$a TraitCSV TraitTables TraitMakie TraitDifferentialEquations > $o/ports-$a.log 2>&1 ) & done; wait
{ header; for s in sys std comp ports; do echo "== $s"; tail -n 2 $o/$s-base.log $o/$s-stage.log; python3 $H/plaincmp.py $o/$s-base $o/$s-stage | cut -c1-500; done; } > $H/logs/plain.log; cut -c1-400 $H/logs/plain.log | head -80
