# Gate n205 (compiler §10.4): an interrupt that arrives while Julia code infers (reflection, `return_type`, a member's check) is
# thrown when that inference is over, and no lease of an instance is left: another thread that needs the instance does not wait
# for ever. No member is used. The interrupt arrives inside a call that inference evaluates.
if Threads.nthreads() < 2
    exit(run(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 2,0 --project=$(Base.active_project()) $(@__FILE__)`)).exitcode)
end
include(joinpath(@__DIR__, "util.jl")); Base.exit_on_sigint(false)
const ON = Ref(false)
Base.@assume_effects :foldable @noinline folded205(x::Int) = (ON[] && (ON[] = false; sigint_at_next_release!()); x + 1)
outer205(x) = (s = x; for i in 1:folded205(3); s += i; end; s)
folded205(1); interrupted(() -> 1); elsewhere(() -> 1, "n205: a task")
ON[] = true
got = interrupted(() -> Base.return_types(outer205, (Int,)))
ON[] && fails("n205: inference did not evaluate the call")
r = elsewhere(() -> outer205(1), "n205: after an interrupt in reflection, another thread's call")
r === 11 || fails("n205: after an interrupt in reflection, another thread's call: ", r)
got || fails("n205: the interrupt does not reach the call")
Base.return_types(outer205, (Int,)) == Any[Int] || fails("n205: reflection made again")
println("n205_interrupt_in_reflection: OK")
