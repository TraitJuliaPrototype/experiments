# rows.jl: code that a caller takes without a dispatch, one row for each way it is taken; then an event that gives the call another answer. Read by gates n322 and n323.
#   what; the methods and memberships (after DECLS); the caller `c`; the value it is asked at; the answer; the event; the answer after it.
# `warm(x)` uses the value at the set, so that the split has its type for a candidate. An answer that is a string names an error.
const DECLS = """
using TraitWorld
struct FX{P}; x::P; end; struct S1 end; struct S2 end
@trait Other
@trait Grow begin gsz(x::Grow)::Int; gs2(x::Grow, y)::Int = 0; gs8(x::Grow, a, b, c, d, e, f, g)::Int = 0; gdf(x::Grow)::Int = 1 end
@trait Sub <: Grow
struct H; x::Grow; end; struct HB; x::All{Grow,Other}; end; struct HN; x::Union{Nothing,Grow}; end
const SEEN = Ref(0); @noinline seen(x) = (SEEN[] += 1; nothing)
@noinline warm(x::Grow) = (seen(x); 0)
gsz(w::S1) = 1; gsz(w::S2) = 1
"""
const MEMBERS = """
hasmethod(gsz, Tuple{FX{Int}}) || Core.eval(@__MODULE__, :(gsz(w::FX) = 0))
@implement Grow FX{P} where {P}; @implement Grow S1; @implement Grow S2; @implement Other FX{P} where {P}
"""
const ROWS = [
  ("a body inlined",                 "gsz(w::FX) = w.x",                                     "c(h::H) = gsz(h.x)",                  "H(FX(3))",  3, "gsz(w::FX{Int}) = w.x + 100", 103),
  ("a constant",                     "gsz(w::FX) = 1",                                       "c(h::H) = gsz(h.x)",                  "H(FX(3))",  1, "gsz(w::FX{Int}) = 3", 3),
  ("a constant evaluated",           "gs2(w::Union{S1,S2}, y) = 1",                          "c(h::H) = gs2(h.x, 2)",               "H(S1())",   1, "gs2(w::S1, y) = 3", 3),
  ("a call, not inlined",            "gsz(w::FX) = (seen(w); 1)",                            "c(h::H) = gsz(h.x)",                  "H(FX(3))",  1, "gsz(w::FX{Int}) = 3", 3),
  ("a call past the table",          "gs8(w::FX, a, b, c, d, e, f, g) = (seen(w); a)",       "c(h::H) = gs8(h.x, 1, 2, 3, 4, 5, 6, 7)", "H(FX(3))", 1, "gs8(w::FX{Int}, a, b, c, d, e, f, g) = 3", 3),
  ("a constant argument",            "gs2(w::FX, y) = y > 1 ? 1 : 2",                        "c(h::H) = gs2(h.x, 2)",               "H(FX(3))",  1, "gs2(w::FX, y::Int) = 3", 3),
  ("a splat",                        "gs2(w::FX, y) = 1",                                    "c(h::H) = gs2((h.x, 2)...)",          "H(FX(3))",  1, "gs2(w::FX{Int}, y) = 3", 3),
  ("a set of two",                   "gsz(w::FX) = 1",                                       "c(h::HB) = gsz(h.x)",                 "HB(FX(3))", 1, "gsz(w::FX{Int}) = 3", 3),
  ("beside nothing",                 "gsz(w::FX) = 1",                                       "c(h::HN) = (x = h.x; x === nothing ? 0 : gsz(x))", "HN(FX(3))", 1, "gsz(w::FX{Int}) = 3", 3),
  ("a wrapper",                      "gsz(w::FX) = 1",                                       "c(h::H) = gsz(compiled_for(h.x))",    "H(FX(3))",  1, "gsz(w::FX{Int}) = 3", 3),
  ("a declared property",            "struct PX{P} end; Base.getproperty(w::PX, s::Symbol) = s === :y ? 1 : getfield(w, s); using TraitWorld.BaseTraits: HasProperty; @implement HasProperty{:y,Int} PX{P} where {P}; @noinline warmp(x::HasProperty{:y,Int}) = (seen(x); 0); warmp(PX{Int}())", "c(r::Ref{HasProperty{:y,Int}}) = r[].y", "Ref{HasProperty{:y,Int}}(PX{Int}())", 1, "Base.getproperty(w::PX{Int}, s::Symbol) = s === :y ? 3 : getfield(w, s)", 3),
  ("a function by its signature",    "k(x::Real) = 1; struct HF; f::Callable{Tuple{Int},Int}; end", "c(h::HF) = h.f(3)",            "HF(k)",     1, "k(x::Int) = 3", 3),
  ("a membership, its default",      "gdf(w::Sub) = 3",                                      "c(h::H) = gdf(h.x)",                  "H(FX(3))",  1, "@implement Sub FX{Int}", 3),
  ("a membership taken back",        "gdf(w::Sub) = 3; const TAKEN = true",              "c(h::H) = gdf(h.x)",                  "H(FX(3))",  3, "delete_membership(Sub, FX{Int})", 1),
  ("a method deleted",               "gsz(w::FX) = 1; gsz(w::FX{Int}) = 3",                  "c(h::H) = gsz(h.x)",                  "H(FX(3))",  3, "Base.delete_method(which(gsz, Tuple{FX{Int}}))", 1),
  ("a method replaced",              "gsz(w::FX) = 1",                                       "c(h::H) = gsz(h.x)",                  "H(FX(3))",  1, "gsz(w::FX) = 3", 3),
  ("a tie",                          "gs2(w::FX{Int}, y) = 1",                               "c(h::H) = gs2(h.x, 2)",               "H(FX(3))",  1, "gs2(w::FX, y::Int) = 3", "MethodError"),
  ("a function the body inlines",    "inner(x) = 1; gsz(w::FX) = inner(w.x)",                "c(h::H) = gsz(h.x)",                  "H(FX(3))",  1, "inner(x::Int) = 3", 3),
  ("a function the body calls",      "@noinline inner(x) = 1; gsz(w::FX) = inner(w.x)",      "c(h::H) = gsz(h.x)",                  "H(FX(3))",  1, "inner(x::Int) = 3", 3),
  ("a loop over members",            "gsz(w::FX) = 1",                                       "c(v::Vector{Grow}) = (s = 0; for x in v; s += gsz(x); end; s)", "Grow[FX(3), S1()]", 2, "gsz(w::FX{Int}) = 3", 4),
  ("a plain type's contract",        "",                                                     "c(r::Ref{IO}) = flush(r[])",          "Ref{IO}(IOBuffer())", nothing, "Base.flush(::IOBuffer) = 3", 3),
]
warm_(val) = occursin("FX(3)", val) ? "warm(FX(3)); warm(S1())" : occursin("S1()", val) ? "warm(S1())" : ""
