# Probe 1 of the Fable review of the architecture (§4.1, §10): a package that owns only `N <: PA.OldY` declares
# `@implement N Int`, which makes the pair (Int, OldY) neither of whose sides it owns. ARGS: mode (default | strict), form
# (sub: through the subtrait | direct: `@implement PA.OldY Int`, the control).
using TraitWorld, Logging, Test
mode = get(ARGS, 1, "default"); direct = get(ARGS, 2, "") == "direct"
cis(f, tt) = (mi = Base.method_instance(f, tt); out = Any[]; mi === nothing && return out;
              isdefined(mi, :cache) || return out; ci = mi.cache;
              while true; push!(out, ci); isdefined(ci, :next) || break; ci = ci.next; end; out)
show_cis(tag) = for ci in cis(Main.PC.caller, (Int,))
    println("  ", tag, ": CI worlds ", Int(ci.min_world), ":",
            ci.max_world == typemax(UInt) ? "inf" : string(Int(ci.max_world)),
            " facts=", (ci.flags & 0x20) != 0, " deepG2=", (ci.flags & 0x10) != 0)
end
@eval Main module PA            # owns the older set OldY and the function d
using TraitWorld
@trait OldY
d(::OldY) = :set
d(::Any) = 0
end
@eval Main module PC            # code compiled by facts, fully typed: d at Int
using TraitWorld
import ..PA
@trait_module
caller(x::Int) = PA.d(x)
end
println("=== mode ", mode, ", ", direct ? "the direct membership (control)" : "through the new subtrait")
println("before: caller(1) = ", Base.invokelatest(Main.PC.caller, 1), "   Int <: OldY: ", Base.invokelatest(() -> Int <: Main.PA.OldY))
show_cis("before")
@eval Main module PB            # owns N only: neither OldY (PA's) nor Int (Julia's)
using TraitWorld
import ..PA
@trait N <: PA.OldY
end
mode == "strict" && TraitWorld.strict!(true)
lg = Test.TestLogger(); err = nothing
with_logger(lg) do
    try
        Core.eval(Main.PB, direct ? :(@implement PA.OldY Int) : :(@implement N Int))
    catch e
        while e isa LoadError; e = e.error; end
        global err = e
    end
end
println("  error: ", err === nothing ? "none" : first(sprint(showerror, err), 600))
println("  warnings: ", isempty(lg.logs) ? "none" : join((first(string(l.message), 400) for l in lg.logs), " | "))
println("after:  caller(1) = ", Base.invokelatest(Main.PC.caller, 1), "   Int <: OldY: ", Base.invokelatest(() -> Int <: Main.PA.OldY))
show_cis("after")
