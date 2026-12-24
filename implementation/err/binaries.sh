#!/bin/bash
# the binary a session built, on every file: its output, its errors, its exit codes, its size: binaries.sh <label>
source /p/projects/coen/julia-trait-bound/wt/err-exp/implementation/err/env.sh
cd $(dirname $WORK)/run-$1
{ head_of; ls -l decay; strip -o decay.stripped decay; ls -l decay.stripped
for a in visit1.csv visit2.csv full.csv wrong.csv wrongtype.csv none.csv ""; do
  echo "--- ./decay $a"; ./decay $a > out.txt 2> err.txt; c=$?; sed 's/^/out: /' out.txt; sed 's/^/err: /' err.txt | cut -c1-300 | head -40; echo "exit $c"; done; } > $EH/logs/binary-$1.log 2>&1
