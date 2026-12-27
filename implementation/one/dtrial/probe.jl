# E-1015, part 1b, point 2: the throw-away trial of D in `subtype.c` (dtrial/subtype.patch): a type variable whose name ends in ¹ stands for one type.
q(label, f) = println(rpad(label, 96), " ", try sprint(show, f()) catch e; string("raises ", first(split(sprint(showerror, e), "\n"))) end)
const U = Union{Int,Float64}
println("--- a method's variable")
f(x::Vector{T¹}) where {T¹} = "f, one type"
for V in (Vector{Int}, Vector{U}, Vector{Any}, Vector{Union{Missing,Int}}, Vector{Real}, Vector{Vector{U}}, Vector{Tuple{Int,Any}}, Vector{Type{Int}}, Vector{Type})
    q("f at $V", () -> f(V()))
end
q("f at Vector{Union{}}", () -> f(Union{}[]))
struct Own{T}; v::Vector{T}; Own{T¹}() where {T¹} = new{T¹}(T¹[]); end
q("Own{Int}()", () -> Own{Int}()); q("Own{Union{Int,Float64}}()", () -> Own{U}()); q("Own{Any}()", () -> Own{Any}())
println("--- inference")
g(v::Vector) = f(v); g2(r::Ref{Any}) = f(r[]::Vector); h(v::Vector{T}) where {T} = f(v)
q("return type of f(v::Vector)", () -> Base.return_types(g, (Vector,)))
q("methods found at Vector", () -> length(Base._methods_by_ftype(Tuple{typeof(f), Vector}, -1, Base.get_world_counter())))
q("fully covered at Vector (an unmarked method: true)", () -> [m.fully_covers for m in Base._methods_by_ftype(Tuple{typeof(f), Vector}, -1, Base.get_world_counter())])
q("may raise a MethodError: effects of f(::Vector)", () -> Base.infer_effects(g, (Vector,)).nothrow)
q("g at a Vector{Int}, then a Vector{Any}", () -> (g([1]), try g(Any[1]) catch e; typeof(e) end))
q("h at a Vector{Union}", () -> h(U[1]))
println("--- between two signatures")
S(M) = Tuple{typeof(f), M}
A = S(Vector{T¹}) where {T¹}; B = S(Vector{S¹}) where {S¹}; P = S(Vector{T}) where {T}
for (n, a, b) in (("marked <: marked, another name", A, B), ("marked <: itself", A, A), ("marked <: plain", A, P), ("plain <: marked", P, A), ("marked == marked", nothing, nothing),
        ("Vector{Vector{S}} (plain S) <: marked", S(Vector{Vector{X}}) where {X}, A), ("Vector{Union{Missing,S}} <: marked", S(Vector{Union{Missing,X}}) where {X}, A),
        ("Vector{X} where X<:Int <: marked", S(Vector{X}) where {X<:Int}, A), ("Vector{X} where X<:Real <: marked", S(Vector{X}) where {X<:Real}, A), ("Tuple{T¹,T¹} <: the diagonal Tuple{T,T}", Tuple{X¹,X¹} where {X¹}, Tuple{X,X} where {X}),
        ("the diagonal <: Tuple{T¹,T¹}", Tuple{X,X} where {X}, Tuple{X¹,X¹} where {X¹}), ("Tuple{Int,Float64} <: Tuple{T¹,T¹}", Tuple{Int,Float64}, Tuple{X¹,X¹} where {X¹}))
    q(n, () -> a === nothing ? A == B : a <: b)
end
println("--- the meet of two")
for (n, a, b) in (("marked and Vector{Union}", A, S(Vector{U})), ("marked and Vector{Int}", A, S(Vector{Int})), ("marked and plain Vector", A, S(Vector)), ("marked and AbstractVector{X}, X<:Real", A, S(AbstractVector{X}) where {X<:Real}),
        ("marked and Vector{Union{Missing,X}}, X plain", A, S(Vector{Union{Missing,X}}) where {X}), ("marked and Vector{Union{Missing,X¹}}", A, S(Vector{Union{Missing,X¹}}) where {X¹}), ("marked and Vector{Vector{X}}", A, S(Vector{Vector{X}}) where {X}))
    q(n, () -> typeintersect(a, b))
end
q("Vector{Missing} <: Vector{Union{Missing,X¹}} where X¹", () -> Vector{Missing} <: (Vector{Union{Missing,X¹}} where {X¹}))
println("--- specificity and ambiguity")
using Test
module Ambi; k(x::Vector{T¹}) where {T¹} = 1; k(x::Vector) = 2; k(x::AbstractVector{<:Real}) = 3; end
k(x::Vector{T¹}) where {T¹} = "one type"; k(x::Vector) = "any vector"; k(x::AbstractVector{<:Real}) = "abstract, real"
for V in (Vector{Int}, Vector{Any}, Vector{String}, Vector{Real}); q("k at $V", () -> k(V())); end
q("ambiguities of k", () -> length(Test.detect_ambiguities(Ambi)))
m(x::Vector{T¹}) where {T¹} = "one type"; m(x::Vector{Union{Missing,X¹}}) where {X¹} = "missing or X"
for V in (Vector{Int}, Vector{Union{Missing,Int}}, Vector{Missing}, Vector{Union{Missing,Int,Float64}}, Vector{Any}); q("m at $V", () -> m(V())); end
q("isambiguous of m's two", () -> Base.isambiguous(methods(m)...))
q("a method with the mark replaces one without?", () -> (Core.eval(Main, :(r(x::Vector{T}) where {T} = 1; r(x::Vector{T¹}) where {T¹} = 2)); length(methods(r))))
println("--- the caches of dispatch")
nsp(@nospecialize(x::Vector{T¹})) where {T¹} = "one type"; nsp(x::Any) = "any"
q("a @nospecialize method: Int, Any, Float64, Union", () -> (nsp([1]), nsp(Any[1]), nsp([1.0]), nsp(U[1]), nsp(["a"]), nsp(Any[2])))
many(x::Vector{T¹}, y...) where {T¹} = length(y); many(x, y...) = -1
q("varargs: widened entries", () -> [many(V(), ntuple(identity, n)...) for V in (Vector{Int}, Vector{Any}, Vector{Float64}, Vector{Real}) for n in (0, 3, 9)])
println("--- a box of a marked call at 70 types in turn (the call site's cache)")
c70(xs) = [f2(x) for x in xs]; f2(x::Vector{T¹}) where {T¹} = 1; f2(x) = 0
q("sum over 40 one-type vectors and 40 unions", () -> sum(c70(Any[i <= 40 ? Vector{NTuple{i,Int}}() : Vector{Union{Missing,NTuple{i,Int}}}() for i in 1:80])))
