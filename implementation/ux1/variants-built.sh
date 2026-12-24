#!/bin/bash
# variants the check passes, built and run
cd /p/projects/coen/julia-trait-bound; H=wt/ux1-exp/implementation/ux1; export P=$PWD/wt/ux1-tmp/ablate; rm -rf $P; python3 $H/ablate.py $P
for x in "rhs-without-nothing visit2.csv" "schema-in-a-signature visit2.csv wrongtype.csv" "a-field-that-does-not-exist visit2.csv" "columns-asserted visit2.csv wrongtype.csv"; do set -- $x; export V=$1; shift; export F="$*"
 sed '/^let r = fully_typed/,$d' $P/$V.jl > $P/$V-defs.jl; $H/run1.sh built-$V probes/build-variant.jl; done
