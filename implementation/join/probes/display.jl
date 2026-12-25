# finding 981: what the display of a `Vector{ColSummary}` makes a session infer and compile, with the times of each instance. At a prompt, after `using`:
#     include("display.jl"); D.start()      then the input, then      D.stop(file)
module D
const NEW = Any[]
const INV = Any[]
start() = (empty!(NEW); ccall(:jl_set_newly_inferred, Cvoid, (Any,), NEW); nothing)
ms(x) = 1000 * Float64(reinterpret(Float16, x))
function stop(file)
    ccall(:jl_set_newly_inferred, Cvoid, (Any,), nothing)
    rows = [(ms(c.time_infer_self), ms(c.time_compile), c) for c in NEW if c isa Core.CodeInstance]
    open(file, "w") do io
        println(io, length(rows), " instances, inference ", round(sum(r[1] for r in rows; init = 0.0); digits = 1), " ms, compilation ", round(sum(r[2] for r in rows; init = 0.0); digits = 1), " ms")
        for (a, b, c) in sort!(rows; by = r -> -(r[1] + r[2]))
            mi = Base.get_ci_mi(c); other = false; x = isdefined(mi, :cache) ? mi.cache : nothing
            while x !== nothing; x !== c && x.max_world != typemax(UInt) && x.owner === nothing && (other = true); x = isdefined(x, :next) ? x.next : nothing; end
            println(io, round(a; digits = 1), "\t", round(b; digits = 1), "\t", other ? "AGAIN" : "new", "\t", first(string(mi), 260))
        end
    end
end
end
