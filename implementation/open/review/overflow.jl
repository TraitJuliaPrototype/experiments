# the stack overflow of a variable bounded by a union one part of which is another variable: what loops, and the smallest forms
using TraitWorld
const B = TraitWorld.Bounds
function said(n, body)
    M = try Core.eval(Main, Meta.parse("module $n\nusing TraitWorld\n@trait_module bounded = false\nexport f\n@trait X begin\n op(x::X)::Int\nend\n$body\nend")) catch e; println(n, " not loaded: ", first(sprint(showerror, e), 300)); return end
    m = only(methods(M.f))
    for cs in TraitWorld.check_signatures(m); println(n, "  sig ", cs.sig, "  vars ", [(v.name, v.kind, v.bound, v.standin) for v in cs.vars]); end
    r = check_fully_typed(M)
    for v in r.check.verdicts; v.method.name === :f || continue; println(n, "  ", v.verdict, "  ", v.sig, " -> ", v.rt, "  ", [string(x.what) for x in v.faults]); end
end
said(:A1, "function f(x::T, v::Vector{U})::Int where {U,T<:Union{Nothing,U}}; 1; end")
said(:A2, "function f(x::T, v::Vector{U})::Int where {U,T<:Union{Nothing,U}}; x === nothing ? 1 : 2; end")
said(:A3, "function f(x::T, v::Vector{U})::Int where {U<:X,T<:Union{Nothing,U}}; 1; end")
said(:A4, "function f(d::Dict{K,V}, k::K, z::D)::Union{V,D} where {K,V,D<:Union{Nothing,V}}; get(d, k, z); end")
said(:A5, "function f(x::T, v::Vector{U})::Int where {U,T<:U}; 1; end")
said(:A6, "function f(x::Union{Nothing,U}, v::Vector{U})::Int where {U}; x === nothing ? 1 : 2; end")
said(:A7, "function f(v::Vector{T}, w::Vector{U})::Int where {U,T<:Union{Missing,U}}; 1; end")
said(:A8, "function f(v::Vector{T}, w::Vector{U})::Int where {U<:X,T<:Union{Missing,U}}; op(w[1]); end")
