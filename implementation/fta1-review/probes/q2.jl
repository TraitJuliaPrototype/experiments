# FT-A1 review, probe Q2 (question 2): the rule on pairs for a trait declared a member, and "holds already" asked at any
# instance. In a session, each module under Main an owner of its own (traits §12.1), the review's probe 1 as the model.
#   julia --project=<TraitWorld> q2.jl <case> default|strict
# PX owns the set X and the function d (d(::X) = :x, d(::Any) = 0); PC has code compiled by facts calling d at the
# member's type. PY owns the traits Y and Y2 <: Y and gives them members it may declare (it owns the set); then PY
# declares its own trait Y a member of PX's X (it owns the member side of the pair written). Each of Y's members is then
# a member of X: a pair (member, X) PY owns neither side of.
# cases:
#   direct   control: PY declares `@implement PX.X Int` (the pair written is a pirate's)
#   cand     Int a direct member of Y (Y's candidate): the case the stage's rule covers
#   sub      Int a member of Y2 <: Y (a subtrait's member; not Y's candidate)
#   family   `Vector{T} where T` a member of Y (a family; no instance used yet)
#   abstract `AbstractFloat` a member of Y (a closed abstract type; Float64 under it)
#   instance PA owns OldY{K} (K an input), d(::OldY{:a}) = :a, `@implement OldY{:b} Int` by PA; PB owns N{K} <: OldY{K}
#            and declares `@implement N{:a} Int`: the pair (Int, OldY{:a}) is new, and Int is under OldY at another
#            instance already
using TraitWorld, Logging, Test
case = ARGS[1]; mode = get(ARGS, 2, "default")
latest(f, args...) = Base.invokelatest(f, args...)
T, val = case == "family" ? (Vector{Int}, [1]) : case == "abstract" ? (Float64, 1.0) : (Int, 1)
if case == "instance"
    @eval Main module PA
    using TraitWorld
    @trait OldY{K} begin
        @input K
    end
    d(::OldY{:a}) = :a
    d(::Any) = 0
    @implement OldY{:b} Int
    end
    @eval Main module PC
    using TraitWorld
    import ..PA
    @trait_module
    caller(x::Int) = PA.d(x)
    end
    @eval Main module PB
    using TraitWorld
    import ..PA
    @trait N{K} <: PA.OldY{K} begin
        @input K
    end
    end
    decl = (Main.PB, :(@implement N{:a} Int))
    show_pair = () -> "Int <: OldY{:a}: " * string(latest(() -> Int <: Main.PA.OldY{:a}))
else
    @eval Main module PX
    using TraitWorld
    @trait X
    d(::X) = :x
    d(::Any) = 0
    end
    @eval Main module PC
    using TraitWorld
    import ..PX
    @trait_module
    caller(x::$T) = PX.d(x)
    end
    @eval Main module PY
    using TraitWorld
    import ..PX
    @trait Y
    @trait Y2 <: Y
    end
    setup = case == "cand" ? :(@implement Y Int) : case == "sub" ? :(@implement Y2 Int) :
            case == "family" ? :(@implement Y Vector{T} where {T}) : case == "abstract" ? :(@implement Y AbstractFloat) : nothing
    setup === nothing || Core.eval(Main.PY, setup)
    decl = (Main.PY, case == "direct" ? :(@implement PX.X Int) : :(@implement PX.X Y))
    show_pair = () -> "$T <: X: " * string(latest(() -> T <: Main.PX.X))
end
println("  before: caller($val) = ", latest(Main.PC.caller, val), "; ", show_pair())
mode == "strict" && TraitWorld.strict!(true)
lg = Test.TestLogger(); err = nothing
with_logger(lg) do
    try
        Core.eval(decl[1], decl[2])
    catch e
        while e isa LoadError; e = e.error; end
        global err = e
    end
end
mode == "strict" && TraitWorld.strict!(false)
println("  declared: ", decl[2], " in ", decl[1])
println("  error: ", err === nothing ? "none" : first(sprint(showerror, err), 300))
println("  warnings: ", isempty(lg.logs) ? "none" : join((first(string(l.message), 240) for l in lg.logs), " | "))
after = latest(Main.PC.caller, val)
println("  after: caller($val) = $after; ", show_pair())
changed = after !== 0
told = err !== nothing || !isempty(lg.logs)
println("Q2 $case $mode: caller changed: $changed; told (warning or error): $told", changed && !told ? "  <-- a pair by neither owner, not told" : "")
