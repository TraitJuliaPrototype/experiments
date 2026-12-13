# FT-A1 review, probe Q3 (question 2): "holds already" asked in the latest world, and the joined sets taken by type names.
#   julia --project=<TraitWorld> q3.jl owner-first|owner-last|names
# owner-first, owner-last (strict mode): PA owns OldY (d(::OldY) = :set, d(::Any) = 0), PC has code compiled by facts at
#   Int, PB owns N <: OldY and declares `@implement N Int`; PA declares `@implement OldY Int` (the owner's own pair)
#   before or after PB. The same two declarations; PB's verdict depends on their order.
# names (default mode): PN owns N{K} (K an input) and declares N{:x} a member of PA's OldY (the member's owner: legal), then
#   `@implement N{:y} Int`: Int joins N{:y}, which is under no set; by type names N reaches OldY, so the pair (Int, OldY)
#   is asked, though Int does not join OldY.
using TraitWorld, Logging, Test
case = ARGS[1]
latest(f, args...) = Base.invokelatest(f, args...)
@eval Main module PA
using TraitWorld
@trait OldY
d(::OldY) = :set
d(::Any) = 0
end
@eval Main module PC
using TraitWorld
import ..PA
@trait_module
caller(x::Int) = PA.d(x)
end
function declare(mod, ex)
    lg = Test.TestLogger(); err = nothing
    with_logger(lg) do
        try
            Core.eval(mod, ex)
        catch e
            while e isa LoadError; e = e.error; end
            err = e
        end
    end
    println("  ", ex, " in ", mod, ": error ", err === nothing ? "none" : first(sprint(showerror, err), 160),
            "; warnings ", isempty(lg.logs) ? "none" : join((first(string(l.message), 160) for l in lg.logs), " | "))
    return err === nothing ? (isempty(lg.logs) ? :accepted : :warned) : :refused
end
if case in ("owner-first", "owner-last")
    @eval Main module PB
    using TraitWorld
    import ..PA
    @trait N <: PA.OldY
    end
    TraitWorld.strict!(true)
    if case == "owner-first"
        declare(Main.PA, :(@implement OldY Int)); v = declare(Main.PB, :(@implement N Int))
    else
        v = declare(Main.PB, :(@implement N Int)); declare(Main.PA, :(@implement OldY Int))
    end
    TraitWorld.strict!(false)
    println("Q3 $case: PB's `@implement N Int` ", v, "; Int <: N: ", latest(() -> Int <: Main.PB.N), "; caller(1) = ", latest(Main.PC.caller, 1))
else
    @eval Main module PN
    using TraitWorld
    import ..PA
    @trait N{K} begin
        @input K
    end
    end
    declare(Main.PN, :(@implement PA.OldY N{:x}))
    v = declare(Main.PN, :(@implement N{:y} Int))
    println("Q3 names: PN's `@implement N{:y} Int` ", v, "; Int <: N{:y}: ", latest(() -> Int <: Main.PN.N{:y}), "; Int <: OldY: ",
            latest(() -> Int <: Main.PA.OldY), "; caller(1) = ", latest(Main.PC.caller, 1),
            v === :accepted ? "" : "  <-- a pair asked that the declaration does not make")
end
