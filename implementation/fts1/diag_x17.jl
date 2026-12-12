# FT-S1 diagnosis: row X17, a constructor added by another module after the package's end
using TraitWorld
const TW = TraitWorld
r = Base.include(Module(), joinpath(@__DIR__, "..", "must-refuse", "rows", "x17_other_constructor.jl"))
include_string(Main, r.package)
M = Main.MR_PX17
println("reach of M: ", collect(keys(get(TW._ENTRY_REACH, M, IdDict()))))
println("reached keys with M: ", [k for (k, v) in TW._REACHED_KEYS if any(x -> x === M, v)])
include_string(Main, r.after)
ms = methods(M.Box17{Int})
for m in ms
    println(m, "  module ", m.module, "  F ", TW._function_type_of(m), "  key ", TW._reach_lookup_key(TW._function_type_of(m)), "  needed ", TW._edit_needed(m))
end
c = TW._check_methods(TW.package_entries(M; own = true); root = M)
foreach(x -> (println(x.method.name, " faults ", length(x.faults)); foreach(f -> println("   ", f.what), x.faults); foreach(n -> println("   n: ", n), x.narrowed)), c)
