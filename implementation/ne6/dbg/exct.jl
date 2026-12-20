# What Julia's inference gives as the result and the exception type (`exct`) of another owner's call that every run of
# raises (open issue 340): the code instance's rettype and exctype, as the engine's `julia_rt` reads them.
mutable struct Cell; n::Int; end
const CC = Base.Compiler
function rtx(@nospecialize(sig))
    ms = Base._methods_by_ftype(sig, -1, Base.get_world_counter())
    out = Any[]
    for mm in ms
        mi = CC.specialize_method(mm)
        ci = Base.invoke_in_typeinf_world(CC.typeinf_ext, CC.NativeInterpreter(), mi, CC.SOURCE_MODE_NOT_REQUIRED)
        push!(out, (mm.method.name, ci isa Core.CodeInstance ? (ci.rettype, ci.exctype) : ci))
    end
    out
end
f1(x) = error("unset")
f2(x) = throw(ArgumentError("x"))
for sig in (Tuple{typeof(setproperty!), Cell, Symbol, String}, Tuple{typeof(push!), Vector{Int}, String},
            Tuple{typeof(error), String}, Tuple{typeof(f1), Int}, Tuple{typeof(f2), Int}, Tuple{typeof(convert), Type{Int}, String},
            Tuple{typeof(setindex!), Vector{Int}, String, Int}, Tuple{typeof(Base.throw_boundserror), Vector{Int}, Tuple{Int}},
            Tuple{typeof(parse), Type{Int}, Vector{Int}}, Tuple{typeof(sum), String}, Tuple{typeof(first), Tuple{}},
            Tuple{typeof(Base.checkbounds), Vector{Int}, String}, Tuple{typeof(open), Int})
    println(sig, " => ", try rtx(sig) catch e; e end)
end
