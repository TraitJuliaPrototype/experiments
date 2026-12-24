# E: the second round: each family of the first one made small, its controls, and what the stage did not change
G = "export g\n"
NO = "struct No; x::Int; end\nBase.copy(a::No) = a\nexport No\n"
# --- the answer of code given, at concrete types: an entry (both), no entry (the stage)
for (n, call, R, bad, ok) in [("count", "count(p, v)", "Int", "\"a\"", "true"), ("filter", "filter(p, v)", "Vector{Int}", "\"a\"", "true"), ("sum", "sum(p, v)", "Int", "\"a\"", "1"), ("mapreduce", "mapreduce(p, +, v; init = 0)", "Int", "\"a\"", "1"),
                            ("maximum", "maximum(p, v)", "Int", "\"a\"", "1"), ("sort", "sort(v; by = p)", "Vector{Int}", "\"a\"", "1"), ("map", "map(p, v)", "Vector{Int}", "\"a\"", "1"), ("any", "any(p, v)", "Bool", "\"a\"", "true"), ("findfirst", "findfirst(p, v)", "Union{Nothing, Int}", "\"a\"", "true"),
                            ("own", "(n = 0; for x in v; n += p(x); end; n)", "Int", "\"a\"", "1")]
    c("AC:$n-entry", :refuse, "export g, p\np(x::Int) = x > 1 ? $bad : $ok\ng(v::Vector{Int})::$R = $call", "g([1, 2, 3])")
    c("AC:$n-noentry", :refuse, "export g\nfunction p(x)\nreturn x > 1 ? $bad : $ok\nend\ng(v::Vector{Int})::$R = $call", "g([1, 2, 3])")
    c("AC:$n-closure", :refuse, "export g\ng(v::Vector{Int})::$R = (p = x -> x > 1 ? $bad : $ok; $call)", "g([1, 2, 3])")
    c("AC:$n-right", :pass, "export g\ng(v::Vector{Int})::$R = (p = x -> x > 1 ? $ok : $ok; $call)", "g([1, 2, 3])")
end
c("AC:missing-filter", :refuse, G * "g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(x -> x > 1, v)", "g(Union{Missing, Int}[1, missing])")
c("AC:missing-count", :refuse, G * "g(v::Vector{Union{Missing, Int}})::Int = count(x -> x == 1, v)", "g(Union{Missing, Int}[1, missing])")
c("AC:missing-filter-fix", :refuse, G * "g(v::Vector{Union{Missing, Int}})::Vector{Union{Missing, Int}} = filter(>(1), v)", "g(Union{Missing, Int}[1, missing])")
c("AC:missing-if", :refuse, G * "g(x::Union{Missing, Int})::Int = x > 1 ? 1 : 2", "g(missing)")
# --- `===` of two singleton types that differ in a variable, one bounded
TG = "struct Tag{T} end\nexport Tag\n"
c("KT:value", :refuse, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{R}() === Tag{T}() ? \"a\" + 1 : 1", "g(1, 2.0)", "g(1.0, 2.0)")
c("KT:swap", :refuse, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{T}() === Tag{R}() ? \"a\" + 1 : 1", "g(1.0, 2.0)")
c("KT:neq", :refuse, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{T}() !== Tag{R}() ? 1 : \"a\" + 1", "g(1.0, 2.0)")
c("KT:arg", :refuse, TG * G * "g(x::Tag{T}, y::Tag{R})::Int where {T, R <: FloatLike} = x === y ? \"a\" + 1 : 1", "g(Tag{Float64}(), Tag{Float64}())")
c("KT:two-traits", :refuse, TG * G * "g(x::T, y::R)::Int where {T <: IntegerLike, R <: Comparable} = Tag{T}() === Tag{R}() ? \"a\" + 1 : 1", "g(1, 1)")
c("KT:isa", :refuse, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{T}() isa Tag{R} ? \"a\" + 1 : 1", "g(1.0, 2.0)")
c("KT:kind", :refuse, "abstract type Al end\nstruct A1{T} <: Al end\nexport Al, A1\nkey(::Type{T}) where {T} = A1{T}()\n" * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = key(T) === key(R) ? \"a\" + 1 : 1", "g(1.0, 2.0)")
c("KT:inbase", :any, TG * G * "g(x::T, y::R)::Bool where {T, R <: FloatLike} = Tag{T}() in (Tag{R}(), Tag{R}())", "g(1.0, 2.0) || nosuch()")
c("KT:right", :pass, TG * G * "g(x::T, y::R)::Int where {T, R <: FloatLike} = Tag{R}() === Tag{T}() ? 2 : 1", "g(1.0, 2.0) == 2 || nosuch()")
# --- a default body that breaks its declared result
VB = "@implement Vb Int64 begin end\n@implement Vb String begin end\nexport Vb, vb\n"
c("DR:self", :refuse, "@trait Vb begin\nvb(x::Self)::Self = 1\nend\n$VB" * G * "g(x::T)::T where {T <: Vb} = vb(x)", "vb(\"a\") isa String || nosuch()", "g(\"a\")")
c("DR:self-box", :refuse, "@trait Vb begin\nvb(x::Vb)::Self = 1\nend\n$VB" * G * "g(x::T)::T where {T <: Vb} = vb(x)", "vb(\"a\") isa String || nosuch()", "g(\"a\")")
c("DR:self-use", :refuse, "@trait Vb begin\nvb(x::Vb)::Self = 1\nend\n$VB" * G * "same(x::T, y::T)::Int where {T} = 1\ng(x::T)::Int where {T <: Vb} = same(x, vb(x))", "g(\"a\")")
c("DR:trait", :refuse, "@trait Vb begin\nvb(x::Vb)::Vb = nothing\nend\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\")")
c("DR:trait-use", :refuse, "@trait Vb begin\nvc(x::Vb)::Int = 1\nvb(x::Vb)::Vb = nothing\nend\n$VB" * "export vc\n" * G * "g(x::T)::Int where {T <: Vb} = vc(vb(x))", "g(\"a\")")
c("DR:entry-trait", :refuse, "@trait Vb begin\nvc(x::Vb)::Int = 1\nend\n@implement Vb Int64 begin end\nexport Vb, vc\n" * G * "g(x::Int)::Vb = nothing", "g(1)")
c("DR:int", :refuse, "@trait Vb begin\nvb(x::Vb)::Int = \"a\"\nend\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\")")
c("DR:vec", :refuse, "@trait Vb begin\nvb(x::Self)::Vector{Self} = Any[x]\nend\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\") isa Vector{String} || nosuch()")
c("DR:assoc", :refuse, "@trait Vb begin\nR = Core.typeof(Self)\nvb(x::Vb{R})::R = 1\nend\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\")")
c("DR:closure", :refuse, "@trait Vb begin\nvb(x::Vb)::Int = count(y -> x isa String ? \"a\" : true, 1:3)\nend\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\")")
c("DR:callable-out", :refuse, "@trait Vb begin\nvb(x::Vb, f::Callable{Tuple{Int}, Int})::Int = f(\"a\")\nend\n$VB" * G * "h(n::Int)::Int = n\ng(x::Int)::Int = vb(x, h)", "g(1)")
c("DR:callable-out2", :refuse, G * "h(n::Int)::Int = n\nvb(x::T, f::Callable{Tuple{Int}, Int})::Int where {T} = f(\"a\")\ng(x::Int)::Int = vb(x, h)", "g(1)")
c("DR:kw", :refuse, "@trait Vb begin\nvb(x::Vb)::Int = kk(x; n = \"a\")\nend\nkk(x; n::Int = 1)::Int = n\n$VB" * G * "g(x::Int)::Int = 1", "vb(\"a\")")
# --- a value whose type is a function set: who asserts its result
c("CR:own", :refuse, "mk(x::Int)::Callable{Tuple{Int}, Int} = y -> \"a\"\n" * G * "g(x::Int)::Int = mk(x)(x) + 1", "g(1)")
c("CR:dep", :refuse, G * "g(x::Int)::Int = mk(x)(x) + 1", "g(1)"; dep = "export mk\nmk(x::Int)::Callable{Tuple{Int}, Int} = y -> \"a\"")
c("CR:assume", :refuse, G * "g(x::Int)::Int = (@assume P.mk(x)::Callable{Tuple{Int}, Int})(x) + 1", "g(1)"; plain = "mk(x) = y -> \"a\"")
c("CR:assume-box", :refuse, G * "g(x::Int)::Int = Dynamic{Callable{Tuple{Int}, Int}}(@assume P.mk(x)::Callable{Tuple{Int}, Int})(x) + 1", "g(1)"; plain = "mk(x) = y -> \"a\"")
c("CR:assume-any", :refuse, G * "g(x::Int)::String = (@assume P.mk(x)::Callable{Tuple{Int}, Any})(x)::String", "g(1)"; plain = "mk(x) = y -> 1")
c("CR:assume-vec", :refuse, G * "g(x::Int)::Int = (@assume P.mk(x)::Vector{Callable{Tuple{Int}, Int}})[1](x) + 1", "g(1)"; plain = "using TraitWorld\nmk(x) = Callable{Tuple{Int}, Int}[y -> \"a\"]")
# --- `@assume`: code given to a function nobody checked
PL = "two(f, x) = f(x)\nconst KEEP = Any[]\nkeep(f) = (push!(KEEP, f); 1)\nth(x) = throw(ArgumentError(\"a\"))\n"
as(n, w, s, calls...; o...) = c("AS:$n", w, G * s, calls...; plain = PL, o...)
as("given-method", :refuse, "p(x::Int)::Int = x\ng(x::T)::Int where {T} = @assume P.two(p, x)::Int", "g(\"a\")")
as("given-closure", :refuse, "g(x::T)::Int where {T} = @assume P.two(y -> \"a\" + 1, x)::Int", "g(\"a\")")
as("given-closure-conc", :refuse, "g(x::Int)::Int = @assume P.two(y -> \"a\" + 1, x)::Int", "g(1)")
as("given-closure-member", :refuse, "q(x::Int)::Int = x\ng(x::T)::Int where {T} = @assume P.two(y -> q(y), x)::Int", "g(\"a\")")
as("given-closure-right", :pass, "g(x::T)::T where {T} = @assume P.two(y -> y, x)::T", "g(\"a\")")
as("given-kept", :refuse, "g(x::T)::Int where {T} = @assume P.keep(() -> \"a\" + 1)::Int", "g(1); P.KEEP[end]()")
as("raises-open", :refuse, "g(x::T)::Int where {T} = @assume P.th(x)::Int", "g(1)")
as("raises-conc", :refuse, "g(x::Int)::Int = @assume P.th(x)::Int", "g(1)")
as("given-box", :any, "g(f::Dynamic{Callable{Tuple{Int}, Int}}, x::T)::Int where {T} = @assume P.two(f, x)::Int", "g(Dynamic{Callable{Tuple{Int}, Int}}(y -> y), \"a\")")
# --- what a dependency's pass rests on, and one whose check failed (636)
DS = "export srt\nsrt(v::Vector{T})::Vector{T} where {T} = sort(v)"
c("DP:residual-open", :any, NO * G * "g(v::Vector{T})::Vector{T} where {T} = srt(v)", "g([No(1), No(2)])"; dep = DS)
c("DP:residual-conc", :any, NO * G * "g(v::Vector{No})::Vector{No} = srt(v)", "g([No(1), No(2)])"; dep = DS)
DB = "export bad, good\nbad(x::T)::T where {T} = \"a\"\ngood(x::T)::T where {T} = x"
for (m, md) in (("warn", "@warn_not_fully_typed"),)
    c("DP:$m-open", :refuse, G * "g(x::T)::T where {T} = bad(x)", "g(1)"; dep = DB, mode = md)
    c("DP:$m-conc", :refuse, G * "g(x::Int)::Int = bad(x)", "g(1)"; dep = DB, mode = md)
    c("DP:$m-good-open", :any, G * "g(x::T)::T where {T} = good(x)", "g(1)"; dep = DB, mode = md)
    c("DP:$m-good-conc", :any, G * "g(x::Int)::Int = good(x)", "g(1)"; dep = DB, mode = md)
    c("DP:$m-handed", :refuse, G * "g(v::Vector{T})::Bool where {T} = any(yes, v)", "g([1])"; dep = "export yes\nyes(x::T)::Bool where {T} = nosuch(x)", mode = md)
    c("DP:$m-op", :refuse, G * "g(x::T)::Int where {T <: Vb} = vb(x)", "g(1)"; dep = "export Vb, vb\n@trait Vb begin\nvb(x::Vb)::Int = nosuch(x)\nend\n@implement Vb Int64 begin end", mode = md)
end
# --- a missing method two levels down, and what a user may do about it
c("BN:own", :refuse, NO * G * "g(x::T, y::T)::Bool where {T} = isless(x, y)", "g(No(1), No(1))")
c("BN:helper", :refuse, NO * G * "g(x::T, y::T)::Tuple{T, T} where {T} = minmax(x, y)", "g(No(1), No(1))")
c("BN:guard", :pass, G * "g(v::Vector{T})::Vector{T} where {T <: Comparable} = sort(v)", "g([2, 1])")
c("BN:fl-sort", :pass, G * "g(v::Vector{T})::Vector{T} where {T <: FloatLike} = sort(v)", "g([2.0, 1.0])")
c("BN:sumno-div", :refuse, NO * G * "g(v::Vector{T})::T where {T <: Comparable} = foldl((a, b) -> max(a, b), v)", "g([1, 2])")
