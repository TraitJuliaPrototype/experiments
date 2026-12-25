# decl-review, choice 5: what the engine's new narrowing, the stated splits, the chain and the reading of a call left to dispatch accept
f(sig, body, r = "Int", w = "") = "export g\nfunction g($sig)::$r$(isempty(w) ? "" : " where {$w}")\n$body\nend\n"
P(n, b, cl...; k...) = c(n, :pass, b, cl...; k...); R(n, b, cl...; k...) = c(n * "/wrong", :refuse, b, cl...; k...)
FL = "T <: FloatLike"; VT = "v::Vector{T}"
BX = "export Bx, g, h\n@trait Bx begin\nw(b::Bx)::Bool\nk(b::Bx)::Int\nend\nstruct B1; end\n@implement Bx B1 begin\nw(b) = true\nk(b) = 1\nend\nstruct B2; end\n@implement Bx B2 begin\nw(b) = false\nk(b) = 2\nend\n"
VB(n, r, body) = BX * "function g(v::Vector{Bx})::$r\nreturn $body\nend\nh()::$r = g(Bx[B1(), B2()])\n"
# --- G: a function given to Julia's at a vector of boxes, that answers what Julia's code cannot use
for (n, r, right, wrong) in (
    ("any", "Bool", "any(b -> w(b), v)", "any(b -> k(b), v)"), ("all", "Bool", "all(b -> w(b), v)", "all(b -> k(b), v)"),
    ("count", "Int", "count(b -> w(b), v)", "count(b -> k(b), v)"), ("filter", "Vector{Bx}", "filter(b -> w(b), v)", "filter(b -> k(b), v)"),
    ("findfirst", "Int", "something(findfirst(b -> w(b), v), 0)", "something(findfirst(b -> k(b), v), 0)"),
    ("sum", "Int", "sum(b -> k(b), v)", "sum(b -> \"a\", v)"), ("mapreduce", "Int", "mapreduce(b -> k(b), +, v)", "mapreduce(b -> (k(b), 1), +, v)"),
    ("mapreduce-init", "Int", "mapreduce(b -> k(b), +, v; init = 0)", "mapreduce(b -> \"a\", +, v; init = 0)"),
    ("maximum", "Int", "maximum(b -> k(b), v)", "maximum(b -> k(b) == 1 ? 1 : \"a\", v)"), ("minimum", "Int", "minimum(b -> k(b), v)", "minimum(b -> k(b) == 1 ? 1 : :a, v)"),
    ("foldl", "Int", "foldl((a, b) -> a + k(b), v; init = 0)", "foldl((a, b) -> a + 1, v; init = \"a\")"),
    ("foldl-later", "Int", "foldl((a, b) -> k(b), v; init = 0)", "foldl((a, b) -> k(b) == 1 ? \"a\" : a + 1, v; init = 0)"),
    ("map", "Vector{Int}", "map(b -> k(b), v)", "map(b -> \"a\", v)"), ("comp", "Vector{Int}", "[k(b) for b in v]", "Int[w(b) ? 1 : \"a\" for b in v]"),
    ("sort-by", "Vector{Bx}", "sort(v; by = b -> k(b))", "sort(v; by = b -> k(b) == 1 ? 1 : \"a\")"), ("sort-lt", "Vector{Bx}", "sort(v; lt = (a, b) -> k(a) < k(b))", "sort(v; lt = (a, b) -> k(a))"),
    ("foreach", "Nothing", "foreach(b -> k(b), v)", "foreach(b -> k(b) + \"a\", v)"), ("argmax", "Bx", "argmax(b -> k(b), v)", "argmax(b -> k(b) == 1 ? 1 : \"a\", v)"),
    ("extrema", "Tuple{Int, Int}", "extrema(b -> k(b), v)", "extrema(b -> k(b) == 1 ? 1 : \"a\", v)"), ("unique", "Int", "length(unique(b -> k(b), v))", "length(unique(b -> k(b) + \"a\", v))"),
    ("accumulate", "Vector{Int}", "accumulate((a, b) -> a + b, [k(b) for b in v])", "accumulate((a, b) -> \"a\", [k(b) for b in v])"),
    ("findall", "Int", "length(findall(b -> w(b), v))", "length(findall(b -> k(b), v))"), ("ntuple", "Int", "sum(ntuple(i -> k(v[i]), 2))", "sum(ntuple(i -> \"a\", 2))"),
    ("get", "Int", "get(() -> k(v[1]), Dict(1 => 2), 3)", "get(() -> \"a\", Dict(1 => 2), 3)"), ("takewhile", "Int", "length(collect(Iterators.takewhile(b -> w(b), v)))", "length(collect(Iterators.takewhile(b -> k(b), v)))"),
    ("partition", "Int", "length(collect(Iterators.filter(b -> w(b), v)))", "length(collect(Iterators.filter(b -> k(b), v)))"),
    ("sprint", "String", "sprint(io -> print(io, k(v[1])))", "sprint(io -> print(io, k(v[1]) + \"a\"))"), ("getbang", "Int", "get!(() -> k(v[1]), Dict(1 => 2), 3)", "get!(() -> \"a\", Dict(1 => 2), 3)"))
    P("G:$n", VB(n, r, right), "h()"); R("G:$n", VB(n, r, wrong), "h()")
end
# --- A: the same at a vector whose items are of two known types, or a member type of the module (not a box)
U2(r, b) = "export g\nfunction g(v::Vector{Union{Int, String}})::$r\nreturn $b\nend\n"
for (n, r, right, wrong) in (("any", "Bool", "any(x -> x isa Int, v)", "any(x -> x, v)"), ("filter", "Int", "length(filter(x -> x isa Int, v))", "length(filter(x -> x isa Int ? true : x, v))"),
    ("sum", "Int", "sum(x -> x isa Int ? x : 1, v)", "sum(x -> x, v)"), ("maximum", "Int", "maximum(x -> x isa Int ? x : 1, v)", "maximum(x -> x, v)"),
    ("map", "Vector{Int}", "map(x -> x isa Int ? x : 1, v)", "map(x -> x, v)"), ("sort", "Int", "length(sort(v; by = x -> x isa Int ? x : 1))", "length(sort(v; by = x -> x))"))
    P("A:$n", U2(r, right), "g(Union{Int, String}[1, \"a\"])"); R("A:$n", U2(r, wrong), "g(Union{Int, String}[1, \"a\"])")
end
# --- N: a value tested against a variable's own type
P("N:any", f("x::Any, y::T", "x isa T && return x\nreturn y", "T", "T"), "g(1, 2); g(\"a\", 2)")
P("N:arith", f("x::Any, y::T", "x isa T && return x + y\nreturn y", "T", FL), "g(1.0, 2.0); g(\"a\", 2.0)")
P("N:union", f("x::Union{T, String}, y::T", "return x isa T ? x : y", "T", "T"), "g(\"a\", 2); g(1, 2); g(\"a\", \"b\")")
P("N:else", f("x::Union{T, String}, y::T", "return x isa T ? 0 : length(x)", "Int", "T"), "g(\"a\", 2); g(1, 2); g(\"a\", \"b\")")
P("N:two", f("x::S, y::T", "x isa T && return x\nreturn y", "T", "S, T"), "g(1, 2); g(\"a\", 2)")
P("N:vector", f("x::Any, y::T", "x isa Vector{T} && return x[1]\nreturn y", "T", "T"), "g([1], 2); g([], 2)")
R("N:else-other", f("x::Any, y::T", "x isa T && return 1\nreturn length(x)", "Int", "T"), "g(:a, 2)")
R("N:then-other", f("x::Any, y::T", "x isa T && return x + 1\nreturn 1", "Int", "T"), "g(\"a\", \"b\")")
R("N:reassigned", f("x::Any, y::T, z::Any", "b = x isa T\nx = z\nb && return x\nreturn y", "T", "T"), "g(1, 2, \"a\")")
R("N:closure", f("x::Any, y::T, z::Any", "h = () -> (x = z; nothing)\nif x isa T\nh()\nreturn x\nend\nreturn y", "T", "T"), "g(1, 2, \"a\")")
MF = "export M, g, sw\nmutable struct M; x::Any; end\nfunction sw(m::M)::Nothing\nm.x = \"a\"\nreturn nothing\nend\n"
R("N:field", MF * "function g(m::M, y::T)::T where {T}\nif m.x isa T\nsw(m)\nreturn m.x\nend\nreturn y\nend\n", "g(M(1), 2)")
R("N:field-write", MF * "function g(m::M, y::T)::T where {T}\nif m.x isa T\nm.x = \"a\"\nreturn m.x\nend\nreturn y\nend\n", "g(M(1), 2)")
R("N:field-union", "export M, g\nmutable struct M{T}; x::Union{T, String}; end\nfunction g(m::M{T}, y::T)::T where {T}\nif m.x isa T\nm.x = \"a\"\nreturn m.x\nend\nreturn y\nend\n", "g(M{Int}(1), 2)")
P("N:field-const", "export M, g\nstruct M; x::Any; end\nfunction g(m::M, y::T)::T where {T}\nx = m.x\nif x isa T\nreturn x\nend\nreturn y\nend\n", "g(M(1), 2)")
R("N:ref", f("r::Base.RefValue{Any}, y::T", "if r[] isa T\nr[] = \"a\"\nreturn r[]\nend\nreturn y", "T", "T"), "g(Ref{Any}(1), 2)")
R("N:vec-index", f("v::Vector{Any}, y::T", "if v[1] isa T\nreturn v[2]\nend\nreturn y", "T", "T"), "g(Any[1, \"a\"], 2)")
R("N:not", f("x::Any, y::T", "if !(x isa T)\nreturn x\nend\nreturn y", "T", "T"), "g(\"a\", 2)")
R("N:or", f("x::Any, z::Any, y::T", "if x isa T || z isa T\nreturn x\nend\nreturn y", "T", "T"), "g(\"a\", 1, 2)")
P("N:and", f("x::Any, z::Any, y::T", "if x isa T && z isa T\nreturn z\nend\nreturn y", "T", "T"), "g(\"a\", 1, 2); g(1, 2, 3)")
R("N:trait", BX * "function r(x::Any, y::T)::T where {T <: Bx}\nx isa T && return x\nreturn x\nend\nexport r", "r(1, B1())")
R("N:type-of-type", f("x::Any, ::Type{T}", "x isa Type{T} && return x\nreturn 1", "Int", "T"), "g(Int, Int)")
R("N:loop", f("v::Vector{Any}, y::T", "x = v[1]\nfor i in 1:2\nif x isa T\nx = v[2]\nend\nend\nx isa T || return y\nreturn v[2]", "T", "T"), "g(Any[1, \"a\"], 2)")
# --- C: the chain and the splits
P("C:strings", f("a::String, b::SubString{String}, c::T", "return string(a, b, c)", "String", "T"), "g(\"a\", SubString(\"b\", 1, 1), 1)")
R("C:chain-string", f("x::T, s::String", "return 0.5 * x * s", "T", FL), "g(1.0, \"a\")")
R("C:chain-last", f("x::T, s::Union{T, Missing}", "return x + x + s", "T", FL), "g(1.0, missing)")
P("C:chain-missing", f("x::T, s::Union{T, Missing}", "return x + s", "Union{T, Missing}", FL), "g(1.0, missing); g(1.0, 2.0)")
R("C:union-missing", f("x::T, s::Union{T, Missing}", "return x + s", "T", FL), "g(1.0, missing)")
P("C:chain-int", f("x::T", "return 1 + x + 2 + 3", "T", FL), "g(1.0f0)")
P("C:chain-lit4", f("x::T", "return 2 * 0.5 * x * x", "T", FL), "g(1.0f0)")
R("C:chain-vec", f("x::T, v::Vector{T}", "return (2.0 * x * v)[1]", "Float64", FL), "g(1.0f0, [1.0f0])")
P("C:chain-pow", f("x::T", "return 2 * x^2 * 0.5", "T", FL), "g(1.0f0)")
P("C:chain-big", f("x::T, y::T, z::T, u::T", "return x + y + z + u", "T", FL), "g(big(1.0), big(1.0), big(1.0), big(1.0))")
# --- K: conversions whose target's items convert, but no method makes the container
R("K:range", f("v::Vector{T}", "return convert(UnitRange{T}, v)", "UnitRange{T}", "T <: IntegerLike"), "g([1, 2])")
R("K:own", "export Ri, g\nstruct Ri{T} <: AbstractVector{T}; a::Vector{T}; n::Int; end\nBase.size(r::Ri{T}) where {T} = size(r.a)\nfunction Base.getindex(r::Ri{T}, i::Int)::T where {T}\nreturn r.a[i]\nend\nfunction g(v::Vector{T})::Ri{T} where {T}\nreturn convert(Ri{T}, v)\nend\n", "g([1, 2])")
R("K:dims", f("v::Vector{T}", "return convert(Matrix{T}, v)", "Matrix{T}", "T"), "g([1, 2])")
R("K:dict", f("d::Dict{T, Int}", "return convert(IdDict{T, String}, d)", "IdDict{T, String}", "T"), "g(Dict(1 => 1))")
R("K:tuple-len", f("x::T", "return (x, 1)", "Tuple{T}", "T"), "g(1)")
P("K:vararg", f("x::T", "return (x, x)", "Tuple{Vararg{T}}", "T"), "g(1)")
R("K:vararg-bad", f("x::T", "return (x, 1)", "Tuple{Vararg{T}}", "T"), "g(\"a\")")
R("K:named-order", f("x::T, y::S", "return (; b = y, a = x)", "@NamedTuple{a::T, b::S}", "S, T"), "g(1, \"a\")")
R("K:pair", f("x::T", "return x => 1", "Pair{Int, Int}", "T"), "g(\"a\")")
R("K:ref", f("x::T", "r = Ref{Int}(1)\nr[] = x\nreturn 1", "Int", "T"), "g(\"a\")")
R("K:nested", f("v::Vector{Vector{T}}", "return convert(Vector{Vector{Int}}, v)", "Vector{Vector{Int}}", "T"), "g([[\"a\"]])")
R("K:push-many", f("v::Vector{Int}, x::T", "push!(v, 1, x)\nreturn 1", "Int", "T"), "g([1], \"a\")")
R("K:append", f("v::Vector{Int}, x::Vector{T}", "append!(v, x)\nreturn 1", "Int", "T"), "g([1], [\"a\"])")
R("K:copyto", f("v::Vector{Int}, x::Vector{T}", "copyto!(v, x)\nreturn 1", "Int", "T"), "g([1], [\"a\"])")
R("K:insert", f("v::Vector{Int}, x::T", "insert!(v, 1, x)\nreturn 1", "Int", "T"), "g([1], \"a\")")
R("K:literal", f("x::T", "return Int[1, x]", "Vector{Int}", "T"), "g(\"a\")")
R("K:setdict", f("d::Dict{Int, Int}, x::T", "d[x] = 1\nreturn 1", "Int", "T"), "g(Dict(1 => 1), \"a\")")
R("K:merge", f("d::Dict{Int, Int}, x::Dict{T, Int}", "merge!(d, x)\nreturn 1", "Int", "T"), "g(Dict(1 => 1), Dict(\"a\" => 1))")
R("K:bcast", f("v::Vector{Int}, x::Vector{T}", "v .= x\nreturn 1", "Int", "T"), "g([1], [\"a\"])")
R("K:fill", f("v::Vector{Int}, x::T", "fill!(v, x)\nreturn 1", "Int", "T"), "g([1], \"a\")")
R("K:setindexes", f("v::Vector{Int}, x::Vector{T}", "v[1:1] = x\nreturn 1", "Int", "T"), "g([1], [\"a\"])")
R("K:symbol", f("x::T", "s::Symbol = x\nreturn 1", "Int", "T <: AbstractString"), "g(\"a\")")
R("K:real", f("v::Vector{Real}, x::T", "push!(v, x)\nreturn 1", "Int", "T"), "g(Real[1], \"a\")")
R("K:absstring", f("v::Vector{AbstractString}, x::T", "push!(v, x)\nreturn 1", "Int", "T"), "g(AbstractString[\"a\"], 1)")
