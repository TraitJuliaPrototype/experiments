# ne7 dbg: Julia's result and exception type at each split of the new rows' calls (plain Julia, no library)
const CC = Base.Compiler
function rx(@nospecialize(sig))
    ms = Base._methods_by_ftype(sig, -1, Base.get_world_counter())
    rt = Union{}; ex = Union{}
    for mm in ms
        mi = CC.specialize_method(mm)
        ci = CC.typeinf_ext(CC.NativeInterpreter(), mi, CC.SOURCE_MODE_NOT_REQUIRED)
        rt = CC.tmerge(rt, ci.rettype); ex = CC.tmerge(ex, ci.exctype)
    end
    isempty(ms) && return (Union{}, MethodError, 0)
    (rt, ex, length(ms))
end
for sig in Any[Tuple{typeof(convert), Type{Vector{Int}}, Vector{String}},
               Tuple{typeof(setindex!), Dict{String,Int}, String, String},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{Int}}, typeof(sum), Vector{String}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{String}}, typeof(sum), Vector{Int}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),T} where T<:Tuple{Union{Int,String}}, typeof(sum), Vector{Int}},
               Tuple{typeof(push!), Vector{Int}, Symbol},
               Tuple{typeof(first), Tuple{}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{Int}}, typeof(sum), Vector{Float64}},
               Tuple{typeof(push!), Vector{Int}, Float64}]
    println(sig, " => ", rx(sig))
end
println("--- reduce over a tuple")
for sig in Any[Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{String}}, typeof(reduce), typeof(+), Tuple{Int,Int}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{Int}}, typeof(reduce), typeof(+), Tuple{String,String}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{Int}}, typeof(reduce), typeof(+), Tuple{Int,Int}},
               Tuple{typeof(Core.kwcall), NamedTuple{(:init,),Tuple{Float64}}, typeof(reduce), typeof(+), Tuple{Int,Int}}]
    println(sig, " => ", rx(sig))
end
