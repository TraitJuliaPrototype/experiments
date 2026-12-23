# m424-review (E-818): values made while the member held, used after it has ended: what re-applies their type, at run time and
# in the compiler.      ended.jl
using TraitWorld
@trait Q
struct HT; x::Int; end
struct Fo{T<:Q,S}; s::S; end
Base.:(==)(a::Fo, b::Fo) = a.s == b.s
@implement Q HT
w1 = Base.get_world_counter()
const A = (Fo{HT,Int}(1), Fo{HT,String}("a"), Fo{HT,Float64}(1.0), Fo{HT,Char}('c'), Fo{HT,Symbol}(:s), Fo{HT,Bool}(true))
const V = [Fo{HT,Int}(1), Fo{HT,Int}(2)]
delete_membership(Q, HT)
t(n, f) = println(rpad(n, 34), try first(repr(Base.invokelatest(f)), 90) catch e; "RAISES " * first(sprint(showerror, e), 110) end)
t("array of two", () -> length([A[1], A[2]]))
t("array of six", () -> length([A...]))
t("typejoin", () -> typejoin(typeof(A[1]), typeof(A[2])))
t("promote_typejoin", () -> Base.promote_typejoin(typeof(A[1]), typeof(A[2])))
t("collect of a generator", () -> length(collect(a for a in A)))
t("map over a tuple to a vector", () -> length(map(identity, Any[A...])))
t("copy, similar, vcat", () -> (length(copy(V)), length(similar(V)), length(vcat(V, V))))
t("Dict of them", () -> length(Dict(1 => A[1], 2 => A[2])))
t("Set of them", () -> length(Set(V)))
t("show", () -> string(A[1], V))
t("broadcast", () -> length((x -> x.s).(V)))
t("eltype re-applied", () -> Base.typename(typeof(A[1])).wrapper{HT,Int})
g1(i) = i == 1 ? A[1] : i == 2 ? A[2] : i == 3 ? A[3] : i == 4 ? A[4] : i == 5 ? A[5] : A[6]
t("inference joins six", () -> g1(3).s)
g2(n) = (x = A[1]; for i in 1:n; x = g1(i); end; x)
t("inference joins in a loop", () -> g2(3).s)
g3(n) = (x = (A[1], 1); for i in 1:n; x = (g1(i), i); end; x[1].s)
t("inference joins tuples", () -> g3(3))
g4(x, n) = n == 0 ? x : g4(Fo{HT,typeof(x)}(x), n - 1)
t("inference limits a growing type", () -> g4(A[1], 0).s)
g5(x::Fo{T,S}) where {T,S} = Tuple{T,S}
t("static parameters", () -> g5(A[1]))
t("return_types, with the member", () -> Base.return_types(g3, (Int,); world = w1))
t("return_types, ended", () -> Base.return_types(g3, (Int,)))
t("code_typed, ended", () -> length(code_typed(g1, (Int,))))
