#!/bin/bash
# E-943: where the report's cost at the load of the demonstrators' packages goes: a copy of the library in which parts of its
# work at a load can be left out (ABL: m the memberships, h the whole hook after a load, p the walk over an image's methods);
# user instructions, three runs each. The copy's image has all the code, so what is left with `hp` is the larger image.
#     (with TW_ROOT, a root whose TraitWorld is a copy that has the file .ablation-copy, exported in the job) tools-local/onnode.sh -c 4 -m 30G -t 0:30:00 -- bash <this>
source "$(dirname "$0")/env.sh"; COPY=$(cd -P $R/TraitWorld && pwd); L=$H/logs/ablate.log
[ "$(cat $COPY/.ablation-copy 2>/dev/null)" = 1 ] || { echo "$COPY is no copy made for this"; exit 1; }
rm -rf $COPY/src; cp -r $(lib with)/src $COPY/src
python3 -I - $COPY <<'E'
import sys; R = sys.argv[1] + '/src/'
s=open(R+'implement.jl').read()
s=s.replace(" _image_methods_seen!(ms) "," _abl('p') ? Tuple{Method,Method}[] : _image_methods_seen!(ms) ")
open(R+'implement.jl','w').write(s)
s=open(R+'namedparts.jl').read()
s=s.replace("_named_parts_load_hook!(pkg = nothing) =\n    (","_abl(c::Char) = c in ABL[]\nconst ABL = Ref(\"\")\n_named_parts_load_hook!(pkg = nothing) =\n    _abl('h') ? nothing : (")
s=s.replace("    if n > _NAMED_CURSOR[]\n","    if n > _NAMED_CURSOR[] && !_abl('m')\n")
open(R+'namedparts.jl','w').write(s)
s=open(R+'TraitWorld.jl').read()
s=s.replace("function __init__()\n","function __init__()\n    ABL[] = get(ENV, \"ABL\", \"\")\n",1)
open(R+'TraitWorld.jl','w').write(s)
E
export JULIA_DEPOT_PATH=$R/wt/s550-depot-abl:$R/.julia-depot:; unset JULIA_LOAD_PATH; P=$R/experiments/implementation/w156/env_demo
D='using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations'; O=$(mktemp -d)
$J --startup-file=no --project=$P -e "$D" > /dev/null 2>&1
{ echo "# ablation | $(head_ with)"
for a in "" m h p hp; do export ABL=$a; for k in 1 2 3; do perf stat -x, -e instructions:u -o $O/ps $J --startup-file=no --project=$P -e "$D"; echo "left out [$a] $(grep instr $O/ps | cut -d, -f1)"; done; done; } > $L 2>&1; rm -rf $O; cat $L
