#!/bin/bash
# chk1: arch2's three control programs, the handed functions and the shims' probe, side by side.   ctls.sh <label>
D=$(dirname "$0"); for f in ../arch2/controls.jl ../arch2/controls2.jl ../arch2/controls3.jl handed.jl; do TAIL=1 bash $D/one.sh $f $1 & done; wait
