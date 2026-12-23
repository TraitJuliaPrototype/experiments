# why does Julia's code of `map(d, v)` not name `d`, a method of a trait package, among its edges
using TraitWorld
const CC = Base.Compiler; const B = TraitWorld.Bounds
module DepC
using TraitWorld
@enforce_fully_typed @trait_module
export d
d(x::Int)::Int = x + 1
h(x::Int) = push!(Int[], "x")[1]
struct K; x::Int; end
Base.show(io::IO, a::K) = print(io, a.x)
end
module P; some(x) = x > 5; struct QK; x::Int; end; struct Cl; end; (::Cl)(x::Int) = x; Base.show(io::IO, a::QK) = some(a.x); Base.:(==)(a::QK, b::QK) = some(a.x); end
function show_edges(sig, depth)
    w = Base.get_world_counter(); nat = CC.NativeInterpreter(w)
    for mm in Base._methods_by_ftype(sig, 10, w)
        ci = Base.invoke_in_typeinf_world(CC.typeinf_ext, nat, CC.specialize_method(mm), CC.SOURCE_MODE_NOT_REQUIRED)
        seen = IdSet{Any}()
        function go(c, d)
            m = CC.get_ci_mi(c); e = CC.decode_effects(c.ipo_purity_bits)
            println("  "^d, m.specTypes, " owner ", c.owner, " nodyn ", CC.is_nodyncall(e), c in seen ? " (seen)" : "")
            (c in seen || d > depth || !B.is_julias(m.def.module)) && return; push!(seen, c)
            for x in c.edges
                x isa Core.CodeInstance ? go(x, d + 1) : println("  "^(d + 1), "[", typeof(x), "] ", x)
            end
        end
        go(ci, 0)
    end
end
println("== map d"); show_edges(Tuple{typeof(map), typeof(DepC.d), Vector{Int}}, 5)
println("== map Cl"); show_edges(Tuple{typeof(map), P.Cl, Vector{Int}}, 5)
println("== map some"); show_edges(Tuple{typeof(map), typeof(P.some), Vector{Int}}, 5)
println("== string QK"); show_edges(Tuple{typeof(string), P.QK}, 5)
println("== dict QK"); show_edges(Tuple{typeof(get), Dict{P.QK,Int}, P.QK, Int}, 5)
