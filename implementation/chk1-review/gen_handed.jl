# E: a function handed to Julia's code: a right program and its wrong twins (an edit of the function handed on), over many shapes.
# (name, argument types, its body with the function `F`, declared result, the call's arguments at Int, at String, the kind of `F`)
V, VI, VS = "v::Vector{T}", "[1, 2, 3]", "[\"a\", \"b\", \"c\"]"
D, DI, DS = "d::Dict{T, Int}", "Dict(1 => 2, 3 => 4)", "Dict(\"a\" => 2, \"b\" => 4)"
SHAPES = [
 ("any", V, "any(F, v)", "Bool", VI, VS, :pred), ("all", V, "all(F, v)", "Bool", VI, VS, :pred), ("count", V, "count(F, v)", "Int", VI, VS, :pred),
 ("filter", V, "filter(F, v)", "Vector{T}", VI, VS, :pred), ("filter!", V, "filter!(F, v)", "Vector{T}", VI, VS, :pred), ("findfirst", V, "findfirst(F, v)", "Union{Nothing, Int}", VI, VS, :pred),
 ("findall", V, "findall(F, v)", "Vector{Int}", VI, VS, :pred), ("findnext", V, "findnext(F, v, 2)", "Union{Nothing, Int}", VI, VS, :pred), ("findlast", V, "findlast(F, v)", "Union{Nothing, Int}", VI, VS, :pred),
 ("map", V, "map(F, v)", "Vector{T}", VI, VS, :map), ("map!", V, "map!(F, copy(v), v)", "Vector{T}", VI, VS, :map), ("bcast", V, "F.(v)", "Vector{T}", VI, VS, :map),
 ("foreach", V, "foreach(F, v)", "Nothing", VI, VS, :map), ("compr", V, "T[F(x) for x in v]", "Vector{T}", VI, VS, :map), ("compr0", V, "[F(x) for x in v]", "Vector{T}", VI, VS, :map),
 ("collectgen", V, "collect(F(x) for x in v)", "Vector{T}", VI, VS, :map), ("itmap", V, "collect(T, Iterators.map(F, v))", "Vector{T}", VI, VS, :map),
 ("itfilter", V, "collect(Iterators.filter(F, v))", "Vector{T}", VI, VS, :pred), ("sumkey", V, "sum(F, v)", "Int", VI, VS, :key), ("mapreduce", V, "mapreduce(F, +, v; init = 0)", "Int", VI, VS, :key),
 ("mapreduce0", V, "mapreduce(F, +, v)", "Int", VI, VS, :key), ("mapfoldl", V, "mapfoldl(F, +, v; init = 0)", "Int", VI, VS, :key), ("maximumkey", V, "maximum(F, v)", "Int", VI, VS, :key), ("argmax", V, "argmax(F, v)", "T", VI, VS, :key),
 ("sortby", V, "sort(v; by = F)", "Vector{T}", VI, VS, :key), ("sort!by", V, "sort!(v; by = F)", "Vector{T}", VI, VS, :key), ("sortperm", V, "sortperm(v; by = F)", "Vector{Int}", VI, VS, :key), ("sortlt", V, "sort(v; lt = F)", "Vector{T}", VI, VS, :lt),
 ("sort!lt", V, "sort!(v; lt = F, alg = InsertionSort)", "Vector{T}", VI, VS, :lt), ("issorted", V, "issorted(v; lt = F)", "Bool", VI, VS, :lt), ("uniqueby", V, "unique(F, v)", "Vector{T}", VI, VS, :key),
 ("reduce", V, "reduce(F, v)", "T", VI, VS, :op), ("reduceinit", V, "reduce(F, v; init = v[1])", "T", VI, VS, :op), ("foldl", V, "foldl(F, v)", "T", VI, VS, :op), ("foldr", V, "foldr(F, v)", "T", VI, VS, :op),
 ("accumulate", V, "accumulate(F, v)", "Vector{T}", VI, VS, :op), ("accumulate!", V, "accumulate!(F, copy(v), v)", "Vector{T}", VI, VS, :op), ("map2", V, "map(F, v, v)", "Vector{T}", VI, VS, :op), ("bcast2", V, "F.(v, v)", "Vector{T}", VI, VS, :op),
 ("ntuple", "x::T", "ntuple(i -> F(x), 3)", "Tuple{T, T, T}", "1", "\"a\"", :map), ("ntupleval", "x::T", "ntuple(i -> F(x), Val(12))", "NTuple{12, T}", "1", "\"a\"", :map), ("maptuple", "x::T", "map(F, (x, x))", "Tuple{T, T}", "1", "\"a\"", :map),
 ("anytuple", "x::T", "any(F, (x, x))", "Bool", "1", "\"a\"", :pred), ("mapntup", "x::T", "map(F, (a = x, b = x))", "@NamedTuple{a::T, b::T}", "1", "\"a\"", :map), ("maptuple20", "x::NTuple{20, T}", "map(F, x)", "NTuple{20, T}", "ntuple(identity, 20)", "ntuple(string, 20)", :map),
 ("foldltuple", "x::NTuple{40, T}", "foldl(F, x)", "T", "ntuple(identity, 40)", "ntuple(string, 40)", :op),
 ("get", D * ", k::T", "get(() -> F(k), d, k)", "Int", DI * ", 9", DS * ", \"z\"", :key), ("get!", D * ", k::T", "get!(() -> F(k), d, k)", "Int", DI * ", 9", DS * ", \"z\"", :key),
 ("anykeys", D, "any(F, keys(d))", "Bool", DI, DS, :pred), ("filterdict", D, "filter(kv -> F(kv[1]), d)", "Dict{T, Int}", DI, DS, :pred), ("sumdict", D, "sum(kv -> F(kv.first), d)", "Int", DI, DS, :key),
 ("anyset", "s::Set{T}", "any(F, s)", "Bool", "Set([1, 2])", "Set([\"a\"])", :pred), ("filterset", "s::Set{T}", "filter(F, s)", "Set{T}", "Set([1, 2])", "Set([\"a\"])", :pred),
 ("matmap", "m::Matrix{T}", "map(F, m)", "Matrix{T}", "[1 2; 3 4]", "[\"a\" \"b\"]", :map), ("anyview", V, "any(F, view(v, 1:2))", "Bool", VI, VS, :pred), ("sumrange", "x::T", "sum(i -> F(x), 1:3)", "Int", "1", "\"a\"", :key),
 ("sprint", "x::T", "sprint(io -> print(io, F(x)))", "String", "1", "\"a\"", :key), ("ifcomp", V, "any(!F, v)", "Bool", VI, VS, :pred), ("comp", V, "any(iszero ∘ F, v)", "Bool", VI, VS, :key), ("fix", V, "any(Base.Fix1(F, v[1]), v)", "Bool", VI, VS, :lt),
 ("lock", "x::T", "(l = ReentrantLock(); lock(() -> F(x), l))", "T", "1", "\"a\"", :map), ("zipmap", V, "map(t -> F(t[1], t[2]), zip(v, v))", "Vector{T}", VI, VS, :op), ("enum", V, "all(t -> F(t[2]), enumerate(v))", "Bool", VI, VS, :pred),
 ("do", V, "map(v) do x; F(x) end", "Vector{T}", VI, VS, :map), ("ntupdyn", "x::T, n::Int", "length(ntuple(i -> F(x), n))", "Int", "1, 12", "\"a\", 12", :map), ("searchsorted", V, "searchsortedfirst(v, v[1]; by = F)", "Int", VI, VS, :key), ("partialsort", V, "partialsort!(v, 1; by = F)", "T", VI, VS, :key),
 ("findmax", V, "findmax(F, v)", "Tuple{Int, Int}", VI, VS, :key), ("extrema", V, "extrema(F, v)", "Tuple{Int, Int}", VI, VS, :key), ("replace", V, "replace(F, v)", "Vector{T}", VI, VS, :map), ("splitby", V, "count(F, Iterators.reverse(v))", "Int", VI, VS, :pred),
 ("mapreducedims", "m::Matrix{T}", "mapreduce(F, +, m; dims = 1)", "Matrix{Int}", "[1 2; 3 4]", "[\"a\" \"b\"]", :key), ("takewhile", V, "collect(Iterators.takewhile(F, v))", "Vector{T}", VI, VS, :pred), ("dropwhile", V, "length(collect(Iterators.dropwhile(F, v)))", "Int", VI, VS, :pred),
]
KIND = Dict(:pred => ("x::T", "x::Int", "x::String", "Bool", "x !== nothing", "\"a\""), :map => ("x::T", "x::Int", "x::String", "T", "x", "2.5im"), :key => ("x::T", "x::Int", "x::String", "Int", "1", "\"a\""),
            :lt => ("x::T, y::T", "x::Int, y::Int", "x::String, y::String", "Bool", "false", "\"a\""), :op => ("x::T, y::T", "x::Int, y::Int", "x::String, y::String", "T", "x", "2.5im"))
for (n, args, body, R, ci, cs, k) in SHAPES
    a, ai, as, r, good, other = KIND[k]
    P = "p($a)::$r where {T} = $good"; U = "p($a) where {T} = $good"
    G = "export g\nfunction g($args)::$R where {T}\nreturn " * replace(body, "F" => "p") * "\nend"
    calls = ["g($ci)", "g($cs)"]
    c("$n:right", :pass, "$P\n$G", calls...)
    c("$n:raise1", :refuse, "$P\np($ai)::$(r == "T" ? "Int" : r) = nosuch(x)\n$G", calls...)
    c("$n:result1", :refuse, "$U\np($ai) = $other\n$G", calls...)
    c("$n:nomethod", :refuse, "p($as)::$(r == "T" ? "String" : r) = $good\n$G", calls...)
    c("$n:needs", :refuse, "p($a)::$r where {T} = (x < x; $good)\n$G", "g($(replace(ci, r"\b(\d+)\b" => s"\1im", )))", "g($cs)")
end
