# The review of stage c192, probe r7: plain code at `IO`, whose split has the declared result `Any`. Base's functions
# called at a value typed `IO`, each caller's optimized code written out (statements and types), so two builds' code can
# be compared line by line. The fix may type an inlined branch's φ by its returns there (no check: every value is
# within `Any`); every other line, and the result types, should be equal.
#     julia --startup-file=no r7_plain_io.jl <out file>
out = ARGS[1]
calls = [
    (io -> flush(io)), (io -> close(io)), (io -> isopen(io)), (io -> eof(io)), (io -> position(io)),
    (io -> bytesavailable(io)), (io -> read(io, UInt8)), (io -> write(io, 0x01)), (io -> write(io, "abc")),
    (io -> print(io, "abc")), (io -> println(io, 1)), (io -> show(io, 1.5)), (io -> readline(io)),
    (io -> skip(io, 1)), (io -> mark(io)), (io -> reset(io)), (io -> peek(io, UInt8)), (io -> seekstart(io)),
    (io -> readavailable(io)), (io -> isreadable(io)), (io -> iswritable(io)), (io -> lock(io)), (io -> unlock(io)),
    (io -> get(io, :color, false)), (io -> displaysize(io)), (io -> write(io, 'c')), (io -> print(io, :sym)),
    (io -> read(io, Char)), (io -> readuntil(io, 0x0a)), (io -> truncate(io, 0)),
]
n = 0
open(out, "w") do f
    global n
    for (k, c) in enumerate(calls)
        for (src, rt) in Base.code_typed(c, (IO,); optimize = true)
            n += 1
            println(f, "== call ", k, " (", rt, ")")
            for (i, st) in enumerate(src.code)
                # (a cfunction's pointer names a closure's type, whose name can differ between builds: kept as written)
                println(f, "  ", i, ": ", replace(string(st), r"#\d+#\d+" => "#_"), " :: ", src.ssavaluetypes[i])
            end
        end
    end
end
println("# r7: julia ", Base.GIT_VERSION_INFO.commit_short, ": ", n, " codes written to ", out)
