#!/bin/bash
# the session as a user writes it today (sessions/written.jl), once timed and once traced; then its binary on every file.
#   tools-local/onnode.sh -c 4 -m 32G -t 30:00 -- <this>
source "$(dirname "$0")/common.sh"; X=$U/written; rm -rf $X
{ header
workdir $X/s; session $X/s $H/sessions/written.jl s; cat $X/s/s.tsv
workdir $X/t; TRACE=1 session $X/t $H/sessions/written.jl s; echo "-- traced"; cat $X/t/s.tsv
cd $X/s; ls -l decay
for a in visit1.csv visit2.csv full.csv wrong.csv wrongtype.csv none.csv ""; do echo "--- ./decay $a"; ./decay $a > out.txt 2> err.txt; c=$?; sed 's/^/out: /' out.txt; sed 's/^/err: /' err.txt | cut -c1-600 | head -40; echo "exit $c, $(wc -l < err.txt) lines on stderr"; done
} > $L/written.log 2>&1; cp $X/s/s.log $L/written-session.log; cat $L/written.log
