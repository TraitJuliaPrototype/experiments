# Gate n218 (compiler §10.4; finding 515): an exit by a signal waits while thread 0 holds interrupts (a state half done). While it
# waits, the other threads run on, so the collections that the exit turns off are on for the wait: a program that allocates keeps its
# size. Without that, it grows by some 20 GB a second until the machine ends it, and its exit hook does not run. No member is used.
include(joinpath(@__DIR__, "util.jl"))
const CHILD = """
hook() = (ccall(:write, Cssize_t, (Cint, Cstring, Csize_t), 1, "hook", 4); nothing); precompile(hook, ()); atexit(hook)
busy(s) = (t = time(); while time() - t < s; GC.safepoint(); end)
work() = while true; a = Vector{UInt8}(undef, 8 << 20); fill!(a, 1); GC.safepoint(); end
precompile(busy, (Int,)); precompile(work, ()); for i in 1:3; Threads.@spawn work(); end # (one thread left: the exit hooks of Base need one)
println("ready"); flush(stdout); disable_sigint(() -> busy(12))
"""
const LIMIT = 6 * 2^30
rss(pid) = try 4096 * parse(Int, split(read("/proc/$pid/statm", String))[2]) catch; 0 end
function run218()
    p = open(`$(Base.julia_cmd()) --startup-file=no -t 4,1 -e $CHILD`); readline(p) == "ready" || fails("n218: the program did not start")
    pid = getpid(p); sleep(1); before = rss(pid); t = time(); kill(p, Base.SIGTERM); most = before
    while !process_exited(p) && time() - t < 11
        most = max(most, rss(pid)); most > LIMIT && (kill(p, Base.SIGKILL); break); sleep(0.005)
    end
    s = time() - t; process_exited(p) || kill(p, Base.SIGKILL); wait(p); out = read(p, String)
    return s, before, most, out
end
const S, BEFORE, MOST, REST = run218(); mb(x) = string(x >> 20, " MB")
println("n218: ends ", round(S; digits = 2), " s after the signal; memory ", mb(BEFORE), " before, ", mb(MOST), " at most; the hook ", occursin("hook", REST) ? "ran" : "did not run")
MOST > LIMIT && fails("n218: the program grew past ", mb(LIMIT), " while its exit waited")
S < 11 || fails("n218: the exit waited longer than its limit")
occursin("hook", REST) || fails("n218: the exit hook did not run")
println("n218 OK")
