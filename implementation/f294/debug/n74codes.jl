# debug (f294): gate n74's ODE program with callbacks, its program check (as fta3b's n74pad.jl) with the check kept: the
# code instances the check compiled, one per line (instance, and whether it was compiled at a `@nospecializeinfer`
# method's widened signature), and the verifier's faults; to compare two builds' checks.
#     VERIFY=0 ODE_PLAIN=0 julia --project=<env-demo> n74codes.jl <the app> <out>
using TraitWorld
const CC = Base.Compiler
include(ARGS[1])
world = Base.get_world_counter()
sig = Tuple{typeof(Main.main), Vector{String}}
mi = CC.specialize_method(Base._methods_by_ftype(sig, 1, world)[1])
base = TraitWorld._build_base()
world = Base.get_world_counter()
keep = CC.ClosedCheck(base; package = false)
got = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], world, base; keep))
errors = got[1]
println("world before ", world, " after ", Base.get_world_counter(), "; rounds ", got[4], "; errors ", length(errors))
open(ARGS[2], "w") do io
    for ci in keep.codes
        m = CC.get_ci_mi(ci)
        d = m.def
        nsi = d isa Method && (d.nospecializeinfer || d.nospecialize != 0)
        e = CC.decode_effects(ci.ipo_purity_bits)
        println(io, replace(string(m), r"\s+" => " "), "\t", nsi ? "nospecialize" : "-", "\tnodyncall ", CC.is_nodyncall(e),
                "\tcode ", ci.inferred === nothing ? "none" : "yes")
    end
end
println("codes ", length(keep.codes))
