#!/bin/bash
# TREE=... one.sh <file> args
source "$(dirname "$0")/env.inc"; cd $H; header; $J $JFLAGS "$@" 2>&1 | cut -c1-600
