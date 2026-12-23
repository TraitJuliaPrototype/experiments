#!/bin/bash
# imagedump.sh <arm> <size> [JT] : an object of layout.sh's `main` programs written once more, by a Julia with `imagedump.patch` (src/staticdata.c: who queued
# each object of the image first, and its bytes): wt/pkb-p/img/<arm>-<size>.tsv, read by owners.py. Not a timed run.
#     tools-local/onnode.sh -c 2 -m 14G -t 0:20:00 -- bash <this> script 16
set -eu; R=$PWD; H=$(cd "$(dirname "$0")" && pwd); a=$1 n=$2 J=$R/${3:-wt/pkb-julia}; D=$R/wt/pkb-p/main; O=$R/wt/pkb-p/img; mkdir -p $O
case $a in typed) lib="FTP$n FTA$n" prog=app$n;; script) lib=FTP$n prog=prog$n;; *) lib="PTP$n PTA$n" prog=plainapp$n;; esac
export JULIA_PKG_OFFLINE=true JULIA_IMAGE_THREADS=1 JULIA_DEPOT_PATH=$R/wt/pkb-depot-i:$R/.julia-depot:
$J/julia -t1 --startup-file=no --project=$D/env-$a-$n -e 'Base.Precompilation.precompilepkgs()' > $O/$a-$n.pre 2>&1
JL_DUMP_IMAGE=$O/$a-$n.tsv P2_PKGS="$lib" $J/julia -t1 -J $J/usr/lib/julia/sys.so --startup-file=no --history-file=no --project=$D/env-$a-$n --output-o $O/$a-$n.a --output-incremental=no --strip-ir --strip-metadata \
  --experimental --trim=safe $H/../ftb/p2/driver.jl $D/$prog.jl --output-exe true > $O/$a-$n.log 2>&1 || { tail -5 $O/$a-$n.log; exit 1; }
ls -l $O/$a-$n.a $O/$a-$n.tsv
