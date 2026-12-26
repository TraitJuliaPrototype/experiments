# calls of Julia's functions at concrete declared types: does the check ask whether Julia's code dispatches there? One line per call.
include("lib.jl")
using Printf, Dates
rows = [("s::String", "Int", "parse(Int, s)", "\"3\""), ("s::String", "String", "string(Meta.parse(s))", "\"a+b\""), ("s::String", "Vector{String}", "String[string(m.match) for m in eachmatch(r\"a+\", s)]", "\"aab\""),
 ("s::String", "String", "read(`echo \$s`, String)", "\"aab\""), ("s::String", "String", "replace(s, r\"a\" => uppercase)", "\"aab\""), ("n::Int", "String", "repr(Dict(n => \"a\"))", "3"), ("n::Int", "String", "sprint(show, MIME\"text/plain\"(), [n])", "3"),
 ("n::Int", "String", "repr(Any[n, \"a\"])", "3"), ("n::Int", "Int", "length(methods(sin))", "3"), ("n::Int", "Int", "sum(Any[n, 2.0]) isa Int ? 1 : 2", "3"), ("n::Int", "Bool", "Any[n, 2.0] == Any[n, 2.0]", "3"), ("n::Int", "Int", "count(iszero, Any[n, 2.0])", "3"),
 ("n::Int", "Vector{Int}", "sort(Vector{Int}(Any[n, 2]))", "3"), ("n::Int", "String", "join(Any[n, \"a\"], \",\")", "3"), ("n::Int", "String", "string(Symbol(\"a\", n))", "3"), ("n::Int", "String", "string(typeof(n))", "3"), ("n::Int", "String", "string(big(n))", "3"),
 ("n::Int", "Float64", "sum(Real[n, 2.0]) isa Float64 ? 1.0 : 2.0", "3"), ("n::Int", "Bool", "maximum(Real[n, 2.0]) > 1", "3"), ("n::Int", "Int", "length(sort(Real[n, 2.0]))", "3"), ("n::Int", "Bool", "Real[n, 2.0][1] < 4", "3"), ("n::Int", "Bool", "hash(Real[n, 2.0][1]) > 1", "3"),
 ("n::Int", "Int", "Int(Real[n, 2.0][1])", "3"), ("n::Int", "Vector{Int}", "push!(Int[], Real[n, 2.0][1])", "3"), ("n::Int", "Bool", "isequal(n, Real[n, 2.0][1])", "3"), ("n::Int", "Bool", "n in Real[n, 2.0]", "3"), ("n::Int", "Int", "length(Set(Any[n, 2.0]))", "3"),
 ("n::Int", "Bool", "haskey(Dict{Any,Int}(n => 1), 2)", "3"), ("n::Int", "Int", "get(Dict{Any,Int}(n => 1), n, 0)", "3"), ("n::Int", "Bool", "isempty(Any[n])", "3"), ("n::Int", "Bool", "isnothing(Any[n][1])", "3"), ("n::Int", "Int", "(z = Any[n][1]; z isa Int ? z : 0)", "3"),
 ("n::Int", "Int", "Any[n][1]::Int", "3"), ("n::Int", "String", "@sprintf(\"%d %s\", n, \"a\")", "3"), ("n::Int", "String", "try; error(\"a\", n); catch e; sprint(showerror, e); end", "3"), ("n::Int", "Int", "(c = Channel{Any}(1); put!(c, n); push!(Int[], take!(c)); 1)", "3"), ("n::Int", "Int", "foldl(+, Real[n, 2]; init = 0) isa Int ? 1 : 2", "3"),
 ("n::Int", "Int", "length(string(Date(2020, 1, n)))", "3"), ("n::Int", "Int", "length(filter(iseven, Any[n, 2]))", "3"), ("n::Int", "Int", "length(map(string, Any[n, 2]))", "3"), ("n::Int", "Int", "length(string(ntuple(i -> i, n)))", "3"), ("n::Int", "Int", "length(vcat(Any[n], [1]))", "3"), ("n::Int", "Int", "length(copy(Any[n]))", "3"), ("n::Int", "Int", "length(unique(Any[n]))", "3")]
k = 0
println(join(("body", "check", "session", "closed check", ENG ? "build" : ""), " | "))
for (a, r, b, v) in rows
    global k += 1
    p = try quiet(() -> Base.invokelatest(include_string, Main, "module M$k\nusing TraitWorld, Printf, Dates\n@enforce_fully_typed @trait_module\nexport g\nfunction g($a)::$r\n    return $b\nend\nend")); "pass" catch e; "REFUSED " * first(clean(last(split(replace(sprint(showerror, unwrap_(e)), r"\s+" => " "), "g: ", limit = 2))), 150) end
    if p != "pass"; quiet(() -> Base.invokelatest(include_string, Main, "module M$k\nusing Printf, Dates\nfunction g($a)::$r\n    return $b\nend\nend")); end
    f = Base.invokelatest(getglobal, Base.invokelatest(getglobal, Main, Symbol("M$k")), :g); x = Core.eval(Main, Meta.parse(v))
    c = Base.invokelatest(isfullytyped, Base.invokelatest(fully_typed, f, Tuple{typeof(x)}))
    s = try; Base.invokelatest(f, x); "runs" catch e; "RAISES " * string(typeof(unwrap_(e))) end
    q = ENG ? (try Base.invokelatest(TW.Bounds.ask_build, Tuple{typeof(f), typeof(x)}, Base.get_world_counter(), TW._build_base()).state catch; :raised end) : ""
    println(join((b, p, s, c ? "typed" : "NOT typed", q), " | "))
end
