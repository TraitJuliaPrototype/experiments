#!/bin/bash
# finding 1039, the crash alone: in a process that writes a whole image (--output-incremental=no) a module loaded from its source is not initialized, so LinearAlgebra has no BLAS.
#   A=<arm> tools-local/onnode.sh -c 4 -m 20G -t 20:00 -- bash <this>
source "$(dirname "$0")/../common.sh"; D=$(mktemp -d -p $TMPDIR); cd $D; echo 'Sys.__init__(); Base.reinit_stdio(); Base.init_depot_path(); Base.init_load_path(); Base.init_active_project(); using LinearAlgebra; println(Core.stdout, "SUM inv ", inv([2.0 1.0; 1.0 3.0])[1])' > f.jl; header; export JULIA_DEPOT_PATH=$D:
S="-J $JT/usr/lib/julia/sys.so"
r() { echo "$1:"; shift; "$@" > o 2>&1; s=$?; grep "SUM\|ERROR\|signal\|in expression" o | cut -c1-200; echo "   exit $s"; }
r "a whole image, packages from images" $J $S --output-o x.a --output-incremental=no f.jl
r "a whole image, packages from source" $J $S --compiled-modules=no --output-o x.a --output-incremental=no f.jl
r "no image, packages from source" $J $S --compiled-modules=no f.jl; cd /; rm -rf $D
