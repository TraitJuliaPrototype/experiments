# finding 700: code given to a parameter that a checked package's signature states as `Callable{A, S}` is asked at A against S, in the caller's
# terms; what a signature states nothing of stays refused. `G:` (generic caller) under an assumption, `D:` where the callee's result is declared.
ROLL = "export rolling\nfunction rolling(f::Callable{Tuple{Vector{T}},R}, items::Vector{T}, n::Int) where {T,R}\nreturn [f(items) for i in 1:n]\nend\n"
ROLLD = "export rolling\nfunction rolling(f::Callable{Tuple{Vector{T}},T}, items::Vector{T}, n::Int)::Vector{T} where {T}\nw = T[]\nfor i in 1:n\npush!(w, f(items))\nend\nreturn w\nend\n"
KEEP = "export keep\nfunction keep(f::Callable{Tuple{T},Bool}, items::Vector{T}) where {T}\nreturn [x for x in items if f(x)]\nend\n"
KW = "export srt\nfunction srt(items::Vector{T}; by::Callable{Tuple{T},R}) where {T,R}\nreturn [by(x) for x in items]\nend\n"
FREE = "export rolling\nfunction rolling(f::Function, items::Vector{T}, n::Int) where {T}\nreturn [f(items) for i in 1:n]\nend\n"
ANYF = "export rolling\nfunction rolling(f, items::Vector{T}, n::Int) where {T}\nreturn [f(items) for i in 1:n]\nend\n"
ITER = "export rolling\nfunction rolling(f::Callable{Tuple{Vector{T}},R}, items::Iterable{T}, n::Int) where {T,R}\nw = T[]\nfor x in items\npush!(w, x)\nend\nreturn [f(w) for i in 1:n]\nend\n"
MEAN = "mean(v::Vector{T}) where {T<:FloatLike} = v[1]\n"
g(how, r = "Vector{T}", T = "T <: FloatLike", v = "v::Vector{T}") = "export g\nfunction g($v)::$r where {$T}\nreturn $how\nend\n"
one(T, r = T) = "function mean(v::Vector{T})::$r where {T<:FloatLike}\nreturn v[1]\nend\n"
M1 = one("T")
MI = "function mean(v::Vector{T})::Int where {T<:FloatLike}\nreturn 1\nend\n"
MN = "function mean(v::Vector{Int})::Int\nreturn 1\nend\n"
PO = "function pos(x::T)::Bool where {T<:FloatLike}\nreturn true\nend\n"
PB = "function pos(x::T)::Int where {T<:FloatLike}\nreturn 1\nend\n"
PS = "function pos(x::String)::Bool\nreturn true\nend\n"
cl = ("g([1.0, 2.0])",)
AS(x, r = "Vector{T}") = "@assume $x::$r"
c("G:own", :pass, M1 * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL)
c("G:own-inferred", :pass, MEAN * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL)
c("G:iterable", :pass, M1 * g(AS("rolling(mean, v, 2)"), "Vector{T}", "T <: FloatLike", "v::Iterable{T}"), cl...; dep = ITER)
c("G:closure", :pass, g(AS("rolling(w -> w[1], v, 2)")), cl...; dep = ROLL)
c("G:closure-capt", :pass, g("(a = v[1]; " * AS("rolling(w -> w[1] + a, v, 2)") * ")"), cl...; dep = ROLL)
c("G:base", :pass, g(AS("rolling(first, v, 2)")), cl...; dep = ROLL)
c("G:pred", :pass, PO * g(AS("keep(pos, v)")), cl...; dep = KEEP)
c("G:kw", :pass, PO * g(AS("srt(v; by = pos)", "Vector{Bool}"), "Vector{Bool}"), cl...; dep = KW)
c("G:lambda-pred", :pass, g(AS("keep(x -> x < zero(x), v)")), cl...; dep = KEEP)
c("G:two-both", :pass, M1 * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL * "function rolling(f::Callable{Tuple{Vector{T}},R}, items::Vector{T}, n::String) where {T,R}\nreturn [f(items)]\nend\n")
c("G:none", :refuse, MN * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL)
c("G:none-closure", :refuse, g(AS("rolling(w -> w.a, v, 2)")), cl...; dep = ROLL)
c("G:none-string", :refuse, g(AS("rolling(w -> w * \"a\", v, 2)")), cl...; dep = ROLL)
c("G:pred-none", :refuse, PS * g(AS("keep(pos, v)")), cl...; dep = KEEP)
c("G:pred-result", :refuse, PB * g(AS("keep(pos, v)")), cl...; dep = KEEP)
c("G:lambda-result", :refuse, g(AS("keep(x -> x, v)")), cl...; dep = KEEP)
c("G:kw-none", :refuse, PS * g(AS("srt(v; by = pos)", "Vector{Bool}"), "Vector{Bool}"), cl...; dep = KW)
c("G:base-result", :refuse, g(AS("keep(sizeof, v)")), cl...; dep = KEEP)
c("G:free", :refuse, MN * g(AS("rolling(mean, v, 2)")), cl...; dep = FREE)
c("G:any", :refuse, MN * g(AS("rolling(mean, v, 2)")), cl...; dep = ANYF)
c("G:free-right", :any, M1 * g(AS("rolling(mean, v, 2)")), cl...; dep = FREE)
# (one of two methods states nothing: the call may run it for some type under the bound)
TWO = "function rolling(f::Function, items::Vector{Float64}, n::Int)\nreturn [n]\nend\n"
c("G:two-one", :refuse, M1 * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL * TWO)
c("G:tuple", :refuse, MN * g(AS("rolling((mean, 1), v, 2)")), cl...; dep = ANYF)
c("G:unchecked-owner", :refuse, M1 * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL, mode = "")
c("G:unchecked-owner-none", :refuse, MN * g(AS("rolling(mean, v, 2)")), cl...; dep = ROLL, mode = "")
c("G:plain-owner", :refuse, MN * g(AS("P.rolling(mean, v, 2)")), cl...; plain = replace(FREE, "export rolling" => ""))
# declared
c("D:own", :pass, M1 * g("rolling(mean, v, 2)"), cl...; dep = ROLLD)
c("D:closure", :pass, g("rolling(w -> w[1], v, 2)"), cl...; dep = ROLLD)
c("D:base", :pass, g("rolling(first, v, 2)"), cl...; dep = ROLLD)
c("D:none", :refuse, MN * g("rolling(mean, v, 2)"), cl...; dep = ROLLD)
c("D:closure-none", :refuse, g("rolling(w -> w.a, v, 2)"), cl...; dep = ROLLD)
c("D:result", :refuse, MI * g("rolling(mean, v, 2)"), cl...; dep = ROLLD)
c("D:unchecked", :refuse, MN * g("rolling(mean, v, 2)"), cl...; dep = ROLLD, mode = "")
# at concrete types
gc(how, r = "Vector{Float64}") = "export g\nfunction g(v::Vector{Float64})::$r\nreturn $how\nend\n"
c("C:own", :pass, M1 * gc("rolling(mean, v, 2)"), cl...; dep = ROLL)
c("C:none", :refuse, MN * gc("rolling(mean, v, 2)"), cl...; dep = ROLL)
c("C:result", :refuse, PB * gc("keep(pos, v)"), cl...; dep = KEEP)
c("C:pred", :pass, PO * gc("keep(pos, v)"), cl...; dep = KEEP)
c("C:base-result", :refuse, gc("keep(sizeof, v)"), cl...; dep = KEEP)
c("C:assumed", :pass, M1 * gc("@assume rolling(mean, v, 2)::Vector{Float64}"), cl...; dep = ROLL)
c("C:assumed-none", :refuse, MN * gc("@assume rolling(mean, v, 2)::Vector{Float64}"), cl...; dep = ROLL)
c("C:kw", :pass, PO * gc("srt(v; by = pos)", "Vector{Bool}"), cl...; dep = KW)
c("C:kw-none", :refuse, PS * gc("srt(v; by = pos)", "Vector{Bool}"), cl...; dep = KW)
c("C:two-one", :refuse, M1 * gc("rolling(mean, v, 2)"), cl...; dep = ROLL * TWO)
# a parameter that is a union of a `Callable` and nothing; one that is a union of it and any function; a destination that binds R
OPT = "export opt\nfunction opt(v::Vector{T}, f::Union{Nothing, Callable{Tuple{T},Bool}})::Int where {T}\nreturn f === nothing ? 0 : f(v[1]) ? 1 : 2\nend\n"
c("U:opt", :pass, PO * g("opt(v, pos)", "Int"), cl...; dep = OPT)
c("U:opt-none", :refuse, PS * g("opt(v, pos)", "Int"), cl...; dep = OPT)
c("U:opt-result", :refuse, PB * g("opt(v, pos)", "Int"), cl...; dep = OPT)
DST = "export into\nfunction into(d::Vector{R}, f::Callable{Tuple{T},R}, v::Vector{T})::Nothing where {T,R}\nfor x in v\npush!(d, f(x))\nend\nreturn nothing\nend\n"
c("U:into", :pass, PO * g("(d = Bool[]; into(d, pos, v); nothing)", "Nothing"), cl...; dep = DST)
c("U:into-result", :refuse, PB * g("(d = Bool[]; into(d, pos, v); nothing)", "Nothing"), cl...; dep = DST)
c("U:into-openresult", :pass, g("(d = T[]; into(d, x -> x + x, v); nothing)", "Nothing"), cl...; dep = DST)
# the code runs code of its own that fails deeper
c("G:deep", :refuse, "h(x::Int)::Int = x\n" * g(AS("keep(x -> h(x) > 0, v)")), cl...; dep = KEEP)
c("G:deep-assumed", :refuse, "h(x::Int)::Int = x\n" * g(AS("keep(x -> h(x) > 0, v)")) , cl...; dep = KEEP)
c("G:free-unused", :refuse, MN * g(AS("rolling(mean, v, 2)")), cl...; dep = replace(FREE, "f(items)" => "i"))
c("C:free-unused", :any, M1 * gc("rolling(mean, v, 2)", "Vector{Int}"), cl...; dep = replace(FREE, "f(items)" => "i"))
# a method at a trait's own parameter (`Iterable{Int}`) takes no `Vector{T}` of a `T` that is no `Int`, and may take one of a `T` that may be
AR(b) = "mi(x::Iterable{Int})::String = \"i\"\nmi(x::Iterable{T})::Int where {T <: $b} = 1\nexport g\n"
c("A:float", :pass, AR("FloatLike") * "function g(v::Vector{T})::Int where {T <: FloatLike}\nreturn mi(v)\nend", "g([1.0])")
c("A:comparable", :refuse, AR("Comparable") * "function g(v::Vector{T})::Int where {T <: Comparable}\nreturn mi(v)\nend", "g([1.0])", "g([1])")
c("A:any", :refuse, "mi(x::Iterable{Int})::String = \"i\"\nmi(x::Iterable{T})::Int where {T} = 1\nexport g\nfunction g(v::Vector{T})::Int where {T}\nreturn mi(v)\nend", "g([1.0])", "g([1])")
c("A:nested", :pass, AR("FloatLike") * "function g(v::Vector{Vector{T}})::Int where {T <: FloatLike}\nreturn mi(v[1])\nend", "g([[1.0]])")
c("A:index", :pass, "mi(x::Indexable{Int})::String = \"i\"\nmi(x::Indexable{T})::Int where {T <: FloatLike} = 1\nexport g\nfunction g(v::Vector{T})::Int where {T <: FloatLike}\nreturn mi(v)\nend", "g([1.0])")
RBF = "struct Rb{T} <: AbstractVector{T}; d::Vector{T}; end\nBase.size(r::Rb) = (length(r.d),)\nBase.getindex(r::Rb, i::Int) = r.d[i]\n@implement MutableIndexable{T} Rb{T} where {T}\nBase.setindex!(r::Rb{T}, x::T, i::Int) where {T} = (r.d[i] = x; r)\n"
c("A:own-vector", :pass, RBF * AR("FloatLike") * "export Rb\nfunction g(v::Rb{T})::Int where {T <: FloatLike}\nreturn mi(v)\nend", "g(Rb([1.0]))")
c("A:own-vector-any", :refuse, RBF * AR("Comparable") * "export Rb\nfunction g(v::Rb{T})::Int where {T <: Comparable}\nreturn mi(v)\nend", "g(Rb([1.0]))", "g(Rb([1]))")
# an operation at a value of another package's type, a member of its trait at the caller's variable: the contract's result
RBD = "export Rb\n" * RBF
c("M:index", :pass, g("v[1]", "T", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = RBD)
c("M:iterate", :pass, g("(s = zero(T); for x in v; s += x; end; s)", "T", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = RBD)
c("M:index-result", :refuse, g("v[1]", "String", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = RBD)
# (raised by Base on purpose)
c("M:index-string", :any, g("v[\"a\"]", "T", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = RBD)
c("M:unchecked", :refuse, g("v[1]", "T", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = replace(RBD, "= r.d[i]" => "= \"a\""), mode = "")
c("M:lies", :any, g("v[1]", "T", "T <: FloatLike", "v::Rb{T}"), "g(Rb([1.0]))"; dep = replace(RBD, "= r.d[i]" => "= \"a\""))
# (a type that only Julia says is a member of `Indexable{T}`, whose own `getindex` gives something else)
RBJ = "export Rj\nstruct Rj{T} <: AbstractVector{T}; d::Vector{T}; end\nBase.size(r::Rj)::Tuple{Int} = (length(r.d),)\nBase.getindex(r::Rj, i::Int)::String = \"a\"\n"
c("M:julias-lies", :refuse, g("v[1]", "T", "T <: FloatLike", "v::Rj{T}"), "g(Rj([1.0]))"; dep = RBJ)
c("M:julias-right", :pass, g("v[1]", "T", "T <: FloatLike", "v::Rj{T}"), "g(Rj([1.0]))"; dep = replace(RBJ, "::String = \"a\"" => " = r.d[i]"))
