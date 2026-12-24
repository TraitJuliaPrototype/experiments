#!/bin/bash
# first.sh: the first three inputs ten times, off and on by turns: seconds from the start of the process to the table on the screen
H=/p/projects/coen/julia-trait-bound/wt/ux1-exp/implementation/ux1; hostname; cat /proc/loadavg
for i in $(seq 0 10); do for s in off on; do SET=$s $H/run.sh first-$s sessions/first.jl | awk -v i=$i -v s=$s '$1=="start"{a=$2} /using/{b=$3} /load/{c=$3} END {print i, s, "start", a, "using", b, "load", c, "sum", a+b+c}'; done; done
cat /proc/loadavg
