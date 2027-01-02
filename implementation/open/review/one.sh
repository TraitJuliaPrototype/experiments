#!/bin/bash
# one script with the library alone:   A=open tools-local/onnode.sh -c 4 -- bash <this> <file.jl>
source "$(dirname "$0")/common.sh"; header; $J --depwarn=no --project=$LIB "$@" 2>&1; x=$?; echo "exit $x"
