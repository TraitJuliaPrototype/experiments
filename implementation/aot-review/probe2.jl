# Review probes, second round (G-6, open issue 273)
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
probe(name, code) = try
    Base.include_string(Main, code, name)
catch e
    println("## ", name, " stopped: ", first(sprint(showerror, e), 700)); flush(stdout)
end

# R1: the check of a package's method at its declared signature (the set type), while the set has no member
probe("R1", raw"""
module R1
using TraitWorld
@trait_module
export XR, valr, user, userv
@trait XR begin
    valr(x::XR)::Float64
end
hole(v) = Base.inferencebarrier(v) + 1
user(x::XR) = hole(valr(x))
userv(v::Vector{XR}) = hole(valr(v[1]))
end
rep("R1 user at the set type XR, no member", R1.user, (R1.XR,))
rep("R1 userv at Vector{XR}, no member", R1.userv, (Vector{R1.XR},))
struct MR; v::Float64; end
R1.valr(m::MR) = m.v
@implement R1.XR MR
rep("R1 user at the set type XR, one member", R1.user, (R1.XR,))
rep("R1 userv at Vector{XR}, one member", R1.userv, (Vector{R1.XR},))
""")

# R2: the product bound: two arguments known only by their trait, a method at a member's type beside the trait's
probe("R2", raw"""
module R2
using TraitWorld
@trait_module
export Sh, val2, pair2, S1
@trait Sh begin
    val2(x::Sh)::Float64
end
struct S1; v::Float64; end
val2(s::S1) = s.v
@implement Sh S1
pair2(a::Sh, b::Sh) = val2(a) + val2(b)
pair2(a::S1, b::S1) = 0.0                    # the member's type chooses the method
end
for k in 2:8
    @eval begin
        struct $(Symbol(:T, k)); v::Float64; end
        R2.val2(s::$(Symbol(:T, k))) = s.v
        @implement R2.Sh $(Symbol(:T, k))
    end
end
main2(args::Vector{String}) = (v = R2.Sh[R2.S1(1.0), T2(1.0), T3(1.0), T4(1.0), T5(1.0), T6(1.0), T7(1.0), T8(1.0)];
                               R2.pair2(v[1], v[length(args) + 1]))
rep("R2 pair2 at two values known by the trait, 8 members (64 pairs)", main2, (Vector{String},))
struct T9; v::Float64; end
R2.val2(s::T9) = s.v
@implement R2.Sh T9
main2b(args::Vector{String}) = (v = R2.Sh[R2.S1(1.0), T2(1.0), T3(1.0), T4(1.0), T5(1.0), T6(1.0), T7(1.0), T8(1.0), T9(1.0)];
                                R2.pair2(v[1], v[length(args) + 1]))
rep("R2 the same program, unchanged, after a ninth member is declared", main2, (Vector{String},))
rep("R2 pair2 at two values known by the trait, 9 members (81 pairs)", main2b, (Vector{String},))
""")

# R3: a method of Base's function at Any that a member's owner specializes (the universal fallback)
probe("R3", raw"""
module R3
using TraitWorld
@trait_module
export XS, vals, label
@trait XS begin
    vals(x::XS)::Float64
end
label(x::XS) = string("v=", vals(x), " ", sizeof(string(x)))      # string(x): Base's method at Any
end
println("R3 check_definitions: ", try check_definitions(R3) catch e; first(sprint(showerror, e), 300) end)
struct MS; v::Float64; tag::Any; end
R3.vals(m::MS) = m.v
@implement R3.XS MS
Base.show(io::IO, m::MS) = print(io, "MS(", m.tag, ")")           # the owner's show: prints a field typed Any
rep("R3 label at the box", R3.label, (Dynamic{R3.XS},))
rep("R3 label at the member MS", R3.label, (MS,))
""")
println("done")
