# FT-3's control (W-192; the implementation plan §4 FT-3): plain code's inferred results are unchanged by declared
# signatures. Every method of Base's and Core's exported functions (and of the functions the design's rule 22 names),
# inferred by plain inference at its own signature; one line per method, `signature => result`, sorted. Run on the
# FT-3 build and on its parent (`next`), and compared with `diff`. Optionally with the library loaded first (`lib`),
# whose load must change no plain result either.
#     julia --startup-file=no [--project=<env with the library>] plain_results.jl <out> [lib]
out = ARGS[1]
length(ARGS) >= 2 && ARGS[2] == "lib" && @eval using TraitWorld
const CC = Base.Compiler
function own_result(m::Method, world::UInt)
    env = (ccall(:jl_type_intersection_with_env, Any, (Any, Any), m.sig, m.sig)::Core.SimpleVector)[2]
    mi = Base.specialize_method(m, m.sig, env)
    frame = Base.invoke_in_typeinf_world(CC.typeinf_frame, CC.NativeInterpreter(world), mi, false)
    frame === nothing && return "nothing"
    return string(CC.widenconst(CC.ignorelimited(frame.result.result)))
end
fs = Any[]
for M in (Base, Core), n in names(M)
    isdefined(M, n) || continue
    f = getglobal(M, n)
    f isa Function && !(f isa Core.Builtin) && push!(fs, f)
end
append!(fs, [show, print, showerror, string, repr, hash, ==, isequal, isless, convert, length, ndims, displaysize,
             iterate, getindex, push!, similar, map])
world = Base.get_world_counter()
lines = String[]
seen = Set{Method}()
for f in unique(fs), m in methods(f)
    m in seen && continue
    push!(seen, m)
    rt = try own_result(m, world) catch e; "error " * string(typeof(e)) end
    push!(lines, string(m.sig, " => ", rt))
end
sort!(lines)
write(out, join(lines, "\n") * "\n")
println(length(lines), " methods; ", count(l -> endswith(l, "=> Any"), lines), " infer Any; written to ", out)
