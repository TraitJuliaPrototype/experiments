#!/bin/bash
# after-build.sh: is a session's `using` slower after another session's build? the first inputs three times, a whole session with its build, the first inputs four times
H=/p/projects/coen/julia-trait-bound/wt/ux1-exp/implementation/ux1; hostname; cat /proc/loadavg
one() { $H/run.sh first-off sessions/first.jl 2>&1 | awk '/^user/{r=$0} $1=="start"{a=$2} /using/{b=$3} /load/{c=$3} END {print "start", a, "using", b, "load", c, "|", r}'; }
for i in 1 2 3; do one; done; echo "a whole session with its build"; $H/run.sh after-build sessions/final.jl > /dev/null 2>&1; for i in 1 2 3 4; do one; done
