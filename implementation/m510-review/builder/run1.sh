#!/bin/bash
# m510: one program and its arguments, printed.   TREE=<tree> run1.sh <program> [arg ...]
source "$(dirname "$0")/common.sh"; exec $J "$@"
