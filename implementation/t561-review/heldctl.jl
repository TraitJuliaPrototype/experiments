# The control for heldfix.jl: the stage's own verify_absence, made again in the session.
let C = Base.Compiler, RU = Base.ReinferUtils
    @eval RU function verify_absence(@nospecialize(sig), world::UInt, matches::Vector{Any})
        empty!(matches)
        m = (Base.unwrap_unionall(sig)::DataType).parameters[3].parameters[1]
        if true
            since = @ccall jl_absence_held_since(sig::Any)::UInt
            UInt(0) < since ≤ world && return since, typemax(UInt)
        end
        met, worlds = absence_lookup(sig, world)
        isempty(met) && return worlds.min_world, worlds.max_world
        append!(matches, Any[(m::Core.MethodMatch).method for m in met])
        return worlds.min_world, UInt(0)
    end
    Base.invokelatest(C.activate_codegen!)
end
