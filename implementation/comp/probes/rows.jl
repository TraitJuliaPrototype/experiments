module P
using TraitWorld
@warn_not_fully_typed @trait_module
struct Col; name::String; cells::Vector{String}; end
mutable struct Tab; title::String; const columns::Vector{Col}; digits::Int; end
@declare cell(x, digits::Int)::String
cell(x, digits::Int) = sprint(print, x)
cell(x::Union{Float64,Float32}, digits::Int) = string(round(x; sigdigits = digits))
f1(t::Tab, cells...) = (for i in 1:length(cells); push!(t.columns[i].cells, cell(cells[i], t.digits)); end; t)
f2(t::Tab, cells...) = (add2!(t.columns, 1, t.digits, cells...); t)
add2!(::Vector{Col}, ::Int, ::Int) = nothing
add2!(cs::Vector{Col}, i::Int, d::Int, x, rest...) = (push!(cs[i].cells, cell(x, d)); add2!(cs, i + 1, d, rest...))
f3(t::Tab, cells...) = (add3!(t.columns, 1, t.digits, cells...); t)
add3!(::Vector{Col}, ::Int, ::Int) = nothing
add3!(cs::Vector{Col}, i::Int, d::Int, x, rest...) = (add!(cs[i], cell(x, d)); add3!(cs, i + 1, d, rest...))
add!(c::Col, s::String) = push!(c.cells, s)
f4(t::Tab, cells...) = (foreach((c, x) -> push!(c.cells, cell(x, t.digits)), t.columns, cells); t)
f5(t::Tab, cells...) = (add5!(t, 1, cells); t)
add5!(::Tab, ::Int, ::Tuple{}) = nothing
add5!(t::Tab, i::Int, cells::Tuple) = (push!(t.columns[i].cells, cell(first(cells), t.digits)); add5!(t, i + 1, Base.tail(cells)))
function f6(t::Tab, cells...); for x in cells; cell(x, 1); end; t; end
f7(t::Tab, i::Int, x) = (push!(t.columns[i].cells, cell(x, t.digits)); t)
f8(t::Tab, a, b) = f7(f7(t, 1, a), 2, b)
g(t, args...) = f1(t, args...)
const T0 = Tab("t", [Col("a", String[]) for i in 1:7], 3)
const RUNS = [() -> fully_typed(f1, Tuple{Tab, Int, Float64, String, Char, Symbol, Nothing, UInt8}), () -> fully_typed(f3, Tuple{Tab, Int, Float64, String, Char, Symbol, Nothing, UInt8}),
 () -> isfullytyped(f1, Tuple{Tab, Int, Float64, String, Char, Symbol, Nothing, UInt8}), () -> isfullytyped(f3, Tuple{Tab, Int, Float64, String, Char, Symbol, Nothing, UInt8})]
end
