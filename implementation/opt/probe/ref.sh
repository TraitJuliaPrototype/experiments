#!/bin/bash
# as j.sh, on the reference: own-julia (next 6ae09a5637) and the merged packages before this stage
U=/p/tmp/$USER/tw/opt; R=/p/projects/coen/julia-trait-bound
JT=$R/wt/own-julia ROOT=$R P=${P:-$U/work-ref} DEPOT=$U/depot-ref exec bash "$(dirname "$0")/j.sh" "$@"
