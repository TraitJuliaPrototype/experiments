# FT-S2 diagnosis: the IR of `==` at Equatable's box in a package's closed check, with each statement's flags
using TraitWorld
const CC = Core.Compiler
mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(==), Core.Dynamic{Base.Equatable}, Core.Dynamic{Base.Equatable}}, 1, Base.get_world_counter())))
base = TraitWorld._build_base()
keep = CC.ClosedCheck(base; package = true)
errors, parents = TraitWorld._with_build_settings(() -> CC.closed_check(Any[mi], Base.get_world_counter(), base; keep))
V = CC.TrimVerifier
for (w, e) in errors
    println("warn=", w, " ", typeof(e))
    e isa V.CallMissing || continue
    println("  ", e.desc)
    ci = e.codeinfo
    for (i, st) in enumerate(ci.code)
        println("   ", i, "  flag=", string(ci.ssaflags[i]; base = 2), "  ", st, " :: ", ci.ssavaluetypes isa Vector ? ci.ssavaluetypes[i] : "")
    end
end
println("ops: ", ccall(:jl_has_contract, Cint, (Any,), Base.Equatable), " cands ", ccall(:jl_candidates_of, Any, (Any,), Base.Equatable))
println("closed_candidates: ", CC.closed_candidates(Base.Equatable))
