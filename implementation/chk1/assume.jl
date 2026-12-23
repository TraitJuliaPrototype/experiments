# `@assume` (E-959): the twelve shims of ../shim as fully typed modules whose bodies assume Base's call; what stays refused; the lying shim; a member
# Base has no method for; the lists.     one.sh assume.jl <label>
include("../arch2/controls-row.jl")
const TW = TraitWorld
closed(sig) = (r = Base.invokelatest(TW.fully_typed_by_type, sig); (length(r.sites), length(r.nomethods) + length(r.nomethods_reported)))
faults(M) = (rr = Base.invokelatest(() -> check_bounds(M)); bad = [v for v in rr.verdicts if v.verdict !== :pass];
    foreach(f -> println("\t\t", f.kind, "\t", one(f.what, 260)), first(unique(f -> string(f.what), vcat([v.faults for v in bad]...)), 3)); (isempty(bad) ? "PASS" : "refused", rr))
SH = [
 ("step_", "r::AbstractRange{T}", "T", "{T}", "@assume(Base.step(r)::T)", ["UnitRange{Int}", "StepRangeLen{Float64,Base.TwicePrecision{Float64},Base.TwicePrecision{Float64},Int}"]),
 ("stepc", "r::AbstractRange{T}", "T", "{T}", "@assume(Base.convert(T, @assume(Base.step(r)::Any))::T)", ["UnitRange{Int}"]),
 ("collect_", "r::AbstractVector{T}", "Vector{T}", "{T}", "@assume(Base.collect(r)::Vector{T})", ["Vector{Float64}", "UnitRange{Int}"]),
 ("fst", "p::Pair{K, V}", "K", "{K, V}", "p[1]", ["Pair{Int,String}"]),
 ("snd", "p::Tuple{K, V}", "V", "{K, V}", "p[2]", ["Tuple{Int,String}"]),
 ("rev", "v::Vector{T}", "Vector{T}", "{T}", "@assume(Base.reverse(v)::Vector{T})", ["Vector{Float64}", "Vector{String}"]),
 ("uniq", "v::Vector{T}", "Vector{T}", "{T}", "@assume(Base.unique(v)::Vector{T})", ["Vector{Float64}", "Vector{String}"]),
 ("addto!", "d::Dict{K, V}, k::K, x::V", "Dict{K, V}", "{K, V}", "@assume(Base.setindex!(d, x, k)::Dict{K, V})", ["Dict{String,Int},String,Int"]),
 ("total", "v::Vector{F}", "F", "{F <: FloatLike}", "@assume(Base.sum(v)::F)", ["Vector{Float64}"]),
 ("plus", "a::Vector{F}, b::Vector{F}", "Vector{F}", "{F <: FloatLike}", "@assume((a .+ b)::Vector{F})", ["Vector{Float64},Vector{Float64}"]),
 ("mapv", "f::Dynamic{Callable{Tuple{T}, S}}, v::Vector{T}", "Vector{S}", "{T, S}", "S[f(x) for x in v]", []),
 ("words", "s::String", "Vector{String}", "", "Base.String[Base.String(w) for w in @assume(Base.split(s)::Vector{SubString{String}})]", ["String"]),
]
argn(a) = join([strip(split(x, "::")[1]) for x in split(replace(a, r"\{[^{}]*(\{[^{}]*\}[^{}]*)*\}" => ""), ", ")], ", ")
# (an abstract type of Base is no trait: the owner of a function of one declares it, so that other packages' methods are held to it)
for (k, (n, a, r, wh, body, members)) in enumerate(SH)
    S = "As$k"; U = "Ua$k"; w = wh == "" ? "" : " where $wh"
    try quiet(() -> include_string(Main, "module $S\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport $n\n$(startswith(a, "r::") ? "@declare $n($a)::$r$w\n" : "")function $n($a)::$r$w\nreturn $body\nend\nend")) catch e; println("$n\tdoes not load: ", one(sprint(showerror, e), 260)); continue; end
    own, rr = faults(getglobal(Main, Symbol(S)))
    quiet(() -> include_string(Main, "module $U\nusing TraitWorld\nusing ..$S\n@warn_not_fully_typed @trait_module\nexport u, c\nfunction u($a)$w\nreturn $n($(argn(a)))\nend\nend"))
    use, _ = faults(getglobal(Main, Symbol(U)))
    blt = join([string(closed(Core.eval(Main, Meta.parse("Tuple{typeof($U.u),$m}")))) for m in members], " ")
    println(n, "\tshim ", own, "\tcaller at open types ", use, "\tat members (dispatch, no method) ", blt)
    println("\t", replace(sprint(show, MIME"text/plain"(), rr), "\n" => "\n\t"))
end
quiet(() -> include_string(Main, "module Uc\nusing TraitWorld\nusing ..As9, ..As8, ..As12, ..As10, ..As1\n@warn_not_fully_typed @trait_module\nexport c\nfunction c(v::Vector{Float64}, d::Dict{String, Int}, r::UnitRange{Int})\nd2 = addto!(d, words(\"a b\")[1], step_(r))\nreturn total(plus(v, v)) + length(d2)\nend\nend"))
println("caller at concrete types: ", faults(Main.Uc)[1]); println(sprint(show, MIME"text/plain"(), check_bounds(Main.Uc)))
println("=== assumptions(Uc)"); foreach(println, Base.invokelatest(assumptions, Main.Uc))
println("=== check_assumptions(Uc)"); show(stdout, MIME"text/plain"(), Base.invokelatest(check_assumptions, Main.Uc; at = Dict(Main.As8.addto! => [Tuple{Dict{String,Int},String,Int}])))
println("\n=== rows")
P = "module Pl\nexport h, two, of, bad\nh(x) = x\ntwo(f, x) = f(x)\nof(x::Int) = 1\nof(x::String) = 2\nbad(x) = error()\nend"
quiet(() -> include_string(Main, P)); U = "using ..Pl\n"
rows(v, kind, src) = (row(kind, v, src); M = Main.eval(Symbol("Ctl", Main.N[])); nothing)
ok(v, s) = row("ok", v, s); no(v, s) = row("no", v, s)
ok("another package's function, open", U * "g(x::K)::K where {K} = @assume h(x)::K")
ok("the same, concrete", U * "g(x::Int)::Int = @assume h(x)::Int")
ok("a keyword call", "g(v::Vector{F})::Vector{F} where {F <: FloatLike} = @assume sort(v; rev = true)::Vector{F}")
ok("a result that is a trait", "g(v::Vector{K})::Int where {K} = Int(@assume Base.length(v)::IntegerLike)")
ok("a function given that is read", "p(x::K)::Bool where {K} = x === nothing\ng(v::Vector{K})::Vector{Bool} where {K} = @assume map(p, v)::Vector{Bool}")
no("a plain assertion", U * "g(x::K)::K where {K} = h(x)::K")
no("the call used at another type", U * "g(x::K)::String where {K} = @assume h(x)::K")
no("an argument at fault", U * "g(x::K)::K where {K} = @assume h(nosuch(x))::K")
no("an argument of no known type", U * "g(v::Vector{Any})::Int = @assume of(v[1])::Int")
no("the same beside an open one", U * "g(v::Vector{Any}, x::K)::Int where {K} = @assume two(x, v[1])::Int")
no("a function given that raises", "p(x::K)::Bool where {K} = nosuch(x)\ng(v::Vector{K})::Vector{Bool} where {K} = @assume map(p, v)::Vector{Bool}")
no("a closure given that raises", "g(v::Vector{K})::Vector{Bool} where {K} = @assume map(x -> nosuch(x), v)::Vector{Bool}")
no("a function given to a plain package's", U * "p(x::K)::Bool where {K} = nosuch(x)\ng(x::K)::Bool where {K} = @assume two(p, x)::Bool")
no("the same, concrete", U * "p(x::Int)::Bool = nosuch(x)\ng(x::Int)::Bool = @assume two(p, x)::Bool")
no("the module's own function", "o(x) = x\ng(x::K)::K where {K} = @assume o(x)::K")
no("a function that is a value", "g(f::G, x::K)::K where {G, K} = @assume f(x)::K")
no("no method at any type", "g(x::K)::K where {K} = @assume Base.sum(x, x, x, x, x)::K")
no("another type than the one it returns", "g(x::K)::Int where {K} = @assume objectid(x)::Int")
println("=== not needed"); println(try include_string(Main, "module Idle\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport g\ng(x::Float64)::Float64 = @assume sin(x)::Float64\nend"); sprint(show, MIME"text/plain"(), Base.invokelatest(check_bounds, Main.Idle)) catch e; sprint(showerror, e) end)
println("=== the lying shim")
quiet(() -> include_string(Main, "module Lie\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport m\nfunction m(v::Vector{T})::Vector{T} where {T}\nreturn @assume Base.fill(1, 2)::Vector{T}\nend\nend\nmodule UseLie\nusing TraitWorld\nusing ..Lie\n@warn_not_fully_typed @trait_module\nexport u\nfunction u(v::Vector{T})::Vector{T} where {T}\nreturn m(v)\nend\nend"))
println("its check ", faults(Main.Lie)[1], ", its caller's ", faults(Main.UseLie)[1]); println(try string("WRONG VALUE ", typeof(Base.invokelatest(Main.UseLie.u, ["a"]))) catch e; sprint(showerror, e) end)
println("at Int: ", Base.invokelatest(Main.UseLie.u, [1])); show(stdout, MIME"text/plain"(), Base.invokelatest(check_assumptions, Main.Lie; at = Dict(Main.Lie.m => [Tuple{Vector{String}}, Tuple{Vector{Int}}])))
println("\n=== a member Base has no method for")
include_string(Main, "struct NoStep <: AbstractRange{Int} end\nBase.length(::NoStep) = 3\nBase.first(::NoStep) = 1\nBase.getindex(::NoStep, i::Int) = i")
show(stdout, MIME"text/plain"(), Base.invokelatest(check_assumptions, Main.As1; at = Dict(Main.As1.step_ => [Tuple{NoStep}, Tuple{UnitRange{Int}}])))
println()
println("=== under a surface")
sf(n, w, s) = println(w, "\t", try quiet(() -> include_string(Main, "module $n\nusing TraitWorld\n@enforce_fully_typed @trait_module surface = TraitBase\nexport g\n$s\nend")); "ok" catch e; e isa LoadError && (e = e.error); one(sprint(showerror, e), 260) end)
sf("Sf1", "the assumed function outside it: ok", "function g(v::Vector{T})::Vector{T} where {T}\nreturn @assume Base.unique(v)::Vector{T}\nend")
sf("Sf2", "an argument's function outside it: refused", "function g(v::Vector{T})::Vector{T} where {T}\nreturn @assume Base.unique(Base.reverse(v))::Vector{T}\nend")
sf("Sf3", "the same function called beside the assumption: refused", "import Base: unique\nfunction g(v::Vector{T})::Vector{T} where {T}\nw = @assume unique(v)::Vector{T}\nreturn unique(w)\nend")
sf("Sf4", "a plain assertion: refused", "function g(v::Vector{T})::Vector{T} where {T}\nreturn Base.unique(v)::Vector{T}\nend")
