#!/bin/bash
# One script with the library of a build, on the stdlib only:   jl.sh <base|fix> <script> [args]
source "$(dirname "$0")/env.sh"; use $1; shift; export JULIA_LOAD_PATH="$DEP/pkgs:@stdlib"; exec $J --startup-file=no "$@"
