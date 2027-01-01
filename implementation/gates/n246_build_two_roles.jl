# Gate (compiler §7.6; stage ftb, E-951): one method needed in both roles of a closed build. `f` and `k` are part of the
# program and are also run by the build's process, by a generator, which runs while the output is inferred. The two kinds
# of code are recognized by what was inferred: Julia's join of a family's six types is the family, the build's keeps the union, so `k`,
# which tests `f`'s result against that union, is a constant for the output and not for a session.
# Three orders: the process runs them before the output's compile starts (`before`); while the output is compiled and
# before its code reaches them (`runs_first`); after it has (`output_first`). In each:
# - the process ran a session's code: an instance's code with the wide result has machine code;
# - the output's code is inferred beside it, and has no machine code in the process;
# - the binary prints what a session prints, and its image holds the output's code of `f` and `k` alone.
# And the build does not compile Julia's compiler for itself: no method takes above 10 s to compile in its process.
# On `next` 09a15b530a every order fails: the process runs the output's code, and one method takes about 29 s.
#     julia n246_build_two_roles.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
prog(order) = """
struct A{T}; x::T; end
const U = Union{A{Int},A{Float64},A{UInt8},A{Char},A{Int32},A{Nothing}}
@noinline f(i::Int) = i == 1 ? A(7) : i == 2 ? A(2.5) : i == 3 ? A(0x03) : i == 4 ? A('c') : i == 5 ? A(Int32(9)) : A(nothing)
@noinline k(i::Int) = f(i) isa U
const MF, MK = only(methods(f)), only(methods(k))
# (made without inferring it)
const IF, IK = [ccall(:jl_specializations_get_linfo, Ref{Core.MethodInstance}, (Any, Any, Any), m, Tuple{typeof(h),Int}, Core.svec())
                for (m, h) in ((MF, f), (MK, k))]
# the code valid now of an instance: `w` a session's (its result wide, or not a constant), `o` the output's; `+` with machine code
function kinds(mi::Core.MethodInstance, output)
    out = String[]
    isdefined(mi, :cache) || return "none"
    c = mi.cache
    while true
        if c.max_world == typemax(UInt) && c.owner === nothing
            push!(out, string(output(c) ? "o" : "w", c.specptr != C_NULL ? "+" : ""))
        end
        isdefined(c, :next) || return join(sort!(out), ",")
        c = c.next
    end
end
fkinds() = kinds(IF, c -> c.rettype === U)
kkinds() = kinds(IK, c -> isdefined(c, :rettype_const) && c.rettype_const === true)
run_them() = (F = Ref{Any}(f)[]; K = Ref{Any}(k)[]; string(Any[F(i).x for i in 1:6], " ", K(6)))
@generated function g(x::Int)
    # (a session's inference of `main`, in the build's script, runs this too: nothing to see there)
    Core.Compiler.closed_build() || return :(x + 1)
    b = (fkinds(), kkinds())
    r = run_them()
    Core.println(Core.stderr, "n246: generator: before f:", b[1], " k:", b[2], " after f:", fkinds(), " k:", kkinds(), " ran ", r)
    return :(x + 1)
end
const MIS = Core.MethodInstance[]
$(order == :before ? "Core.println(Core.stderr, \"n246: script: ran \", run_them(), \" f:\", fkinds(), \" k:\", kkinds())" : "")
@noinline function show1(a::U)
    v = a.x
    v isa Int ? print(Core.stdout, v) : v isa Float64 ? print(Core.stdout, v) : v isa UInt8 ? print(Core.stdout, Int(v)) :
    v isa Char ? print(Core.stdout, v) : v isa Int32 ? print(Core.stdout, Int(v)) : print(Core.stdout, "nothing")
    print(Core.stdout, " ")
end
# how many CodeInstances of Julia's own owner the image holds of each instance
function held(mi::Core.MethodInstance)
    n = 0
    isdefined(mi, :cache) || return n
    c = mi.cache
    while true
        c.owner === nothing && (n += 1)
        isdefined(c, :next) || return n
        c = c.next
    end
end
function @main(args::Vector{String})::Cint
    n = length(args) + 1
    $(order == :runs_first ? "s = g(n)" : "")
    for i in n:n+5
        show1(f(i))
    end
    print(Core.stdout, k(n) ? "true" : "false")
    $(order == :runs_first ? "" : "s = g(n)")
    print(Core.stdout, " "); print(Core.stdout, s)
    print(Core.stdout, " held")
    for mi in MIS
        print(Core.stdout, " "); print(Core.stdout, held(mi))
    end
    println(Core.stdout)
    return 0
end
push!(MIS, IF, IK)
"""
dir = mktempdir()
fails = String[]
Threads.@threads for order in [:before, :runs_first, :output_first]
    src, o, exe, tr = [joinpath(dir, string(order, x)) for x in (".jl", "-o.a", "", ".trace")]
    write(src, prog(order))
    log = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -t 1 -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no
        --trace-compile=$tr --trace-compile-timing --output-o $o --output-incremental=no --strip-ir --strip-metadata
        --experimental --trim=safe $DRIVER $src --output-exe true`); stdout = log, stderr = log))
    lines = split(String(take!(log)), '\n')
    bad(s) = push!(fails, "$order: $s")
    if p.exitcode != 0
        bad("the build failed (exit $(p.exitcode))"); foreach(l -> println("    ", first(l, 300)), lines); continue
    end
    said = filter(startswith("n246:"), lines)
    gen = filter(startswith("n246: generator:"), said)
    foreach(l -> println(order, ": ", l), said)
    length(gen) >= 1 || bad("the generator did not run in the build's process: the gate tests nothing")
    want = "Any[7, 2.5, 0x03, 'c', 9, nothing] true"
    all(l -> occursin("ran $want", l), said) || bad("the process computed another value than a session")
    for l in gen
        a = match(r"after f:(\S*) k:(\S*) ran", l)
        for (n, s) in (("f", a[1]), ("k", a[2]))
            "w+" in split(s, ',') || bad("the process ran `$n`, and no code of a session's rules has machine code: $s")
            "o+" in split(s, ',') && bad("the process compiled the output's code of `$n` for itself: $s")
        end
        order === :runs_first && l === gen[1] && occursin(r"before f:(?!none )\S*[o+]", l) && bad("the output's code of `f`, or machine code, was there before the generator ran it")
        order === :output_first && l === gen[1] && !occursin(r"before f:\S*o", l) && bad("the output's code of `f` was not there when the generator ran")
    end
    t = maximum(parse(Float64, m[1]) for m in (match(r"#=\s*([\d.]+) ms", l) for l in eachline(tr)) if m !== nothing; init = 0.0) / 1000
    println(order, ": the longest compilation of the build's process: ", round(t, digits = 1), " s")
    t > 10 && bad("a method took $(round(t, digits = 1)) s to compile in the build's process")
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    out = strip(read(ignorestatus(`sh -c "$exe 2>&1"`), String))
    println(order, ": binary: ", first(out, 300))
    out == "7 2.5 3 c 9 nothing true 2 held 1 1" || bad("the binary printed `$(first(out, 200))`, not `7 2.5 3 c 9 nothing true 2 held 1 1`")
end
rm(dir; recursive = true, force = true)
isempty(fails) || error("n246_build_two_roles: " * join(sort(fails), "; "))
println("n246_build_two_roles: OK")
