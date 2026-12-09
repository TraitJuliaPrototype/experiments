# Review probes, third round: the product bound of a closed build (compiler §7.6), member by member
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
module R4
using TraitWorld
@trait_module
export Sh4, val4, comb
@trait Sh4 begin
    val4(x::Sh4)::Float64
end
comb(a::Sh4, b::Sh4) = val4(a) + val4(b)
end
for k in 1:8
    @eval begin
        struct $(Symbol(:U, k)); v::Float64; end
        R4.val4(s::$(Symbol(:U, k))) = s.v
        @implement R4.Sh4 $(Symbol(:U, k))
        R4.comb(a::$(Symbol(:U, k)), b::$(Symbol(:U, k))) = 0.0       # each member's own method beside the trait's
    end
end
main4(args::Vector{String}) = (v = R4.Sh4[U1(1.0), U2(1.0)]; R4.comb(v[1], v[length(args) + 1]))
rep("R4 comb at two values known by the trait, 8 members declared (64 pairs)", main4, (Vector{String},))
struct U9; v::Float64; end
R4.val4(s::U9) = s.v
@implement R4.Sh4 U9
R4.comb(a::U9, b::U9) = 0.0
rep("R4 the same main, unchanged, after a ninth member is declared elsewhere (81 pairs)", main4, (Vector{String},))
println("done")
