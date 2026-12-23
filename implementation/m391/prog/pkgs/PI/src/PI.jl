# m391: a package that uses its members while it precompiles
module PI
using TraitWorld
include(joinpath(realpath(@__DIR__), "../../../../../w352-review/prog/pkgs/RP/src/defs.jl"))
const DURING = [(run1(nspf, Val(k)), run1(nspg, Val(k))) for k in 1:20]
const BLOCKS = [Core.eval(PI, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end)) for k in 101:115]
for k in 1:20; precompile(nspg, (Val{k},)); end
end
