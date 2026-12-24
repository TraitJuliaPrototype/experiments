#!/bin/bash
# writer.sh: the process that writes a prepared image, with real images in a depot of their own: a writer killed in the middle,
# then two at once, then one whose session ends at once; what is there after each. (What makes an image stale: gate n272.)
R=/p/projects/coen/julia-trait-bound; H=$R/wt/quick-exp/implementation/quick2; D=$R/wt/quick2-depot-writer; W=$R/wt/quick2-tmp/w
rm -rf $D/quick $W; mkdir -p $D $W; export DEPOT=$D; Q=$D/quick/v1.13; hostname; date -Is
$H/j.sh -e 'using TraitWorld' 2>/dev/null
cat > $W/w.jl <<'J'
using TraitWorld
const T = TraitWorld
roots = [Base.PkgId(T)]
T._start_preparing(roots, String[])
p = T._PREPARING[roots]
println(getpid(p), " started"); flush(stdout)
if ARGS[1] == "kill"
    while !any(endswith(".new"), readdir(T._quick_dir())); sleep(0.1); end
    sleep(8); run(`pkill -9 -P $(getpid(p))`; wait = true); kill(p, 9)
end
ARGS[1] == "leave" && exit()
wait(p)
println("found: ", (q = T._find_prepared(roots)) === nothing ? "none" : basename(q.dir))
J
show() { (cd $Q && for f in *; do echo "   $f$( [ -d $f ] && echo "/ $(ls $f | tr '\n' ' ')")"; done); echo "   log: $(grep -v '^ *$' $Q/log | cut -c1-200)"; }
echo "=== a writer killed"; $H/j.sh $W/w.jl kill; show
echo "=== two at once"; s=$(date +%s); $H/j.sh $W/w.jl a & $H/j.sh $W/w.jl b & wait; echo "after $(($(date +%s)-s)) s"; show
echo "=== the session ends at once"; rm -rf $D/quick; s=$(date +%s); $H/j.sh $W/w.jl leave; echo "session gone after $(($(date +%s)-s)) s"; while ! ls $Q/*/record >/dev/null 2>&1 && [ $(($(date +%s)-s)) -lt 600 ]; do sleep 2; done; echo "after $(($(date +%s)-s)) s"; show
