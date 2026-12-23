# Can a thin shim around Base's undeclared code be a fully typed surface? Each shim in three forms:
#  P: a plain module, `@declare` on its own function, the body calls Base and asserts;  F: the same in a fully typed module;  F0: fully typed, no assertion.
# Then a fully typed module calls the shim at open types (verdict), and the call is built at members by the closed check.
include(joinpath(ENV["ARCH2"], "controls-row.jl"))
const TW = TraitWorld
closed(sig) = (r = Base.invokelatest(TW.fully_typed_by_type, sig); (length(r.sites), length(r.nomethods) + length(r.nomethods_reported)))
SH = [ # name, signature with result, where, body with assertion, body without, use's signature (args), members
 ("step_", "r::AbstractRange{T}", "T", "{T}", "Base.step(r)::T", "Base.step(r)", ["UnitRange{Int}", "StepRangeLen{Float64,Base.TwicePrecision{Float64},Base.TwicePrecision{Float64},Int}"]),
 ("stepc", "r::AbstractRange{T}", "T", "{T}", "Base.convert(T, Base.step(r))::T", "Base.convert(T, Base.step(r))", ["UnitRange{Int}", "StepRange{UInt8,Int}"]),
 ("collect_", "r::AbstractVector{T}", "Vector{T}", "{T}", "Base.collect(r)::Vector{T}", "Base.collect(r)", ["Vector{Float64}", "UnitRange{Int}"]),
 ("fst", "p::Pair{K, V}", "K", "{K, V}", "p[1]::K", "p[1]", ["Pair{Int,String}"]),
 ("snd", "p::Tuple{K, V}", "V", "{K, V}", "p[2]::V", "p[2]", ["Tuple{Int,String}"]),
 ("rev", "v::Vector{T}", "Vector{T}", "{T}", "Base.reverse(v)::Vector{T}", "Base.reverse(v)", ["Vector{Float64}", "Vector{String}"]),
 ("uniq", "v::Vector{T}", "Vector{T}", "{T}", "Base.unique(v)::Vector{T}", "Base.unique(v)", ["Vector{Float64}", "Vector{String}"]),
 ("addto!", "d::Dict{K, V}, k::K, x::V", "Dict{K, V}", "{K, V}", "Base.setindex!(d, x, k)::Dict{K, V}", "Base.setindex!(d, x, k)", ["Dict{String,Int},String,Int"]),
 ("total", "v::Vector{F}", "F", "{F <: FloatLike}", "Base.sum(v)::F", "Base.sum(v)", ["Vector{Float64}"]),
 ("plus", "a::Vector{F}, b::Vector{F}", "Vector{F}", "{F <: FloatLike}", "(a .+ b)::Vector{F}", "a .+ b", ["Vector{Float64},Vector{Float64}"]),
 ("mapv", "f::Callable{Tuple{T}, S}, v::Vector{T}", "Vector{S}", "{T, S}", "S[f(x) for x in v]::Vector{S}", "S[f(x) for x in v]", []),
 ("words", "s::String", "Vector{String}", "", "Base.String[Base.String(w) for w in Base.split(s)]::Vector{String}", "Base.String.(Base.split(s))", ["String"]),
]
argn(a) = join([strip(split(x, "::")[1]) for x in split(replace(a, r"\{[^{}]*(\{[^{}]*\}[^{}]*)*\}" => ""), ", ")], ", ")
const RES = Any[]
k = 0
for (n, a, r, wh, asserted, bare, members) in SH, form in ("P", "F", "F0")
    global k += 1; S = "Sh$k"; U = "Us$k"; w = wh == "" ? "" : " where $wh"
    head = form == "P" ? "" : "@warn_not_fully_typed @trait_module\n"
    dec = form == "P" ? "@declare $n($a)::$r$w\n" : ""
    res = form == "P" ? "" : "::$r"
    src = "module $S\nusing TraitWorld\n$(head)export $n\n$(dec)function $n($a)$res$w\nreturn $(form == "F0" ? bare : asserted)\nend\nend"
    own = "-"; use = "-"; blt = "-"
    try quiet(() -> include_string(Main, src)) catch e; println("$n\t$form\tshim does not load: ", one(sprint(showerror, e), 260)); continue; end
    if form != "P"
        rr = Base.invokelatest(() -> check_bounds(getglobal(Main, Symbol(S)))); bad = [v for v in rr.verdicts if v.verdict !== :pass]
        own = isempty(bad) ? "PASS" : "refused"; for f in first(unique(f -> string(f.what), vcat([v.faults for v in bad]...)), 2); println("\t\t\tshim ", f.kind, "\t", one(f.what, 220)); end
    end
    try quiet(() -> include_string(Main, "module $U\nusing TraitWorld\nusing ..$S\n@warn_not_fully_typed @trait_module\nexport u\nfunction u($a)$w\nreturn $n($(argn(a)))\nend\nend"))
        rr = Base.invokelatest(() -> check_bounds(getglobal(Main, Symbol(U)))); bad = [v for v in rr.verdicts if v.verdict !== :pass]
        use = isempty(bad) ? "PASS" : "refused"; for f in first(unique(f -> string(f.what), vcat([v.faults for v in bad]...)), 2); println("\t\t\tuse ", f.kind, "\t", one(f.what, 220)); end
        blt = join([(sig = Core.eval(Main, Meta.parse("Tuple{typeof($U.u),$m}")); string(closed(sig))) for m in members], " ")
    catch e; use = "error " * one(sprint(showerror, e), 200); end
    println(n, "\t", form, "\tshim's own check ", own, "\tcaller at open types ", use, "\tdispatch, no-method at members ", blt)
end
# a shim that lies: declared Vector{T}, Base gives another type; and one that raises
quiet(() -> include_string(Main, """
module Lie; using TraitWorld; export m1, m2
@declare m1(v::Vector{T})::Vector{T} where {T}
m1(v::Vector{T}) where {T} = Base.map(x -> 1, v)
@declare m2(v::Vector{T})::Vector{T} where {T}
m2(v::Vector{T}) where {T} = Base.map(x -> 1, v)::Vector{T}
end
module UseLie; using TraitWorld; using ..Lie; @warn_not_fully_typed @trait_module; export u1, u2
function u1(v::Vector{T}) where {T}
return m1(v)
end
function u2(v::Vector{T}) where {T}
return m2(v)
end
end"""))
rr = Base.invokelatest(() -> check_bounds(Main.UseLie)); println("lies: caller's verdicts ", [(v.method.name, v.verdict) for v in rr.verdicts])
for f in (:u1, :u2); println("lie ", f, " at Vector{String}: ", try typeof(Base.invokelatest(getglobal(Main.UseLie, f), ["a"])) catch e; one(sprint(showerror, e), 200) end,
   "  closed ", closed(Tuple{typeof(getglobal(Main.UseLie, f)), Vector{String}})); end
