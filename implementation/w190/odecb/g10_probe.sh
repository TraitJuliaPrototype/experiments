#!/bin/bash
cd /p/projects/coen/julia-trait-bound; source env.sh > /dev/null 2>&1; H=experiments/implementation/w190/odecb
for v in ${VARIANTS:-new old trace}; do VARIANT=$v PATCH=${PATCH:-} julia-next/julia --startup-file=no --project=TraitWorld $H/g10_probe.jl 2>&1 | cut -c1-600; done > $H/g10_probe.log
