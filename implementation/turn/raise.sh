#!/bin/bash
# part 5 (finding 1021): with the engine on nothing runs the present check. The library with the present check's four doors made to raise (the walk's
# `_check_methods`, `check_method`, `check_fully_typed`, `_walk_interp`), in a tree of its own, under the oracles `gates` and `lib` with the engine on:
# ../oracle-runs/raise. What fails there and not in ../oracle-runs/turn-on asks the present check by its own name (logs/raise.log).
#     bash <this> [oracle…]          (on the login node; it submits the oracles)
H0=$(cd "$(dirname "$0")" && pwd); W=$(cd "$H0/../../.." && pwd); D=$W/turn-raise-tw
[ -d $D ] || git -C $W/turn-tw worktree add --detach $D HEAD
git -C $D checkout -q -f --detach $(git -C $W/turn-tw rev-parse HEAD); cp $W/turn-tw/Manifest*.toml $D/ 2>/dev/null
python3 - $D/src <<'P'
import re,sys
for f, name in (("package.jl","_check_methods"),("standin.jl","check_method"),("surface.jl","check_fully_typed"),("standin.jl","_walk_interp")):
    p = sys.argv[1]+"/"+f; s = open(p).read()
    if name == "_walk_interp": s2 = re.sub(r"^_walk_interp\(world::UInt\) = ", '_walk_interp(world::UInt) = (@isdefined(Bounds) && Bounds.use_bounds() && error("the present check: _walk_interp")) || ', s, flags=re.M).replace("_walk_interp(world::UInt) = (@isdefined(Bounds) && Bounds.use_bounds() && error(\"the present check: _walk_interp\")) || ", "_walk_interp(world::UInt) = @isdefined(Bounds) && Bounds.use_bounds() ? error(\"the present check: _walk_interp\") : ")
    else:
        i = s.index("\nfunction %s(" % name); d = 0; j = i + len("\nfunction ") + len(name)
        while True:
            d += {"(":1,")":-1}.get(s[j],0); j += 1
            if d == 0: break
        j = s.index("\n", j); s2 = s[:j] + '\n    @isdefined(Bounds) && Bounds.use_bounds() && error("the present check: %s")' % name + s[j:]
    assert s2 != s, name; open(p,"w").write(s2)
P
git -C $D diff | grep '^[+-]'
cd $W/turn-root; ENGINE=on LIB=../turn-raise-tw DEPOT=../turn-depot/raise CORES=${CORES:-32} bash experiments/tools/oracles/oracles.sh ../turn-julia raise ${@:-gates lib}
