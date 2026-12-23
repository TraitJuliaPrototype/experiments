# Gate (findings 520, 521, 522, the review of t498): three readings of a signature's variables.
# - 520: an argument typed by a variable that bounds a plain argument's (`v::Vector{S}, x::X` with `S<:X`) at an erasing trait.
#   On TraitWorld eae563b the forwarder calls itself until the stack overflows; on 4cdd2d5 the method is as written.
# - 521: a trait module refuses a call outside the contract also where another argument's variable is bounded by a family
#   (`x::S, v::V` with `S<:Sh, V<:Vector`). eae563b formed no box signature there, and accepted it with no check.
# - 522: the check signature of a struct's parameter bounded by a family other than its own (`W{T,A}` with `A<:Vector`, of
#   `struct W{T,A<:AbstractVector{T}}`), whatever the order of the variables. eae563b formed none, and refused the method.
#     julia --project=<TraitWorld tree> n221_chains_above.jl
# project: TraitWorld
using TraitWorld
const BAD = String[]
ok(name, good, got = "") = (println(good ? "PASS " : "FAIL ", name, good ? "" : "   got: $(first(replace(string(got), '\n' => ' '), 300))"); good || push!(BAD, name); good)
const K = Ref(0)
module P
using TraitWorld
export Sh, Er, A, B, area, er
@trait Sh begin; area(s::Self)::Float64; end
@trait Er begin; @default_dynamic; er(s::Self)::Int; end
struct A; end; struct B; end
area(::A) = 1.0; area(::B) = 2.0; er(::A) = 1; er(::B) = 2
for T in (A, B); @eval begin @implement Sh $T; @implement Er $T; end; end
end
using .P
function mod(opt, src)
    nm = Symbol("M", K[] += 1); err = nothing
    try Core.eval(Main, Meta.parse("module $nm\nusing TraitWorld, Main.P\n$opt\n$src\nend")) catch e; err = e isa LoadError ? e.error : e; end
    return Base.invokelatest(getglobal, Main, nm), err
end
val(M, code) = try Core.eval(M, Meta.parse(code)) catch e; nameof(typeof(e)); end
# --- 520
for (def, call, want) in [("f(v::Vector{S}, x::X) where {X<:Er, S<:X} = (S, er(x))", "f([A()], B())", (A, 2)),
        ("f(x::X, v::Vector{S}) where {X<:Er, S<:X} = (er(x), S)", "f(A(), [B()])", (1, B)),
        ("f(x::S, y::X, z::S) where {X<:Er, S<:X} = (S, er(y))", "f(A(), B(), A())", (A, 2)),
        ("f(x::Union{S,Nothing}, y::X) where {X<:Er, S<:X} = er(y)", "f(A(), B())", 2),
        ("f(v::Vector{S}, x::Y) where {X<:Er, Y<:X, S<:Y} = er(x)", "f([A()], B())", 2),
        ("f(v::Vector{S}, x::X; k = 1) where {X<:Er, S<:X} = er(x) + k", "f([A()], B(); k = 3)", 5),
        ("f(v::Vector{S}, x::X, y::R) where {X<:Er, S<:X, R<:X} = (er(x), typeof(y))", "f([A()], B(), A())", (2, Dynamic{Er})),     # `y` is boxed as without the chain
        ("struct W{X<:Er,S<:X}; a::X; b::Vector{S}; end", "typeof(W(A(), [A()])) === W{A,A}", true)]
    M, err = mod("", def); got = val(M, call)
    ok("520: $def", err === nothing && got == want, (err, got))
end
# --- 521
for (def, refused) in [("V<:Vector} = sin(x)", true), ("V<:Vector} = x.field", true), ("V<:Vector{<:Sh}} = sin(x)", true), ("V<:Matrix} = sin(x)", true), ("V<:Set} = sin(x)", true),
        ("V<:Real} = sin(x)", true), ("V<:Vector} = area(x)", false), ("V<:Vector} = area(x) + sin(v[1])", false), ("V<:Vector{<:Sh}} = area(x) + area(v[1])", false)]
    _, err = mod("@trait_module", "f(x::S, v::V) where {S<:Sh, " * def)
    ok("521: f(x::S, v::V) where {S<:Sh, $def is $(refused ? "refused" : "accepted")", refused ? err isa TraitWorld.TraitUseError : err === nothing, err)
end
# --- 522
for (wh, body, refused) in [("T, A<:Vector", "w.a[1] = t; return 1", false), ("A<:Vector, T", "return 1", false), ("T, A<:Vector{T}", "return 1", false), ("T, A<:Vector", "return sin(t)", true)]
    _, err = mod("@enforce_fully_typed @trait_module", "export f\nstruct W{T,A<:AbstractVector{T}}; a::A; end\nfunction f(w::W{T,A}, t::T)::Int where {$wh}; $body; end")
    said = err === nothing ? "" : sprint(showerror, err)
    ok("522: fully typed, W{T,A} where {$wh}, `$body` is $(refused ? "refused" : "accepted")", (err !== nothing) == refused && !occursin("no check signature", said), said)
end
isempty(BAD) || (println("n221_chains_above: FAILED: ", length(BAD), " cases"); exit(1))
println("n221_chains_above: OK")
