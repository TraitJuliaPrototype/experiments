# Review probes, fourth round: the result of a call at two values known only by their trait, by the number of members
using TraitWorld
function rep(name, f, argtypes)
    try
        r = fully_typed(f, argtypes)
        println("== ", name, " | closed: ", isfullytyped(r), " | session: ", isfullytyped(r; session = true),
                " | refusals: ", length(r.refusals), " | result: ", r.result)
        for x in r.refusals[1:min(end, 3)]; println("     REFUSAL ", first(replace(x, "\n" => " "), 260)); end
    catch e
        println("== ", name, " | ERROR ", first(sprint(showerror, e), 500))
    end
    flush(stdout)
end
module R5
using TraitWorld
@trait_module
export Sh5, val5, comb5
@trait Sh5 begin
    val5(x::Sh5)::Float64
end
comb5(a::Sh5, b::Sh5) = val5(a) + val5(b)
end
function addmember(k)
    @eval begin
        struct $(Symbol(:V, k)); v::Float64; end
        R5.val5(s::$(Symbol(:V, k))) = s.v
        @implement R5.Sh5 $(Symbol(:V, k))
        R5.comb5(a::$(Symbol(:V, k)), b::$(Symbol(:V, k))) = 0.0       # each member's own method beside the trait's
    end
end
addmember(1); addmember(2)
main5(args::Vector{String}) = (v = R5.Sh5[V1(1.0), V2(1.0)]; R5.comb5(v[1], v[length(args) + 1]) + 1.0)
rep("R5 comb5(a, b) + 1.0, 2 members", main5, (Vector{String},))
for k in 3:8; addmember(k); end
rep("R5 the same main, 8 members declared (64 pairs)", main5, (Vector{String},))
addmember(9)
rep("R5 the same main, 9 members declared (81 pairs)", main5, (Vector{String},))
println("done")
