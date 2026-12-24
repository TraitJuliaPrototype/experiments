# chk1, the repairs after the review: the neighbours of each repaired rule, wrong programs beside right twins (../chk1-review/harness.jl; twins.sh).
G = "export g\n"
TG = "struct Tag{T} end\nexport Tag\n"
# --- E: a question about two types' identity, answered at the stand-ins' (657): `===`'s neighbours. Two variables may be one type.
two(n, cond, extra = ""; R = "T, R <: FloatLike", x = "g(1.0, 2.0)", y = "g(1, 2.0)") = begin
    c("E:$n", :refuse, TG * extra * G * "g(x::T, y::R)::Int where {$R} = ($cond) ? \"a\" + 1 : 1", x)
    c("E:$n-right", :pass, TG * extra * G * "g(x::T, y::R)::Int where {$R} = ($cond) ? 2 : 1", "$x == 2 || nosuch()", "$y == 1 || nosuch()")
end
two("typeof", "typeof(x) === typeof(y)")
two("types", "T === R")
two("types-eq", "T == R")
two("types-isequal", "isequal(T, R)")
two("subtype", "T <: R")
two("isa-type", "x isa R")
two("tag-isequal", "isequal(Tag{T}(), Tag{R}())")
two("tag-eq", "Tag{T}() == Tag{R}()")
two("tag-objectid", "objectid(Tag{T}()) == objectid(Tag{R}())")
two("tag-hash", "hash(Tag{T}()) == hash(Tag{R}())")
two("type-objectid", "objectid(T) == objectid(R)")
two("type-hash", "hash(T) == hash(R)")
two("nameof", "nameof(T) === nameof(R)")
two("string", "string(T) == string(R)")
two("val", "Val{T}() === Val{R}()")
two("vec-types", "Vector{T} === Vector{R}")
two("tuple", "(Tag{T}(), 1) === (Tag{R}(), 1)")
two("tag-in", "Tag{T}() in (Tag{R}(),)")
two("iddict", "haskey(IdDict{Any, Int}(T => 1), R)")
two("iddict-tag", "haskey(IdDict{Any, Int}(Tag{T}() => 1), Tag{R}())")
c("E:dict-tag", :refuse, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = haskey(Dict{Any, Int}(Tag{T}() => 1), Tag{R}()) ? \"a\" + 1 : 1", "g(1.0, 2.0)")
two("sizeof", "sizeof(T) == sizeof(R)"; y = "g(Int8(1), 2.0)")
two("isbits", "isbitstype(T) == isbitstype(R)"; y = "g(\"a\", 2.0)")
two("eltype", "eltype(Vector{T}) === eltype(Vector{R})")
two("dispatch", "same(Tag{T}(), Tag{R}())", "same(a::Tag{A}, b::Tag{A}) where {A} = true\nsame(a, b) = false\n")
two("dispatch-val", "same(Val{T}(), Val{R}())", "same(a::Val{A}, b::Val{A}) where {A} = true\nsame(a, b) = false\n")
two("dispatch-type", "same(T, R)", "same(::Type{A}, ::Type{A}) where {A} = true\nsame(a, b) = false\n")
two("const-type", "T === Float64"; R = "T, R")
two("const-tag", "Tag{T}() === Tag{Float64}()"; R = "T, R")
c("E:never", :pass, TG * G * "g(x::T)::Int where {T <: FloatLike} = Tag{T}() === nothing ? \"a\" + 1 : 1", "g(1.0)")
# --- T: a declaration settles a call only where its owner's check passed (636)
DEPB = "export bad, good\nfunction bad(x::T)::T where {T}\nreturn nosuch(x)\nend\nfunction good(x::T)::T where {T}\nreturn x\nend"
for (m, md) in [("failed", "@warn_not_fully_typed"), ("never", "")]
    c("T:$m-open", :refuse, G * "g(x::T)::T where {T} = bad(x)", "g(1)"; dep = DEPB, mode = md)
    c("T:$m-conc", :refuse, G * "g(x::Int)::Int = bad(x)", "g(1)"; dep = DEPB, mode = md)
    c("T:$m-good", :any, G * "g(x::T)::T where {T} = good(x)", "g(1)"; dep = DEPB, mode = md)
end
c("T:passed", :pass, G * "g(x::T)::T where {T} = good(x)", "g(1)"; dep = "export good\nfunction good(x::T)::T where {T}\nreturn x\nend")
c("T:passed-residual", :pass, G * "g(v::Vector{T})::Vector{T} where {T} = so(v)", "g([2, 1])"; dep = "export so\nso(v::Vector{T})::Vector{T} where {T} = sort(v)")
# --- L: what undeclared code calls that the bound does not state (656)
NO = "struct No\nx::Int\nend\nexport No\n"
c("L:sort", :any, NO * G * "g(v::Vector{T})::Vector{T} where {T} = sort(v)", "g([2, 1])", "g([No(2), No(1)])")
c("L:sort-own", :refuse, NO * G * "g(v::Vector{No})::Vector{No} = sort(v)", "g([No(2), No(1)])")
c("L:sort-own-param", :any, "struct El{T}\nx::T\nend\nexport El\n" * G * "g(v::Vector{El{T}})::Vector{El{T}} where {T} = sort(v)", "g([El(2), El(1)])")
c("L:sort-own-right", :pass, NO * "Base.isless(a::No, b::No)::Bool = a.x < b.x\n" * G * "g(v::Vector{No})::Vector{No} = sort(v)", "g([No(2), No(1)])")
c("L:sort-stated", :pass, G * "g(v::Vector{T})::Vector{T} where {T <: Comparable} = sort(v)", "g([2, 1])")
c("L:sort-closed", :pass, G * "g(v::Vector{Int})::Vector{Int} = sort(v)", "g([2, 1])")
c("L:clamp", :any, G * "g(x::T)::T where {T} = clamp(x, x, x)", "g(1)")
c("L:count-iszero", :any, G * "g(v::Vector{T})::Int where {T} = count(iszero, v)", "g([1])")
c("L:copyto", :any, G * "g(v::Vector{T})::Vector{T} where {T} = copyto!(v, [1, 2])", "g([1, 2])")
c("L:vector-of", :any, G * "g(x::T)::Vector{T} where {T} = Vector{T}([1, 2])", "g(1)")
c("L:partialsort", :any, G * "g(v::Vector{T})::T where {T} = partialsort!(v, 2)", "g([1, 2])")
c("L:none", :pass, G * "g(v::Vector{T})::Int where {T} = length(copy(v)) + size(v, 1)", "g([2, 1])")
c("L:assumed", :any, G * "g(v::Vector{T})::Vector{T} where {T} = @assume sort(v)::Vector{T}", "g([2, 1])")
# --- A: `@assume` hands code on, returns a function, raises always, sits in a generated function (658)
PL = "two(f, x) = f(x)\nth(x) = throw(ArgumentError(\"a\"))\nmk(x) = y -> \"a\"\nmkv(x) = [y -> y]\n"
as(n, w, s, calls...) = c("A:$n", w, G * s, calls...; plain = PL)
as("given-open", :refuse, "g(x::T)::Int where {T} = @assume P.two(y -> \"a\" + 1, x)::Int", "g(1)")
as("given-method", :refuse, "p(x::Int)::Int = x\ng(x::T)::Int where {T} = @assume P.two(p, x)::Int", "g(\"a\")")
as("given-right", :pass, "g(x::T)::T where {T} = @assume P.two(y -> y, x)::T", "g(1)")
as("callable", :any, "g(x::Int)::Int = (@assume P.mk(x)::Callable{Tuple{Int}, Int})(x)", "g(1)")
as("callable-right", :pass, "g(x::Int)::String = (@assume P.mk(x)::Callable{Tuple{Int}, String})(x)", "g(1)")
as("callable-in-vector", :refuse, "g(x::Int)::Int = (@assume P.mkv(x)::Vector{Callable{Tuple{Int}, Int}})[1](x)")
as("raises-open", :refuse, "g(x::T)::Int where {T} = @assume P.th(x)::Int")
as("raises-conc", :refuse, "g(x::Int)::Int = @assume P.th(x)::Int")
as("generated", :refuse, "@generated function g(x::T)::Int where {T}\n:(@assume P.two(identity, x)::Int)\nend")
# --- R: what code given to Julia's functions answers counts as the module's (655)
for (n, call, R, bad, ok, v) in [("filter", "filter(P, v)", "Vector{T}", "1", "true", "[1]"), ("any", "any(P, v)", "Bool", "1", "true", "[1]"), ("count", "count(P, v)", "Int", "\"a\"", "true", "[1]"),
                              ("sum", "sum(P, v)", "Int", "\"a\"", "1", "[1, 2]"), ("mapreduce", "mapreduce(P, +, v)", "Int", "\"a\"", "1", "[1, 2]"), ("sortby", "sort(v; by = P)", "Vector{T}", "nothing", "1", "[1, 2]"),
                              ("map", "map(P, v)", "Vector{Int}", "\"a\"", "1", "[1]"), ("broadcast", "P.(v)", "Vector{Int}", "\"a\"", "1", "[1]"), ("findall", "findall(P, v)", "Vector{Int}", "1", "true", "[1]"), ("get", "get(P2, Dict{Int, Int}(), 1)", "Int", "\"a\"", "1", "[1]"),
                              ("ntuple", "ntuple(P3, 2)", "Tuple{Int, Int}", "\"a\"", "1", "[1]")]
    s(b) = replace(call, "P3" => "i -> $b", "P2" => "() -> $b", "P.(" => "(x -> $b).(", "P" => "x -> $b")
    c("R:$n", :refuse, G * "g(v::Vector{T})::$R where {T} = $(s(bad))", "g($v)")
    c("R:$n-right", :pass, G * "g(v::Vector{T})::$R where {T} = $(s(ok))", "g($v)")
    r = replace(R, "T}" => "Int}")
    c("R:$n-conc", :refuse, G * "g(v::Vector{Int})::$r = $(s("(length(v) > 0 ? $bad : $ok)"))", "g($v)")
    c("R:$n-conc-right", :pass, G * "g(v::Vector{Int})::$r = $(s("(length(v) > 0 ? $ok : $ok)"))", "g($v)")
end
c("R:union-map", :pass, G * "g(v::Vector{Int})::Vector{Union{Nothing, Int}} = map(x -> x > 1 ? x : nothing, v)", "g([1, 2])")
c("R:union-sortby", :pass, G * "g(v::Vector{Int})::Vector{Int} = sort(v; by = x -> x > 1 ? x : 0.5)", "g([1, 2])")
c("R:accumulate!", :pass, G * "g(v::Vector{T})::Vector{T} where {T} = accumulate!((x, y) -> x, v, v)", "g([1, 2])")
# --- D: a result declared by a trait or by `Self` is held to it, whatever the session checked before (659: run with FRESH=1 and without)
VB = "@implement Vb Int64 begin end\n@implement Vb String begin end\nexport Vb, vb\n"
c("D:self", :refuse, "@trait Vb begin\nvb(x::Self)::Self = 1\nend\n$VB", "vb(\"a\") isa String || nosuch()")
c("D:self-right", :pass, "@trait Vb begin\nvb(x::Self)::Self = x\nend\n$VB", "vb(\"a\")")
c("D:trait", :refuse, "@trait Vb begin\nvb(x::Vb)::Vb = nothing\nend\n$VB", "vb(\"a\")")
c("D:trait-right", :pass, "@trait Vb begin\nvb(x::Vb)::Vb = x\nend\n$VB", "vb(\"a\")")
c("D:entry", :refuse, "@trait Vb begin\nvc(x::Vb)::Int = 1\nend\n@implement Vb Int64 begin end\nexport Vb, vc\n" * G * "g(x::Int)::Vb = nothing", "g(1)")
c("D:entry-right", :pass, "@trait Vb begin\nvc(x::Vb)::Int = 1\nend\n@implement Vb Int64 begin end\nexport Vb, vc\n" * G * "g(x::Int)::Vb = x", "g(1)")
c("L:sort-own-param-right", :pass, "struct El{T}\nx::T\nend\nexport El\nfunction Base.isless(a::El{T}, b::El{T})::Bool where {T <: Comparable}\nreturn isless(a.x, b.x)\nend\n" * G * "g(v::Vector{El{T}})::Vector{El{T}} where {T <: Comparable} = sort(v)", "g([El(2), El(1)])")
c("L:sort-through-dep", :refuse, NO * G * "g(v::Vector{No})::Vector{No} = so(v)", "g([No(2), No(1)])"; dep = "export so\nso(v::Vector{T})::Vector{T} where {T} = sort(v)")
c("L:sort-through-dep-right", :pass, NO * "Base.isless(a::No, b::No)::Bool = a.x < b.x\n" * G * "g(v::Vector{No})::Vector{No} = so(v)", "g([No(2), No(1)])"; dep = "export so\nso(v::Vector{T})::Vector{T} where {T} = sort(v)")
c("L:sort-through-own", :refuse, NO * "so(v::Vector{T})::Vector{T} where {T} = sort(v)\n" * G * "g(v::Vector{No})::Vector{No} = so(v)", "g([No(2), No(1)])")
c("L:sort-through-own-exported", :refuse, NO * "export so\nso(v::Vector{T})::Vector{T} where {T} = sort(v)\n" * G * "g(v::Vector{No})::Vector{No} = so(v)", "g([No(2), No(1)])")
c("T:failed-op", :refuse, G * "g(x::T)::Int where {T <: Vb} = vb(x)", "g(1)"; dep = "export Vb, vb\n@trait Vb begin\nvb(x::Vb)::Int = nosuch(x)\nend\n@implement Vb Int64 begin end", mode = "@warn_not_fully_typed")
c("T:failed-op2", :refuse, G * "g(x::T)::Int where {T <: Vb} = vb(x)", "g(1)"; dep = "export Vb, vb, bad\n@trait Vb begin\nvb(x::Vb)::Int = 1\nend\n@implement Vb Int64 begin end\nbad(x::T)::T where {T} = nosuch(x)", mode = "@warn_not_fully_typed")
# (`sum` and `foldl` of no element raise)
# --- O: right programs at the module's own types: a missing method on a path that a run need not take is no fault (656, at concrete types; n232's `type-dict`)
OP = "struct El{T}\nx::T\nend\nexport El\nBase.isless(a::El, b::El)::Bool = true\nfunction Base.:(+)(a::El{T}, b::El{T})::El{T} where {T}\nreturn a\nend\n" * G
OC = "struct No\nx::Int\nend\nexport No\nBase.isless(a::No, b::No)::Bool = a.x < b.x\nBase.:(+)(a::No, b::No)::No = No(a.x + b.x)\nBase.zero(::Type{No})::No = No(0)\n" * G
for (n, b, r) in [("sort", "sort(v)", "V"), ("sort!", "sort!(v)", "V"), ("sortrev", "sort(v; rev = true)", "V"), ("sortperm", "sortperm(v)", "Vector{Int}"), ("issorted", "issorted(v)", "Bool"),
                  ("maximum", "maximum(v)", "E"), ("findmax", "findmax(v)[2]", "Int"), ("argmin", "argmin(v)", "Int"), ("sum", "sum(v)", "E"), ("foldl", "foldl(+, v)", "E"), ("unique", "unique(v)", "V"),
                  ("reverse", "reverse(v)", "V"), ("copy", "copy(v)", "V"), ("vcat", "vcat(v, v)", "V"), ("push!", "push!(v, v[1])", "V"), ("append!", "append!(v, v)", "V"), ("collect", "collect(v)", "V"),
                  ("filter", "filter(x -> x < v[1], v)", "V"), ("set", "length(Set(v))", "Int"), ("dict", "length(Dict(1 => v[1]))", "Int"), ("dictkey", "Dict(v[1] => 1)[v[1]]", "Int"),
                  ("dictcopy", "length(copy(Dict(1 => v[1])))", "Int"), ("dictmerge", "length(merge(Dict(1 => v[1]), Dict(2 => v[1])))", "Int"), ("getd", "get(Dict(1 => v[1]), 1, v[1])", "E"),
                  ("in", "v[1] in v", "Bool"), ("eq", "isequal(v, v)", "Bool"), ("clamp", "clamp(v[1], v[1], v[1])", "E"), ("string", "string(v[1])", "String"), ("zip", "length(collect(zip(v, v)))", "Int")]
    f(E) = replace(r, r"\bV\b" => "Vector{$E}", r"\bE\b" => E)
    c("O:par-$n", n in ("sum", "foldl") ? :any : :pass, OP * "function g(v::Vector{El{T}})::$(f("El{T}")) where {T}\nreturn $b\nend", "g([El(1), El(1)])")
    c("O:own-$n", :pass, OC * "g(v::Vector{No})::$(f("No")) = $b", "g([No(1), No(2)])")
end
# (and through another package's function of any type)
for (n, b) in [("dict", "length(Dict(1 => v[1]))"), ("set", "length(Set(v))"), ("copy", "length(copy(v))"), ("sortperm", "length(sortperm(v))"), ("issorted", "issorted(v) ? 1 : 2"), ("string", "length(string(v[1]))"), ("in", "any(y -> isequal(y, v[1]), v) ? 1 : 2"), ("vcat", "length(vcat(v, v))")]
    c("O:dep-$n", :pass, OC * "g(v::Vector{No})::Int = du(v)", "g([No(1), No(2)])"; dep = "export du\nfunction du(v::Vector{T})::Int where {T}\nreturn $b\nend")
end
