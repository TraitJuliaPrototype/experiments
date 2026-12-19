# Open issue 302 (the review of stage c192): Julia's `Compiler/inference` test file evaluated one top-level statement
# of its module at a time, in a module of its own, as `Base.runtests` evaluates it (a test set around it, the test
# worker's flags given by the caller). Before each statement a line `BEGIN <line> <text>`, after it `END <line> <s> rss
# <MB> live <MB>`; a watchdog outside (`stmtwise.sh`) kills the process past a memory limit, so the last BEGIN names
# the statement that grows.
#     julia --check-bounds=yes --startup-file=no --depwarn=error stmtwise.jl <test file> <log> [first line] [last line]
using Test, Random
using Base.ScopedValues: @with
path = abspath(ARGS[1])
out = open(ARGS[2], "w")
lo = length(ARGS) >= 3 ? parse(Int, ARGS[3]) : 0
hi = length(ARGS) >= 4 ? parse(Int, ARGS[4]) : typemax(Int)
top = Meta.parseall(read(path, String); filename = path)
modex = only(filter(x -> x isa Expr && x.head === :module, top.args))
body = modex.args[3].args
M = Core.eval(Main, Expr(:module, true, modex.args[2], Expr(:block)))
ts = Test.DefaultTestSet("stmtwise")
task_local_storage(:SOURCE_PATH, path)
println(out, "# ", Base.GIT_VERSION_INFO.commit_short, " ", path, " lines ", lo, ":", hi, " threads ", Threads.nthreads()); flush(out)
lnn = nothing
t00 = time()
for st in body
    global lnn
    if st isa LineNumberNode
        lnn = st
        continue
    end
    line = lnn === nothing ? 0 : lnn.line
    # (the setup statements always run: `using`, `include`, `import`, `const`)
    setup = st isa Expr && (st.head in (:using, :import, :const) || (st.head === :call && st.args[1] === :include))
    (setup || lo <= line <= hi) || continue
    head = first(replace(string(st), r"\s+" => " "), 90)
    println(out, "BEGIN ", line, " ", head); flush(out)
    t = time()
    err = nothing
    try
        @with Test.CURRENT_TESTSET => ts Test.TESTSET_DEPTH => 1 Core.eval(M, Expr(:toplevel, lnn, st))
    catch e
        err = e
    end
    println(out, "END ", line, " ", round(time() - t, digits = 2), " s rss ", Sys.maxrss() ÷ 2^20, " MB live ",
            Base.gc_live_bytes() ÷ 2^20, " MB", err === nothing ? "" : " ERROR " * first(replace(sprint(showerror, err), r"\s+" => " "), 200))
    flush(out)
end
function tally(ts)
    p, f, e, b = ts.n_passed, 0, 0, 0
    for r in ts.results
        if r isa Test.DefaultTestSet
            p2, f2, e2, b2 = tally(r); p += p2; f += f2; e += e2; b += b2
        else
            f += r isa Test.Fail; e += r isa Test.Error; b += r isa Test.Broken
        end
    end
    return p, f, e, b
end
np, nf, ne, nb = tally(ts)
println(out, "DONE ", round(time() - t00, digits = 1), " s; pass ", np, " fail ", nf, " error ", ne, " broken ", nb,
        "; rss ", Sys.maxrss() ÷ 2^20, " MB")
for r in ts.results
    (r isa Test.Fail || r isa Test.Error) && println(out, "  ", first(replace(sprint(show, r), r"\s+" => " "), 300))
end
close(out)
