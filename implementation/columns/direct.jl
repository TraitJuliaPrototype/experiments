# What the shipped check says of a mixed call in a checked caller: through another package's method (c1 to c4), and of Base directly (d1, d3, d4); and the method read at the call's types ("line").   one.sh direct.jl
const E = @__DIR__() * "/"
using TraitWorld
include(E * "rules.jl"); const R = Rules; const B = R.B
include_string(Main, """
module Own
using TraitWorld
@warn_not_fully_typed @trait_module
export less1, less2, least, srt, srt2, pair
function less1(v::Vector{T})::Bool where {T<:Comparable}; isless(v[1], v[2]); end
function least(v::Vector{T})::T where {T<:Comparable}; x = v[1]; for y in v; isless(y, x) && (x = y); end; x; end
function srt(v::Vector{T})::Vector{T} where {T<:Comparable}; sort(v); end
function pair(v::Vector{T})::T where {T<:Comparable}; max(v[1], v[2]); end
function add(v::Vector{T})::T where {T<:Additive}; v[1] + v[2]; end
end
module Caller
using TraitWorld, ..Own
@warn_not_fully_typed @trait_module
export c1, c2, c3, c4, d1, d3, d4
const U = Union{Int,String}
function c1(v::Vector{U})::Bool; less1(v); end
function c2(v::Vector{U})::U; least(v); end
function c3(v::Vector{U})::Vector{U}; srt(v); end
function c4(v::Vector{U})::U; pair(v); end
function d1(v::Vector{U})::Bool; isless(v[1], v[2]); end
function d3(v::Vector{U})::Vector{U}; sort(v); end
function d4(v::Vector{U})::U; max(v[1], v[2]); end
end""", "own.jl")
Base.invokelatest() do
  U = Union{Int,String}
  for f in (Own.less1, Own.least, Own.srt, Own.pair)
    m = only(methods(f)); fs = R.line_faults(m, Tuple{typeof(f),Vector{U}})
    println(f, ": line ", length(fs), " ", isempty(fs) ? "" : first(replace(string(fs[1].what), r"\s+" => " "), 200), "   fully_typed: ", first(replace(string(fully_typed(f, (Vector{U},))), r"\s+" => " "), 200))
  end
  for v in B.check_bounds(Caller).verdicts
    println(v.method.name, " ", v.verdict, " ", isempty(v.faults) ? "" : first(replace(string(v.faults[1].what), r"\s+" => " "), 200))
  end
end
Base.invokelatest() do; for f in (Caller.c1, Caller.c2, Caller.d3); println(f, " runs: ", try f(Union{Int,String}[2, "a"]) catch e; first(sprint(showerror, e), 60) end); end; end
