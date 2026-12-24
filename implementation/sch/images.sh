#!/bin/bash
# writes the package images of the user's environment
R=/p/projects/coen/julia-trait-bound; hostname; date -Is; time $R/wt/sch-exp/implementation/sch/j.sh -e 'using Pkg; Pkg.precompile(; timing=true)'
