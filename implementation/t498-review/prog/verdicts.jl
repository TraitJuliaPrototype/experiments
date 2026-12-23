# E-879: signatures written plainly (no chains), each in five kinds of module: what the definition does, and its readings. One
# line a case and mode, to compare the library before and after (verdicts.sh). The generator is E-861's (t498/prog/pairs.jl) with
# more shapes: a struct whose second parameter is bounded by the first, bare families, pairs.
#     verdicts.jl <seed> <cases>
s = read(joinpath(@__DIR__, "../../t498/prog/pairs.jl"), String)
s = replace(s, "main(parse(Int, ARGS[1]), parse(Int, ARGS[2]))" => "", "include(\"analyses.jl\")" => "include(joinpath(@__DIR__, \"../../t498/prog/analyses.jl\"))",
    "struct A; end;" => "struct VV{T,A<:AbstractVector{T}}; a::A; end; struct A; end;", "export Sh," => "export VV, Sh,",
    "\"AbstractVector\"," => "\"AbstractVector\", \"Vector\", \"Matrix\", \"AbstractVector{<:Sh}\", \"VV\", \"VV{Int}\", \"Pair{<:Sh,Int}\", \"Union{Vector,Sh}\",",
    "\"S\" => 10," => "\"S\" => 8, \"VV{N,S}\" => 3, \"VV{S}\" => 1, \"Pair{S,N}\" => 1, \"Vector{Vector{S}}\" => 1,")
include_string(Main, s, joinpath(@__DIR__, "x.jl"))
function run_(seed, cases)
    r = Xoshiro(seed)
    for c in 1:cases
        a, _, f = make(r)
        for (mode, opt) in MODES
            q = define(a, opt, f)
            sigs = mode == "plain" ? join([try string(TraitWorld.check_signature(m).sig !== nothing) catch; "raises" end for m in q[3]], ",") : ""
            msg = q[5] === nothing ? "" : first(replace(sprint(showerror, q[5]), r"Main\.Q\d+" => "Q", "\n" => " "), 260)
            println("CASE\t", seed, "/", c, "\t", mode, "\t", q[1], " ", join(unique(q[2]), "+"), " ", length(q[3]), " ", sigs, "\t", a, "\t", msg)
        end
    end
    println("COUNT seed $seed cases $cases")
end
run_(parse(Int, ARGS[1]), parse(Int, ARGS[2]))
