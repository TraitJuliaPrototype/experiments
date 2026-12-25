#!/bin/bash
# the sweep across package images.   A=base|stage tools-local/onnode.sh -c 32 -m 120G -t 3:00:00 -- images.sh
source "$(dirname "$0")/common.sh"; cd $H; L=$H/logs/images-$A${LABEL:+-$LABEL}.log; export LIB PKD=$TMPDIR/pk-$A${LABEL:+-$LABEL}; rm -rf $PKD; mkdir -p $PKD
$J genpk.jl $PKD || exit 1; [ -n "${G:-}" ] && { sed -n "${G}p" $PKD/groups.txt > $PKD/g2; mv $PKD/g2 $PKD/groups.txt; }
# an environment that holds the packages by path: a load path of the directory itself, the library's project after it
export JULIA_LOAD_PATH="@:$PKD:@stdlib"
{ header; python3 images.py "$J" ${SLURM_CPUS_PER_TASK:-4}; } > $L 2>&1; head -1 $L; tail -5 $L | cut -c1-1500
