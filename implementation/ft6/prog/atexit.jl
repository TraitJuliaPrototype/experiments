# the program's end (open issue 272, C-171): `atexit` hooks run when `main` returns, then the streams are flushed
const out = Ref(0)
function @main(args::Vector{String})::Cint
    atexit(() -> println("bye ", out[]))
    atexit(code -> println("exit code ", code))
    out[] = 7
    println("main")
    return 0
end
