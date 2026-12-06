#!/bin/bash
# the G10 probe and the ODE program with callbacks' session check, with the fix of the counts evaluated from source
R=/p/projects/coen/julia-trait-bound; H=$R/experiments/implementation/w190/odecb
PATCH=$R/julia-next/Compiler/src/typeinfer.jl VARIANTS="new trace" bash $H/g10_probe.sh; cp $H/g10_probe.log $H/g10_probe-patched.log
PATCH=$R/julia-next/Compiler/src/typeinfer.jl bash $H/session_check.sh; cp $H/session_check.log $H/session_check-patched.log
PATCH=$R/julia-next/Compiler/src/typeinfer.jl PROBE=session_trace bash $H/session_check.sh
