include(joinpath(ENV["ARCH2"], "controls-row.jl"))
const TW = TraitWorld
closed(sig) = (r = Base.invokelatest(TW.fully_typed_by_type, sig); (length(r.sites), length(r.nomethods) + length(r.nomethods_reported)))
verd(M) = (rr = Base.invokelatest(() -> check_bounds(M)); for v in rr.verdicts; println("  ", v.method.name, " ", v.verdict); for f in first(v.faults, 2); println("     ", f.kind, " ", one(f.what, 240)); end; end)
println("== a lying shim, warnings on"); flush(stdout)
include_string(Main, """
module Lie; using TraitWorld; export m1
@declare m1(v::Vector{T})::Vector{T} where {T}
m1(v::Vector{T}) where {T} = Base.map(x -> 1, v)
end
module Lie2; using TraitWorld; export m2
@declare m2(v::Vector{T})::Vector{T} where {T}
function m2(v::Vector{T})::Vector{T} where {T}
return Base.Any[1 for _ in v]
end
end""")
println("== a module restricted to the surface, using a declared plain shim")
include_string(Main, """
module Shim; using TraitWorld; export plus, total, step1, strs
@declare plus(a::Vector{F}, b::Vector{F})::Vector{F} where {F <: FloatLike}
plus(a::Vector{F}, b::Vector{F}) where {F <: FloatLike} = (a .+ b)::Vector{F}
@declare total(v::Vector{F})::F where {F <: FloatLike}
total(v::Vector{F}) where {F <: FloatLike} = Base.sum(v)::F
@declare step1(r::AbstractRange{T})::T where {T}
step1(r::AbstractRange{T}) where {T} = Base.convert(T, Base.step(r))::T
@declare strs(s::String)::Vector{String}
strs(s::String) = Base.String.(Base.split(s))::Vector{String}
end""")
for (i, opt) in enumerate(("@trait_module", "@trait_module surface = TraitBase"))
    try include_string(Main, """
module Use$i; using TraitWorld; using TraitWorld.TraitBase; using ..Shim
@warn_not_fully_typed $opt
export g, h, w
function g(a::Vector{F}, b::Vector{F}) where {F <: FloatLike}
return total(plus(a, b))
end
function h(r::AbstractRange{T}) where {T}
return step1(r)
end
function w(s::String)
return strs(s)
end
end"""); println("-- ", opt); verd(getglobal(Main, Symbol("Use$i"))) catch e; println(opt, " error ", one(sprint(showerror, e), 500)); end
end
println("== a member Base has no method for")
include_string(Main, "struct NoStep <: AbstractRange{Int} end\nBase.length(::NoStep) = 3\nBase.first(::NoStep) = 1\nBase.getindex(::NoStep, i::Int) = i")
println("closed at NoStep: ", closed(Tuple{typeof(Main.Use1.h), NoStep}))
println("== speed, 10^6 Float64, ms, best of 30")
let a = rand(10^6), b = rand(10^6)
    t(f, x...) = (f(x...); minimum((s = time_ns(); f(x...); (time_ns() - s) / 1e6) for _ in 1:30))
    direct(a, b) = sum(a .+ b)
    println("through the shims ", round(t(Main.Use1.g, a, b), digits = 3), "   plain Julia ", round(t(direct, a, b), digits = 3))
end
println("closed g: ", closed(Tuple{typeof(Main.Use1.g), Vector{Float64}, Vector{Float64}}), " h: ", closed(Tuple{typeof(Main.Use1.h), UnitRange{Int}}))
