# each round's flows, forgotten types and wide fields in a file: rounds/<n>.txt in OUTR
@eval Base.Compiler const WIDE_BY = Any[]
const ROUND_ = Ref(0)
@eval Base.Compiler function closed_note_used!(codeinfos::Vector{Any})
    g = closed_note_used_0!(codeinfos)
    Core.invokelatest(getglobal(Main, :dump_round), closed_tables(), codeinfos)
    return g
end
let src = read("/p/projects/coen/julia-trait-bound/wt/mem-julia/Compiler/src/forgotten.jl", String), a = findfirst("function closed_note_used!(", src)[1], b = findnext("\nend\n", src, a)[end]
    Core.eval(Base.Compiler, Meta.parse(replace(src[a:b], "closed_note_used!(" => "closed_note_used_0!("; count = 1)))
end
function dump_round(t, codeinfos)
    CC = Base.Compiler; ROUND_[] += 1; ROUND_[] > 9 && return
    mt(m) = m isa Core.MethodInstance ? (m.def isa Method ? string(m.def.name, "@", basename(string(m.def.file)), ":", m.def.line, "#", string(objectid(m) % 9973)) : "toplevel") : string(typeof(m).name.name)
    function pt(P)
        P isa CC.ClosedSite && P.key isa Core.MethodInstance && return string(P.k == 0 ? "the result of " : string("the argument ", P.k, " of "), mt(P.key))
        P isa CC.ClosedSite && P.key isa CC.WideField && return string("a field ", P.key.name, " ", P.key.how, " in ", mt(P.key.at), " of ", try string(P.key.object) catch; "?" end)
        P isa CC.ClosedSite && !(P.key isa CC.Forgotten || P.key isa CC.WideField) && return string("the ", P.k, " of key ", try string(P.key) catch; "?" end)
        P isa CC.ClosedSite && P.key isa CC.Forgotten && return string("the ", P.k, " of const ", mt(P.key.mi))
        try string(join(CC.closed_place_text(P))) catch; "UNPRINTED" end
    end
    open(joinpath(ENV["OUTR"], "$(ROUND_[]).txt"), "w") do io
        for (P, from) in t.flows, S in from; println(io, "  flow: ", pt(S), " -> ", pt(P), "   (in ", mt(get(t.flow_sites, Pair{Any,Any}(S, P), nothing)), ")"); end
        for T in t.used_types, P in t.used_at[T]; println(io, "  used: ", try string(T) catch; "?" end, " AT ", pt(P), "   (in ", mt(get(t.used_sites, Pair{Any,Any}(T, P), nothing)), ")"); end
        for x in t.wide; (w, P) = x; println(io, "  wide: ", w.how, " AT ", pt(P)); end
        for c in codeinfos; c isa Core.CodeInstance && println(io, "  code: ", mt(CC.get_ci_mi(c))); end
        for (m, w) in CC.WIDE_BY; println(io, "  wideby: ", w, " BY ", m); end
    end
end
include("/p/projects/coen/julia-trait-bound/wt/mem-julia/test/trimming/juliac-buildscript.jl")
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
