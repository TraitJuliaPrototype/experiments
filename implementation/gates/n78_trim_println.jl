# Gate (open issue 272; compiler §7.5, §7.6, "A global variable is a place"): a plain `println(x)` in a trimmed program.
# The program makes its standard streams when it starts, as Julia does (Base's `__init__`), and a global is a place:
# the build counts the stream types the startup's code stores in `stdout` and `stderr`, and in a closed build `IO` is
# split over its members by use. So `println("x"); println(stderr, "e")` builds under `--trim=safe` with 0 errors, and
# the binary prints what Julia prints, with its output at a file, a pipe and a terminal. On `next` 1101586283 the
# build has 10 errors (`lock`, `unlock`, `unsafe_write` at `IO`), and a binary built with `--trim=unsafe-warn` dies at
# its first `println`, writing through the build process's stream (E-568).
# A second build's script assigns `Base.stdout` itself: the build warns that the program assigns it again when it
# starts, and the binary prints as the first does.
#     julia n78_trim_println.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROG = """
function @main(args::Vector{String})::Cint
    println("x")
    println(stderr, "e")
    return 0
end
"""
dir = mktempdir()
# build: the program's object under `--trim=safe` with juliac's driver, then the binary; the build's output
function build(name, src)
    f = joinpath(dir, "$name.jl")
    write(f, src)
    o = joinpath(dir, "$name-o.a")
    exe = joinpath(dir, name)
    out = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o --output-incremental=no
                                   --strip-ir --strip-metadata --experimental --trim=safe $DRIVER $f --output-exe true`);
                     stdout = out, stderr = out))
    log = String(take!(out))
    p.exitcode == 0 || (println(log); error("$name: the build failed (exit $(p.exitcode))"))
    cfg = `$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`
    flags = split(readchomp(cfg))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    return exe, log
end
# the binary's output with its streams at a file, a pipe and a terminal (`script` gives it one)
function outputs(exe)
    o, e = joinpath(dir, "out"), joinpath(dir, "err")
    run(pipeline(`$exe`; stdout = o, stderr = e))
    file = (read(o, String), read(e, String))
    po, pe = Pipe(), Pipe()
    p = run(pipeline(`$exe`; stdout = po, stderr = pe); wait = false)
    close(po.in); close(pe.in)
    t = @async read(pe, String)
    pipe = (read(po, String), fetch(t))
    wait(p)
    tty = replace(read(`script -qec $exe /dev/null`, String), "\r" => "")
    return file, pipe, tty
end
fails = String[]
for (name, src) in ("plain" => PROG, "script_assigns" => "@eval Base stdout = stderr\n" * PROG)
    exe, log = build(name, src)
    m = match(r"Trim verify finished with (\d+) errors", log)
    m === nothing || m[1] == "0" || push!(fails, "$name: $(m[1]) errors")
    warned = occursin("the build's script assigned the global `Base.stdout`", log)
    warned == (name == "script_assigns") || push!(fails, "$name: the warning $(warned ? "given" : "missing")")
    file, pipe, tty = outputs(exe)
    file == ("x\n", "e\n") || push!(fails, "$name at a file: $(repr(file))")
    pipe == ("x\n", "e\n") || push!(fails, "$name at a pipe: $(repr(pipe))")
    tty == "x\ne\n" || push!(fails, "$name at a terminal: $(repr(tty))")
end
isempty(fails) || (foreach(println, fails); error("n78_trim_println: $(length(fails)) failures"))
println("n78_trim_println: OK")
