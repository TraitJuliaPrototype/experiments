# Review of ftb, question (a): interrupts while a check runs and compiles. One thread.
#     julia -t 1 --project=<TraitWorld> interrupt.jl <seconds>
# A shell sends SIGINT every 70 ms while the process asks `fully_typed` of new entries, whose check runs a generator that compiles.
# Interrupts are let in during the check only. After each, the mode in progress must be none.
using TraitWorld
const TW, CC = TraitWorld, Core.Compiler
struct A{T}; x::T; end
@noinline s1(v::Int) = v + 1; @noinline s1(v) = 2
isfullytyped(fully_typed(s1, (Int,)))
function main(secs)
    t0 = time(); n = ints = stale = other = done = 0
    while time() - t0 < secs
        n += 1
        g = @eval @generated $(gensym(:e))(i::Int) = (Base.invokelatest(length, ntuple(identity, Val($(n % 40 + 1)))); :(s1(A(i).x)))
        try
            Base.reenable_sigint(() -> Base.invokelatest(fully_typed, g, (Int,)))
            done += 1
        catch e
            e isa InterruptException ? (ints += 1) : (other += 1)
        end
        empty!(TW._CHECKS_KEPT)
        CC.CLOSED_ACTIVE[] === nothing || (stale += 1)
    end
    println("checks begun ", n, ", ended ", done, ", interrupted ", ints, ", other errors ", other, "; a mode left in progress ", stale, " times")
end
Base.exit_on_sigint(false)
Base.disable_sigint() do
    k = run(`sh -c "while kill -INT $(getpid()); do sleep 0.07; done"`; wait = false)
    main(parse(Float64, ARGS[1]))
    kill(k, 9); wait(k)
    println("at the end: ", typeof(CC.CLOSED_ACTIVE[]))
end
