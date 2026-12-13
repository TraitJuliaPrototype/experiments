# The review: RB's compiled code after RD, RA, RB load (R1's order), before any call: its worlds and edges, and the
# fast-path bits of the methods its edges name. FTL_CUT as in r.jl.
push!(LOAD_PATH, joinpath(@__DIR__, "pkgs"))
haskey(ENV, "FTL_CUT") && ccall(:jl_set_membership_activation_cut, Cint, (Cint,), parse(Int, ENV["FTL_CUT"]))
order = get(ARGS, 1, "DAB")
if order == "DAB"; @eval using RD; @eval using RA; @eval using RB
else; @eval using RD; @eval using RB; end
@eval begin
w = Base.get_world_counter()
println("order $($order) cut $(get(ENV, "FTL_CUT", "-")) world $w")
for f in (RB.useg, RB.usek), m in methods(f), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    ci = isdefined(mi, :cache) ? mi.cache : nothing
    while ci !== nothing
        println("  ", mi.specTypes, " owner ", ci.owner, " worlds ", ci.min_world, ":", ci.max_world == typemax(UInt) ? "∞" : Int(ci.max_world))
        for e in ci.edges
            println("    edge ", e isa Core.CodeInstance ? "CI " * string(e.def.specTypes) : e isa Core.MethodInstance ? "MI " * string(e.specTypes) * " status " * string(Int(e.dispatch_status)) : e isa Method ? "Method " * string(e.sig) * " status " * string(Int(e.dispatch_status)) : string(e))
        end
        ci = isdefined(ci, :next) ? ci.next : nothing
    end
end
println("  g(::RX) status ", Int(which(RD.g, Tuple{RD.RX}).dispatch_status))
end
