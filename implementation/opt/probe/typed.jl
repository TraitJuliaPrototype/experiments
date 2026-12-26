# Does the fully typed check know what a test of an `Option` says, and does it refuse what may be missing?   julia typed.jl
using TraitWorld
const FILE = get(ENV, "OPTIONS", "Options.jl")
one(s) = first(replace(s, r"\s*\n\s*" => " | "), 6000)
try include(FILE) catch e; println("the module itself: ", replace(one(sprint(showerror, e isa LoadError ? e.error : e)), " | " => "\n    ")); exit() end; using .Options
step(f, name) = (r = try string("PASSES  ", one(sprint(show, MIME"text/plain"(), f(); context = :limit => true))) catch e; "REFUSED " * one(sprint(showerror, e isa LoadError ? e.error : e)) end; println("STEP\t", name, "\t", r); flush(stdout))
step("Equatable where T is") do; @eval Options using TraitWorld; @eval Options (@implement Base.Equatable Option{T} where {T <: Base.Equatable}); @eval (Option{Float64} <: Base.Equatable, Option{Vector{Int}} <: Base.Equatable) end
step("Comparable where T is") do; @eval Options (@implement Base.Comparable Option{T} where {T <: Base.Comparable}); @eval (Option{Float64} <: Base.Comparable, Option{Complex{Int}} <: Base.Comparable) end
step("isequal, isless at the members") do; (Option(1.0) == Option(2.0), isless(Option(1.0), Option{Float64}(missing))) end
const HEAD = "using TraitWorld, ..Options\n@enforce_fully_typed @trait_module\n"
tm(name, body) = Core.eval(Main, Meta.parse("module $name\n$HEAD$body\nend"))
for (name, body, run) in (
    ("Test", "export total\nfunction total(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  ismissing(x) || (s += x[])\n end\n return s\nend", M -> M.total(Option{Float64}[1, missing, 2])),
    ("NoTest", "export total2\nfunction total2(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  s += x[]\n end\n return s\nend", M -> M.total2(Option{Float64}[1, 2])),
    ("Default", "export total3\nfunction total3(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  s += coalesce(x, 0.0)\n end\n return s\nend", M -> M.total3(Option{Float64}[1, missing, 2])),
    ("Forgot", "export total4\nfunction total4(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  s += x\n end\n return s\nend", M -> nothing),
    ("ForgotTested", "export total5\nfunction total5(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  ismissing(x) || (s += x)\n end\n return s\nend", M -> nothing),
    ("Less", "export over\nover(x::Option{Float64})::Bool = x > 1.0", M -> nothing),
    ("Less2", "export both\nboth(x::Option{Float64}, y::Option{Float64})::Bool = x < y", M -> nothing),
    ("Values", "export values2\nfunction values2(v::Vector{Option{T}})::Vector{T} where {T}\n out = T[]\n for x in v\n  ismissing(x) || push!(out, x[])\n end\n return out\nend", M -> M.values2(Option{String}["a", missing])),
    ("Skip", "export values3\n(values3(v::Vector{Option{T}})::Vector{T}) where {T} = collect(skipmissing(v))", M -> M.values3(Option{String}["a", missing])),
    ("OrElse", "export orelse\n(orelse(v::Vector{Option{T}}, d::T)::Vector{T}) where {T} = T[coalesce(x, d) for x in v]", M -> M.orelse(Option{Int}[1, missing], 0)),
    ("Order", "export largest\nfunction largest(v::Vector{T})::T where {T <: Base.Comparable}\n b = v[1]\n for x in v\n  isless(b, x) && (b = x)\n end\n return b\nend", M -> M.largest(Option{Float64}[1, missing, 3])),
    ("Case1118", "export twice\n(twice(v::Vector{T})::Vector{T}) where {T} = (w = [v[1]]; push!(w, v[2]); w)", M -> M.twice(Option{Float64}[1, missing])),
    ("Make", "export gaps\nfunction gaps(v::Vector{T}, keep::Vector{Bool})::Vector{Option{T}} where {T}\n out = Option{T}[]\n for i in eachindex(v)\n  push!(out, keep[i] ? Option{T}(v[i]) : Option{T}(missing))\n end\n return out\nend", M -> M.gaps([1.0, 2.0], [true, false])),
    ("Map", "export logs\nlogs(v::Vector{Option{Float64}})::Vector{Option{Float64}} = Option{Float64}[map(x -> 2.0 * x, x) for x in v]", M -> M.logs(Option{Float64}[1, missing])),
    ("Same", "export sameas\nsameas(x::Option{String}, y::String)::Bool = x == y", M -> M.sameas(Option("a"), "a")),
    ("Identity", "export gone\ngone(x::Option{String})::Bool = x === missing", M -> M.gone(Option{String}(missing))),
    )
    step(() -> (M = tm(name, body); Base.invokelatest(run, M)), "$name: " * replace(split(body, '\n', limit = 2)[2], "\n" => ";"))
end
# generic code (`T` open), by the module's own functions, whose results are declared, and by the field
if FILE != "Options.jl"
for (name, body, run) in (
    ("OwnValue", "export w1\n(w1(v::Vector{Option{T}})::Vector{T}) where {T} = (out = T[]; for x in v; Options.isthere(x) && push!(out, Options.value(x)); end; out)", M -> M.w1(Option{String}["a", missing])),
    ("Narrowed", "export w2\n(w2(v::Vector{Option{T}})::Vector{T}) where {T} = (out = T[]; for x in v; y = x.held; y === missing || push!(out, y); end; out)", M -> M.w2(Option{String}["a", missing])),
    ("OwnOr", "export w3\n(w3(v::Vector{Option{T}}, d::T)::Vector{T}) where {T} = (out = T[]; for x in v; push!(out, Options.valueor(x, d)); end; out)", M -> M.w3(Option{Int}[1, missing], 0)),
    ("OwnMake", "export w4\n(w4(v::Vector{T}, keep::Vector{Bool})::Vector{Option{T}}) where {T} = (out = Option{T}[]; for i in eachindex(v); push!(out, keep[i] ? Option(v[i]) : Options.empty(Option{T})); end; out)", M -> M.w4([1.0, 2.0], [true, false])),
    ("PushMissing", "export w5\n(w5(v::Vector{T})::Vector{Option{T}}) where {T} = (out = Option{T}[]; for x in v; push!(out, x); push!(out, missing); end; out)", M -> M.w5([1.0, 2.0])),
    ("KnownPush", "export w6\nw6(v::Vector{Float64})::Vector{Option{Float64}} = (out = Option{Float64}[]; for x in v; push!(out, x); push!(out, missing); end; out)", M -> M.w6([1.0, 2.0])),
    ("KnownMask", "export w7\nw7(v::Vector{Option{Float64}})::Vector{Bool} = [coalesce(x, 0.0) > 1.0 for x in v]", M -> M.w7(Option{Float64}[1, missing, 2])),
    ("KnownBroadcast", "export w8\nw8(v::Vector{Option{Float64}})::Vector{Float64} = coalesce.(v, 0.0)", M -> M.w8(Option{Float64}[1, missing, 2])),
    ("KnownSkip", "export w9\nw9(v::Vector{Option{Float64}})::Float64 = sum(skipmissing(v))", M -> M.w9(Option{Float64}[1, missing, 2])),
    ("CallableMap", "export mapvalue\n(mapvalue(f::Callable{Tuple{T},S}, x::Option{T})::Option{S}) where {T,S} = Options.isthere(x) ? Option{S}(f(Options.value(x))) : Options.empty(Option{S})", M -> (M.mapvalue(log, Option(1.0)), M.mapvalue(x -> x > 1, Option{Float64}(missing)))),
    )
    step(() -> (M = tm(name, body); Base.invokelatest(run, M)), "$name: " * replace(split(body, '\n', limit = 2)[2], "\n" => ";"))
end
end
# the case of finding 1118 in a caller: the union is refused, the option is taken and runs
step(() -> tm("CallerU", "using ..Case1118\nexport c1\nc1(v::Vector{Union{Missing,Float64}})::Int = length(twice(v))"), "a caller at Vector{Union{Missing,Float64}}")
step(() -> (M = tm("CallerO", "using ..Case1118\nexport c2\nc2(v::Vector{Option{Float64}})::Int = length(twice(v))"); Base.invokelatest(M.c2, Option{Float64}[1, missing])), "a caller at Vector{Option{Float64}}")
