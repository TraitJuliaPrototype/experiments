# Gate (compiler §10.4; finding 367): a failed member asked again is no check in progress. While tasks call a failed member in
# a loop, code that uses no member is compiled and run as if they were not there. One, two and four such tasks, each count in
# a child process: 40 top-level blocks with a loop, evaluated one after another; a child that has not ended after 60 s is
# stopped. On `next` two tasks hang the process, on julia w352 one stalls it; else the 40 blocks take under a second.
#     julia --project=<TraitWorld> n155_failed_member_asked_again.jl
# project: TraitWorld
const PROG = normpath(joinpath(@__DIR__, "..", "w352-review", "prog"))
const PROJ = dirname(Base.active_project())
const CHILD = """
using TraitWorld
module RP; using TraitWorld; include(raw"$(joinpath(PROG, "pkgs", "RP", "src", "defs.jl"))"); end
using .RP: run1, FW
fs(x::RP.Grow, y) = 1
startswith(run1(x -> fs(x, 1), FW(1)), "raised ImplementError") || error("FW does not fail: the gate tests nothing")
const stop = Threads.Atomic{Bool}(false); const calls = Threads.Atomic{Int}(0)
const T = parse(Int, ARGS[1])
for _ in 1:T
    Threads.@spawn while !stop[]; try Base.invokelatest(fs, FW(1), 1) catch; Threads.atomic_add!(calls, 1) end; GC.safepoint(); end
end
while calls[] < 100; yield(); end
Core.eval(Main, :(let s = 0; for i in 1:3; s += i; end; s; end))
c0 = calls[]; t0 = time()
for k in 1:40; Core.eval(Main, :(let s = 0; for i in 1:3; s += i * \$k; end; s; end)); end
println("RESULT 40 blocks in ", round(time() - t0; digits = 2), " s beside ", calls[] - c0, " failed calls of ", T, " tasks")
stop[] = true
"""
fails = String[]
for T in (1, 2, 4)
    out = tempname(); s = time()
    p = run(pipeline(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t $(T + 1),0 --project=$PROJ -e $CHILD $T`); stdout = out, stderr = out); wait = false)
    timedwait(() -> process_exited(p), 60.0; pollint = 0.1) === :ok || kill(p, Base.SIGKILL)
    wait(p); o = read(out, String); rm(out; force = true)
    m = match(r"RESULT 40 blocks in ([\d.]+) s beside (\d+) failed calls.*", o)
    println("  T=$T: ", m === nothing ? "no result after $(round(time() - s; digits = 1)) s: $(first(o, 300))" : m.match)
    m === nothing ? push!(fails, "with $T tasks the 40 blocks did not end in 60 s") :
        parse(Int, m[2]) == 0 && push!(fails, "with $T tasks no failed call was made beside the blocks: the gate tests nothing")
end
isempty(fails) || error("n155_failed_member_asked_again: " * join(fails, "; "))
println("n155_failed_member_asked_again: OK")
