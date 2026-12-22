# The review of ne7 (finding 363): where a check advances the world. Each step's world, for the module P356 of p356.jl.
#     julia --project=<TraitWorld> worlds.jl
using TraitWorld
const TW = TraitWorld
include_string(Main, """
module P356
using TraitWorld
@trait_module
export e1
p1(x::Int) = (x + "one"; 1)
e1(x::Int)::Int = p1(x)
end
""")
w() = Int(Base.get_world_counter())
println("start ", w())
TW._build_base();                         println("after _build_base ", w())
TW._build_base();                         println("after _build_base again ", w())
es = TW.package_entries(Main.P356);       println("after package_entries ", w(), " (", length(es), " entries)")
cs = TW.check_signature(es[1]);           println("after check_signature ", w())
s2 = TW._served_check_signature(es[1], cs); println("after _served_check_signature ", w())
r = check_bounds(Main.P356);              println("after check_bounds ", w(), "; the check's world ", Int.(collect(keys(TW.Bounds.CACHE))))
r = check_bounds(Main.P356);              println("after a second check_bounds ", w(), "; worlds ", sort(Int.(collect(keys(TW.Bounds.CACHE)))))
exit(0)
