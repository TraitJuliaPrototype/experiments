# Probe D: a first run of the sizing tool for rule 22. For each function the design note proposes to declare, each
# method in a session (Base, the standard libraries TraitWorld loads, TraitWorld) is inferred at its own signature
# by Julia's plain inference, and its result compared with the proposed declared result.
using TraitWorld
const CC = Base.Compiler
function own_result(m::Method, world::UInt)
    try
        tt = m.sig
        env = (ccall(:jl_type_intersection_with_env, Any, (Any, Any), tt, m.sig)::Core.SimpleVector)[2]
        mi = Base.specialize_method(m, tt, env)
        frame = Base.invoke_in_typeinf_world(CC.typeinf_frame, CC.NativeInterpreter(world), mi, false)
        frame === nothing && return :failed
        return CC.widenconst(CC.ignorelimited(frame.result.result))
    catch
        return :failed
    end
end
nargs_of(m::Method) = (s = Base.unwrap_unionall(m.sig); any(Base.isvarargtype, s.parameters) ? -1 : length(s.parameters) - 1)
root(m::Method) = (r = Base.moduleroot(m.module); r === Core ? Base : r)
function size_decl(name, f, n, R; keep = m -> true)
    world = Base.get_world_counter()
    within = 0; throws = 0; outside = Any[]; failed = 0; total = 0
    by = Dict{Module,Vector{Int}}()
    for m in methods(f)
        (n < 0 || nargs_of(m) == n) || continue
        keep(m) || continue
        total += 1
        rt = own_result(m, world)
        c = get!(() -> [0, 0], by, root(m)); c[1] += 1
        if rt === :failed
            failed += 1
        elseif rt === Union{}
            throws += 1
        elseif rt <: R
            within += 1
        else
            c[2] += 1
            push!(outside, (m, rt))
        end
    end
    println("== ", name, " | methods: ", total, " | within: ", within, " | only throw: ", throws, " | outside: ", length(outside),
            " | not inferred: ", failed, " | by owner (methods, outside): ",
            join(["$(k): $(v[1]), $(v[2])" for (k, v) in sort!(collect(by); by = x -> -x[2][1])][1:min(end, 5)], "; "))
    for (m, rt) in outside[1:min(end, 6)]
        println("     OUTSIDE ", first(string(m.sig), 150), "  ->  ", first(string(rt), 80))
    end
    flush(stdout)
end
println("methods in the session: show ", length(methods(show)), ", ==: ", length(methods(==)), ", convert: ", length(methods(convert)))
size_decl("show(io::IO, x)::Nothing", show, 2, Nothing)
size_decl("show(io::IO, ::MIME, x)::Nothing", show, 3, Nothing)
size_decl("print(io::IO, x)::Nothing", print, 2, Nothing)
size_decl("showerror(io::IO, e)::Nothing", showerror, 2, Nothing)
size_decl("string(x)::String", string, 1, String)
size_decl("repr(x)::String", repr, 1, String)
size_decl("hash(x, h::UInt)::UInt", hash, 2, UInt)
size_decl("==(a, b)::Bool", ==, 2, Bool)
size_decl("==(a, b)::Union{Bool, Missing}", ==, 2, Union{Bool, Missing})
size_decl("isequal(a, b)::Bool", isequal, 2, Bool)
size_decl("isless(a, b)::Bool", isless, 2, Bool)
size_decl("length(x)::Int", length, 1, Int)
size_decl("length(x)::Integer", length, 1, Integer)
size_decl("ndims(x)::Int", ndims, 1, Int)
size_decl("displaysize(io)::Tuple{Int, Int}", displaysize, 1, Tuple{Int, Int})
size_decl("iterate(x)::Union{Nothing, Tuple{Any, Any}}", iterate, 1, Union{Nothing, Tuple{Any, Any}})
size_decl("iterate(x, s)::Union{Nothing, Tuple{Any, Any}}", iterate, 2, Union{Nothing, Tuple{Any, Any}})
size_decl("eltype(x)::Type", eltype, 1, Type)
size_decl("push!(c, x) (any result)", push!, 2, Any)
size_decl("similar(c)::AbstractArray", similar, 1, AbstractArray)
size_decl("getindex(c, i)", getindex, 2, Any)
println("done")
