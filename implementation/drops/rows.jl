# rows.jl: a method dropped at a call, then brought back by a membership: one row for each way the drop is decided or narrowed. Read by gates n311 to n313.
#   what; the methods of `f` (one more, `f(xs...) = 0`, answers where none applies); the types of the call; the memberships in force when the caller is compiled;
#   those that come later, in order; the call's arguments; the answers after each of the later ones (`nothing`: the arguments are not of the call's types yet).
# A caller is `c(h::H) = f(h.x1, ...)`, `H`'s fields at the call's types. The memberships of UNRELATED name types that no row's method takes.
const DECLS = """
abstract type AP{T} end
struct D1 end; struct D2 end; struct D3 end; struct N1 end
struct Ph{T} <: AP{T} end; struct Qh{A,B} <: AP{Vector{A}} end
@trait X; @trait Y; @trait Z
const V = Vector
"""
const UNRELATED = ["X N1", "Y N1", "X Set{Int}"]
# (a membership of `Y` has every caller at `X` of a method at `AP{<:Y}` asked again by its walk, whatever the lookup recorded)
unrelated(r) = r[1] == "a supertype with a bound" ? UNRELATED[1:2:3] : UNRELATED
const ROWS = [
  ("a type",                        "f(x::D1) = 1", ["X"], [], ["X D1"], "D1()", [1]),
  ("a type, beside a union",        "f(x::Union{D1,V{D2}}) = 1; f(x::D1) = 2", ["X"], ["X D1"], ["X V{D2}"], "D2[]", [1]),
  ("a bound",                       "f(x::V{T}) where {T<:Y} = 1", ["X"], [], ["X V{D1}", "Y D1"], "D1[]", [0, 1]),
  ("a bound, the other first",      "f(x::V{T}) where {T<:Y} = 1", ["X"], [], ["Y D1", "X V{D1}"], "D1[]", [nothing, 1]),
  ("a nested bound",                "f(x::V{<:V{<:Y}}) = 1", ["X"], [], ["X V{V{D1}}", "Y D1"], "V{D1}[]", [0, 1]),
  ("a nested bound, at a type",     "f(x::V{<:AP{V{D1}}}) = 1", ["V{<:X}"], [], ["X Qh{D1,D2}"], "Qh{D1,D2}[]", [1]),
  ("a supertype",                   "f(x::AP{V{D1}}) = 1", ["X"], [], ["X Qh{D1,D2}"], "Qh{D1,D2}()", [1]),
  ("a supertype with a bound",      "f(x::AP{<:Y}) = 1", ["X"], [], ["X Ph{D1}", "Y D1"], "Ph{D1}()", [0, 1]),
  ("a union",                       "f(x::Union{Nothing,V{D1}}) = 1", ["Union{Int,X}"], [], ["X V{D1}"], "D1[]", [1]),
  ("a variable at a union",         "f(x::T) where {T<:Union{Y,D1}} = 1; f(x::T) where {T<:Y} = 2", ["X"], ["X D3", "Y D3"], ["X D1", "Y D1"], "D1()", [1, 2]),
  ("a tuple of any length",         "f(x::Tuple{D1,D2,D2}) = 1", ["Tuple{D1,Vararg{X}}"], [], ["X D2"], "(D1(), D2(), D2())", [1]),
  ("a tuple's component",           "f(x::Tuple{Int,Y}) = 1", ["Tuple{Int,X}"], ["X D1"], ["Y D1"], "(1, D1())", [1]),
  ("any number of arguments",       "f(x::D1, ys::D2...) = 1", ["D1", "X", "X"], [], ["X D2"], "D1(), D2(), D2()", [1]),
  ("an intersection in the call",   "f(x::Y) = 1; f(x::V{T}) where {T<:Z} = 2", ["All{V,X}"], ["X V{D1}"], ["Y V{D1}"], "D1[]", [1]),
  ("an intersection in the method", "f(x::All{Y,Z}) = 1", ["X"], ["X V{D1}", "Y V{D1}"], ["Z V{D1}"], "D1[]", [1]),
  ("a kind",                        "f(x::DataType) = 1", ["X"], [], ["X Type{D1}"], "D1", [1]),
  ("a type value",                  "f(x::Type{D1}) = 1", ["X"], [], ["X Type{D1}"], "D1", [1]),
  ("a type value with a bound",     "f(x::Type{<:Y}) = 1", ["X"], [], ["X Type{D1}", "Y D1"], "D1", [0, 1]),
  ("a variable shared by two",      "f(::Type{T}, x::T) where {T} = 1", ["Type{D1}", "X"], [], ["X D1"], "D1, D1()", [1]),
  ("a variable under a variable",   "f(x::V{<:T}, y::Union{Nothing,T}) where {T} = 1", ["X", "AP{<:X}"], [], ["X D1", "X V{D1}"], "D1[], Ph{D1}()", [nothing, 1]),
  ("a set through a set",           "f(x::V{D1}) = 1", ["X"], ["X Z"], ["Z V{D1}"], "D1[]", [1]),
]
# the declarations of a row in a module: the methods and the caller
decl((what, ms, ts, now, later, args, want), k) = """
f$k(xs...) = 0; $(join([replace(m, r"^f" => "f$k") for m in split(ms, "; ")], "; "))
struct H$k; $(join(["x$j::$t" for (j, t) in enumerate(ts)], "; ")); end"""
caller((what, ms, ts, _...), k, c = "c") = "$c$k(h::H$k) = f$k($(join(["h.x$j" for j in 1:length(ts)], ", ")))\n"
live(f) = (n = 0; for mi in Base.specializations(only(methods(f))); mi isa Core.MethodInstance && isdefined(mi, :cache) && mi.cache.max_world == typemax(UInt) && (n += 1); end; n > 0)
