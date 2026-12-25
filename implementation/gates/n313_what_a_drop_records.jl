# Gate (stage drops, E-990, finding 941; compiler §4.8): what a lookup records of the methods it drops, one row for each condition of the rule, where it holds and
# where it fails. A drop that no membership undoes records nothing; the others record a set and what could join it, never "every membership" where a type says it.
#   the call's types; the method's; the memberships in force; what is recorded: `X: Vector` is "no member of `X` under `Vector` but those in force".
# On f62ad2edb9 five rows record every membership of a set, and one records nothing where a membership changes the answer.
# project: TraitWorld
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Warn)
include(joinpath(@__DIR__, "..", "drops", "rows.jl"))
const CASES = [
  # final: another type at a position that no membership moves, another length, another callee (the last column's `g`), two types of one family
  ("X, Int", "D1, String", [], ""), ("X", "D1, D2", [], ""), ("X, Vararg{X}", "D1, D2", [], "X: D1"), ("Tuple{X,Int}", "Tuple{D1,String}", [], ""),
  ("V{<:X}", "Ph{D1}", [], ""), ("AP{<:X}", "Qh{D1,D2}", [], "X: Vector{D1}"), ("AP{<:AP{<:X}}", "Qh{D1,D2}", [], ""),
  # the call's type takes no type under a set: an invariant parameter, a type (a membership's walk asks the method again)
  ("V{X}", "V{D1}", [], ""), ("Type{X}", "Type{D1}", [], ""), ("D1", "Y", [], ""), ("D1", "V{<:Y}", [], ""), ("V{D1}", "V{<:Y}", [], ""),
  # a type, through a bound, a union, a tuple, a supertype; beside a position that a membership's walk covers
  ("X", "D1", [], "X: D1"), ("V{<:X}", "V{D1}", [], "X: D1"), ("Union{Int,X}", "Union{D1,V{D1}}", [], "X: Union{D1, Vector{D1}}"), ("Tuple{X,Int}", "Tuple{D1,Int}", [], "X: D1"),
  ("Ph{<:X}", "AP{D1}", [], "X: D1"), ("D1, X", "Y, D2", [], "X: D2"), ("X", "Type{D1}", [], "X: Type{D1}"), ("X", "DataType", [], "X: DataType"),
  # the method's type names a set: what could join it; the members in force each by a pair of its own
  ("X", "V{<:Y}", [], "X: Vector"), ("X", "Tuple{Int,Y}", ["X Tuple{Int,D3}"], "X: Tuple{Int64, Any}; Y: D3"),
  ("X", "V{<:V{<:Y}}", [], "X: Vector{<:Vector}"), ("X", "Tuple{Int,Y}", [], "X: Tuple{Int64, Any}"),
  # both name one: each side takes types
  ("V{<:X}", "Y", [], "Y: Vector"), ("All{V,X}", "Y", ["X V{D1}"], "Y: Vector"), ("All{D1,X}", "D2", ["X D1"], ""),
  # a variable shared by two arguments has the value of the other; one that bounds another has not
  ("Type{D1}, X", "Type{T}, V{T} where T", [], "X: Vector{D1}"), ("AP{<:X}, X", "Union{Nothing,T}, V{<:T} where T", [], "X: Vector{<:T} where T"),
]
fails = 0
for (k, (q, m, now, want)) in enumerate(CASES)
    M = Module(Symbol(:Case, k)); ev(s) = Core.eval(M, Meta.parseall(s)); ev("using TraitWorld"); ev(DECLS); foreach(e -> ev("@implement $e"), now)
    b, w = occursin(" where ", m) ? split(m, " where ") : (m, ""); ps(s) = (d = 0; out = [""]; for c in s; d += (c in "{(") - (c in "})"); c == ',' && d == 0 ? push!(out, "") : (out[end] *= c); end; strip.(out))
    ev("function g end; g($(join(["::$a" for a in ps(b)], ", ")))$(isempty(w) ? "" : " where {$w}") = 1"); t = ev("Tuple{typeof(g), $q}")
    a, z, amb = Ref(UInt(1)), Ref(typemax(UInt)), Ref(Int32(0))
    r = Base.invokelatest() do; ccall(:jl_matching_methods_cells, Any, (Any, Any, Cint, Cint, UInt, Ptr{UInt}, Ptr{UInt}, Ptr{Int32}), t, nothing, -1, 0, Base.get_world_counter(), a, z, amb); end
    cell(c) = (p = Base.unwrap_unionall(c isa Core.SimpleVector ? c[1] : c).parameters; s = p[3].parameters[1]; string(nameof(p[2].parameters[1].ub), ": ", replace(string(s isa TypeVar ? s.ub : s), "Main.Case$k." => "")))
    got = r isa Core.SimpleVector ? join(sort!([cell(c) for c in r[2]]), "; ") : ""; ok = got == want; global fails += !ok
    println(ok ? "PASS " : "FAIL ", "g(::$m) at ($q)", isempty(now) ? "" : " with " * join(now, ", "), ": ", isempty(want) ? "nothing" : want, ok ? "" : " (got $(isempty(got) ? "nothing" : got))")
end
fails == 0 || (println("n313_what_a_drop_records: FAILED: ", fails); exit(1))
println("n313_what_a_drop_records: OK")
