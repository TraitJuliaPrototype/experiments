# question 6: Julia's `callable_set_type` finds the `Callable` in an intersection with another type; tried in a session, the compiler's own code
# replaced and taken into use, on the library as it stands and on a copy whose call through the box splats as before. The 22 twins of ../chk2/calls.jl.
#     julia --project=<TraitWorld> callfix.jl <fix|nofix> <i>/<n>
if ARGS[1] == "fix"
    @eval Core.Compiler function callable_set_type(@nospecialize(T))
        u = unwrap_unionall(T)
        u isa DataType || return false
        cname = unwrap_unionall(Core.Callable).name
        u.name === cname && return true
        u.name === unwrap_unionall(Core.All).name || return false
        tup = u.parameters[1]
        tup isa DataType || return false
        for c in tup.parameters
            cu = unwrap_unionall(c)
            cu isa DataType && cu.name === cname && return true
        end
        return false
    end
    ccall(:jl_set_typeinf_func, Cvoid, (Any,), Core.Compiler.typeinf_ext_toplevel)
end
const A2 = ARGS[2]; empty!(ARGS); append!(ARGS, ["../chk2/calls.jl", A2])
include(joinpath(@__DIR__, "..", "chk1-review", "harness.jl"))
