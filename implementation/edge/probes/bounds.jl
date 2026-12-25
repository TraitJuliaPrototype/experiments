# the bounds check's own lookups (src/bounds.jl, `lookup`, `validity`): kept with an edge at the signature and one per method found, and nothing for a method the lookup dropped. Can a membership that brings
# one back leave a verdict? The check of a module, the event, the check again; beside it the same module checked for the first time after the event.
#     ENGINE=on; julia --project=<TraitWorld> bounds.jl
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error)
const D = "using TraitWorld; public h; @trait Grow begin gsz(x::Grow)::Int end; @trait Oth; struct FX{P}; x::P; end; struct S3 end; gsz(w::FX) = 1; gsz(w::S3) = 1; @implement Grow FX{P} where {P}; "
verdict(M) = replace(sprint(show, MIME("text/plain"), Base.invokelatest(check_bounds, M)), r"\d+(\.\d+)? m?s" => "", r":\d+" => "", string(M) => "M", r"Main\.\w+\." => "M.")
const EV = "@implement Grow S3"
for (what, code, ev_) in [
    ("a method at a type not a member",   "o(x) = 1; o(x::S3) = \"a\"; h(x::Grow)::Int = o(x)", EV),
    ("under a vector",                    "o(x) = 1; o(x::Vector{S3}) = \"a\"; h(x::Vector{<:Grow})::Int = o(x)", EV),
    ("under a bound",                     "o(x) = 1; o(x::Vector{T}) where {T<:Oth} = \"a\"; h(x::Vector{T}) where {T<:Grow} = o(x) + 1", "@implement Oth FX{P} where {P}"),
    ("no method, then one",               "o(x::Grow) = 1; h(x::Union{S3,FX{Int}})::Int = o(x)", EV),
    ("a set of another trait",            "o(x) = 1; o(x::Oth) = \"a\"; h(x::Grow)::Int = o(x)", "@implement Oth FX{P} where {P}"),
    ("a plain method later",              "o(x) = 1; h(x::Grow)::Int = o(x)", "o(x::FX) = \"a\""),
  ]
    mk(n, xs...) = (M = Module(n); Core.eval(Main, :(const $n = $M)); for x in xs; Core.eval(M, Meta.parseall(x)); end; M)
    A = mk(gensym(:A), D, code); a = verdict(A); a = verdict(A); Core.eval(A, Meta.parseall(ev_)); b = verdict(A); B = mk(gensym(:B), D, code, ev_); c = verdict(B)
    n(s) = replace(s, r"var\"[^\"]*\"" => "M", r"##[AB]#\d+" => "M", r"\s+" => " ")
    println(n(b) == n(c) ? "PASS " : "FAIL ", rpad(what, 34), first(n(a), 150), "\n     then ", first(n(b), 200), n(b) == n(c) ? "" : "\n     new  " * first(n(c), 200))
end
