# Gate (compiler §7.6, C-192; facts §2.1, G1): a closed build asserts or refuses a member's result where the member's
# body is inlined with more than one return, as where it is not inlined, so a binary never differs from its session
# unannounced. A plain build (the n99 driver) of each program, its verifier's output read, the binary linked and run
# with no argument and with one, each output compared with the session's:
# - multi.jl: a member by use of `IO` whose `write` returns "one" or an `Int` (wider than `write(io::IO, ::UInt8)::Int`):
#   the verifier names `write(::S, ::UInt8)` as asserted; with one argument the binary prints the session's output or
#   raises the assertion's `TypeError`, never another value; with none, the session's output;
# - callable.jl: a function known only as `Callable{Tuple{Float64}, Float64}` whose body returns 1 or 2.0: the build
#   branches over the signature's members and checks the result as a box's call does; with one argument the session
#   raises the box's `TypeError`, and so does the binary; with none, the session's output.
# And the build's check of each program in this session (`Compiler.closed_check`): no φ of any code it makes joins a
# value of a type disjoint from the φ's. The programs: ../c192/prog/{multi,callable}.jl.
#     julia n118_build_inlined_branch.jl
const J = joinpath(Sys.BINDIR, Base.julia_exename())
const TREE = normpath(joinpath(Sys.BINDIR, "..", ".."))
const DRIVER = joinpath(TREE, "test", "trimming", "juliac-buildscript.jl")
const LIB = normpath(joinpath(Sys.BINDIR, "..", "lib"))
const PROGS = let p = joinpath(@__DIR__, "..", "c192", "prog"); isdir(p) ? p : joinpath(@__DIR__, "..", "prog") end
const CC = Base.Compiler
dir = mktempdir()
function build(name)
    o = joinpath(dir, "$name-o.a"); exe = joinpath(dir, name)
    out = IOBuffer()
    p = run(pipeline(ignorestatus(`$J -J $(joinpath(LIB, "julia", "sys.so")) --startup-file=no --history-file=no --output-o $o
                                   --output-incremental=no --strip-ir --strip-metadata --experimental --trim=safe $DRIVER
                                   $(joinpath(PROGS, "$name.jl")) --output-exe true`); stdout = out, stderr = out))
    log = String(take!(out))
    p.exitcode == 0 || return p.exitcode, log, nothing
    flags = split(readchomp(`$J --startup-file=no $(joinpath(Sys.BINDIR, Base.DATAROOTDIR, "julia", "julia-config.jl")) --ldflags --ldlibs`))
    run(`cc -o $exe -Wl,--whole-archive $o -Wl,--no-whole-archive -lm -L$LIB -L$(joinpath(LIB, "julia"))
         -Wl,-rpath,$LIB -Wl,-rpath,$(joinpath(LIB, "julia")) $flags -ljulia-internal`)
    return 0, log, exe
end
oneline(s) = strip(replace(s, r"\s+" => " "))
function runbin(exe, args)
    o = joinpath(dir, "out")
    p = run(pipeline(ignorestatus(`$exe $args`); stdout = o, stderr = o))
    return p.exitcode, read(o, String)
end
function session(name, args)
    o = joinpath(dir, "sout")
    code = "include(\"$(joinpath(PROGS, "$name.jl"))\"); exit(main(String[$(join(repr.(args), ", "))]))"
    p = run(pipeline(ignorestatus(`$J --startup-file=no -e $code`); stdout = o, stderr = o))
    return p.exitcode, read(o, String)
end
# the build's check in this session: the φs of its codes that join a value of a type disjoint from the φ's
function valtype(src, v)
    v isa Core.SSAValue && return CC.widenconst(src.ssavaluetypes[v.id])
    v isa Core.Argument && return src.slottypes isa Vector && v.n <= length(src.slottypes) ? CC.widenconst(src.slottypes[v.n]) : Any
    v isa QuoteNode && return Core.Typeof(v.value)
    v isa GlobalRef && return isconst(v.mod, v.name) ? Core.Typeof(getglobal(v.mod, v.name)) : Any
    return Core.Typeof(v)
end
function check_phis(name)
    M = Module(Symbol(name, :118))
    Base.include(M, joinpath(PROGS, "$name.jl"))
    f = getglobal(M, :main)
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), Vector{String}}, 1, Base.get_world_counter()))::Core.MethodMatch)
    world = Base.get_world_counter()
    keep = CC.ClosedCheck(nothing)
    out = Any[]
    try
        CC.closed_check(Any[mi], world, nothing; keep)
        for ci in keep.codes
            src = ci.inferred
            src isa Core.CodeInfo || continue
            for (i, st) in enumerate(src.code)
                st isa Core.PhiNode || continue
                PT = CC.widenconst(src.ssavaluetypes[i])
                for k in 1:length(st.values)
                    isassigned(st.values, k) || continue
                    vt = valtype(src, st.values[k])
                    CC.hasintersect(vt, PT) || push!(out, (CC.get_ci_mi(ci), i, PT, st.values[k], vt))
                end
            end
        end
    finally
        CC.closed_drop!(keep, world)
    end
    return out
end
show_log(name, rc, log) = (println(name, ": build exit ", rc); foreach(l -> occursin(r"Trim verify", l) && println("    ", first(l, 300)), split(log, '\n')))
# a binary agrees with its session: the same output, or the session's assertion's `TypeError` where the session raises
# it, or the build's assertion where the verifier named the result asserted (announced)
function agrees(bin, ses; asserted::Bool)
    b, s = oneline(bin[2]), oneline(ses[2])
    bin[1] == 0 && ses[1] == 0 && b == s && return true
    bin[1] != 0 && occursin("TypeError", b) && (asserted || (ses[1] != 0 && occursin("TypeError", s))) && return true
    return false
end
failures = String[]

# multi.jl
rc, log, exe = build("multi"); show_log("multi", rc, log)
rc == 0 && exe !== nothing || push!(failures, "multi: the build fails")
named = occursin(r"`write\(::.*S, ::UInt8\)` returns Union\{Int64, String\}, which the build cannot show within Int64", log)
named || push!(failures, "multi: the verifier does not name `write(::S, ::UInt8)` as asserted")
if exe !== nothing
    for args in (String[], ["a"])
        bin = runbin(exe, args); ses = session("multi", args)
        println("    ", length(args), " argument(s): binary exit ", bin[1], " \"", first(oneline(bin[2]), 120), "\"; session exit ",
                ses[1], " \"", first(oneline(ses[2]), 120), "\"")
        agrees(bin, ses; asserted = named) || push!(failures, "multi with $(length(args)) argument(s): the binary differs from the session unannounced")
    end
end
d = check_phis("multi"); println("    the check's φs joining a disjoint value: ", length(d))
isempty(d) || push!(failures, "multi: the build's check joins a value of a type disjoint from its φ's: $(first(d, 3))")

# callable.jl
rc, log, exe = build("callable"); show_log("callable", rc, log)
rc == 0 && exe !== nothing || push!(failures, "callable: the build fails")
if exe !== nothing
    for args in (String[], ["a"])
        bin = runbin(exe, args); ses = session("callable", args)
        println("    ", length(args), " argument(s): binary exit ", bin[1], " \"", first(oneline(bin[2]), 120), "\"; session exit ",
                ses[1], " \"", first(oneline(ses[2]), 120), "\"")
        agrees(bin, ses; asserted = false) || push!(failures, "callable with $(length(args)) argument(s): the binary differs from the session")
    end
end
d = check_phis("callable"); println("    the check's φs joining a disjoint value: ", length(d))
isempty(d) || push!(failures, "callable: the build's check joins a value of a type disjoint from its φ's: $(first(d, 3))")

foreach(f -> println("FAILED: ", f), failures)
@assert isempty(failures) "n118: $(length(failures)) failure(s)"
println("n118_build_inlined_branch: OK")
