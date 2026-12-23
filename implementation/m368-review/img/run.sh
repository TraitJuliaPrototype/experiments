#!/bin/bash
# The review of m368 (E-854): methods, compiled callers and warm calls in a package image; then calls, events and calls again in the session.
#     run.sh <build>...     Each answer is compared with the same program run without the image (the package included as a file).
source "$(dirname "$0")/../env.sh"; I=$H/img
for b in "$@"; do use $b; P=$DEP/pkgs; mkdir -p $P/ImgT/src; cp $I/ImgT.jl $P/ImgT/src/ImgT.jl
  printf 'name = "ImgT"\nuuid = "0d1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d"\nversion = "0.1.0"\n[deps]\nTraitWorld = "%s"\n' "$(grep ^uuid $LIB/Project.toml | cut -d'"' -f2)" > $P/ImgT/Project.toml
  JULIA_LOAD_PATH="$P:$JULIA_LOAD_PATH" $J --startup-file=no $I/session.jl image > $DEP/out/img-i 2>&1; JULIA_LOAD_PATH="$P:$JULIA_LOAD_PATH" $J --startup-file=no $I/session.jl $I/ImgT.jl > $DEP/out/img-f 2>&1
  echo "== $b: $(grep -c '^r ' $DEP/out/img-i) answers with the image, $(grep -c '^r ' $DEP/out/img-f) without; differing: $(diff <(grep '^r ' $DEP/out/img-i) <(grep '^r ' $DEP/out/img-f) | grep -c '^[<>]'), wrong: $(grep -c WRONG $DEP/out/img-i) and $(grep -c WRONG $DEP/out/img-f)"
  diff <(grep '^r ' $DEP/out/img-i) <(grep '^r ' $DEP/out/img-f) | head -20; grep -h "WRONG\|ERROR" $DEP/out/img-i | head -20; done
