# Gate (stage quick, E-978; traits §16): `make_executable(main, path; quick = true)` writes, in seconds and without a C compiler,
# a program that ends as the trimmed one does.
# - definitions given as a session, one function defined twice: the program holds the last definition, and what is edited after
#   the build arrives with the next;
# - arguments with spaces, quotes and a leading `-`, exit codes, `exit`, an uncaught error, what a struct prints;
# - what `main` calls, down to the stream it prints to, is not compiled when it runs (`--trace-compile`): the trace of a run is
#   that of a run whose `main` does nothing (what loading the library compiles), with a control that a trace sees it;
# - a program that is not fully typed runs, and the build says that one without `quick` refuses it, which it does;
# - a program in a file changed since the session included it: the build says that the check saw the earlier text;
# - a program that is a package, the same, changed after the session loaded it;
# - with `bundle = true` it runs, moved, in an empty environment, and every library it maps is the bundle's or the system's.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n271_a_quick_binary.jl
using Test, TraitWorld
const dir = mktempdir()
const inputs = [
    "using TraitWorld",
    "struct Dose\n    mg::Float64\n    name::String\nend",
    "@trait Drug begin\n    dose(d::Drug)::Dose\nend",
    "struct Aspirin end",
    "@implement Drug Aspirin begin\n    dose(::Aspirin) = Dose(500.0, \"aspirin\")\nend",
    "factor(x::Float64) = 1 * x",
    "\"the dose times a factor\"\nfactor(x::Float64) = 2 * x",
    """
    function main(args::Vector{String})
        k = isempty(args) ? "none" : args[1]
        k == "args" && foreach(a -> println('[', a, ']'), args)
        k == "code" && return 7
        k == "exit" && exit(3)
        k == "error" && error("this went wrong")
        k == "dose" && println(dose(Aspirin()), " ", factor(dose(Aspirin()).mg))
        return 0
    end""",
    # (not fully typed: `stdin` is known as an `IO` only)
    "loose(args::Vector{String}) = (println(uppercase(readline(stdin))); 0)"]
define(text) = include_string(Main, text, "REPL[1]")
foreach(define, inputs)
# the program's output, its error output and its code
function ran(cmd; input = devnull)
    out, err = IOBuffer(), IOBuffer()
    p = run(pipeline(ignorestatus(cmd); stdin = input, stdout = out, stderr = err))
    return String(take!(out)), String(take!(err)), p.exitcode
end
quick(f, name; kw...) = Base.invokelatest(make_executable, f, joinpath(dir, name); quick = true, session = inputs, kw...)

@testset "n271: a quick binary" begin
    exe = @test_logs (:info, r"^pills is written in .* s, for the work") withenv(() -> quick(main, "pills"), "CC" => "/nonexistent/cc")
    odd = ["args", "a b", "it's", "\"q\"", "\$HOME", "--version", "-e", "", "*"]
    @test ran(`$exe $odd`) == (join(("[$a]\n" for a in odd)), "", 0)
    @test ran(`$exe code`) == ("", "", 7)
    @test ran(`$exe exit`) == ("", "", 3)
    out, err, code = ran(`$exe error`)
    @test (out, err, code) == ("", "ERROR: this went wrong\n", 1)
    @test contains(ran(addenv(`$exe error`, "JULIA_BACKTRACE" => "1"))[2], r"^ERROR: this went wrong\n.*error at"s)
    @test ran(`$exe dose`) == ("Dose(500.0, \"aspirin\") 1000.0\n", "", 0)

    # nothing that `main` calls is compiled
    function trace(program, args...)
        t = joinpath(dir, "traced")
        write(t, replace(read(program, String), "--startup-file=no" => "--startup-file=no --trace-compile=$(joinpath(dir, "trace"))"))
        chmod(t, 0o755); rm(joinpath(dir, "trace"); force = true)
        @test ran(`$t $args`)[3] == 0
        # (Julia makes the file at the first instance compiled: where there is none, nothing was)
        return isfile(joinpath(dir, "trace")) ? Set(eachline(joinpath(dir, "trace"))) : Set{String}()
    end
    @test setdiff(trace(exe, "dose"), trace(exe)) == Set{String}()
    write(joinpath(dir, "control"), replace(read(exe, String), r"\"\$here\"/\S+" => "-e 'println(sum(big, [0x01, 0x02]))'"))
    @test any(contains("println"), trace(joinpath(dir, "control")))

    # an edit
    push!(inputs, "factor(x::Float64) = 3 * x"); define(last(inputs))
    @test ran(`$(@test_logs (:info,) quick(main, "pills")) dose`)[1] == "Dose(500.0, \"aspirin\") 1500.0\n"

    # not fully typed
    exe = @test_logs (:info,) (:warn, r"^loose runs, but is not fully typed: without `quick`, a build refuses") quick(loose, "loose")
    @test ran(`$exe`; input = IOBuffer("abc\n"))[1] == "ABC\n"
    @test_throws TraitWorld.BuildError Base.invokelatest(make_executable, loose, joinpath(dir, "loose2"); session = inputs)

    # a file, changed after the session included it
    file = joinpath(dir, "program.jl")
    write(file, "greet(args::Vector{String}) = (println(\"hello\"); 0)")
    include(file)
    @test ran(`$(@test_logs (:info,) quick(greet, "greet"))`)[1] == "hello\n"
    write(file, "greet(args::Vector{String}) = (println(\"goodbye\"); 0)"); touch(file)
    exe = @test_logs (:info,) (:warn, r"program\.jl as now on disk") quick(greet, "greet")
    @test ran(`$exe`)[1] == "goodbye\n"

    # a package, changed after the session loaded it
    tool = joinpath(dir, "packages", "Tool")
    mkpath(joinpath(tool, "src"))
    write(joinpath(tool, "Project.toml"), "name = \"Tool\"\nuuid = \"0b2f6c52-6a51-4d0a-8f0c-1d2f3a4b5c71\"\nversion = \"0.1.0\"\n[deps]\nTraitWorld = \"$(Base.PkgId(TraitWorld).uuid)\"\n")
    source(text) = write(joinpath(tool, "src", "Tool.jl"), "module Tool\nusing TraitWorld\nmain(args::Vector{String}) = (println(\"$text\"); 0)\nend\n")
    source("one"); push!(LOAD_PATH, joinpath(dir, "packages"))
    Tool = Base.require(Main, :Tool)
    main2 = Base.invokelatest(getglobal, Tool, :main)
    @test ran(`$(@test_logs (:info,) match_mode = :any quick(main2, "tool"))`)[1] == "one\n"
    source("two")
    exe = @test_logs (:warn, r"tool holds Tool as now on disk") match_mode = :any quick(main2, "tool")
    @test ran(`$exe`)[1] == "two\n"

    # a directory to give away
    @test_logs (:info, r"holds bin/given and all it uses") (:info,) quick(main, "given"; bundle = true) == joinpath(dir, "given", "bin", "given")
    root = joinpath(mktempdir(), "moved")
    mv(joinpath(dir, "given"), root)
    out, err, code = ran(setenv(`$(joinpath(root, "bin", "given")) dose`, ["PATH=/usr/bin:/bin", "LC_ALL=C.UTF-8", "LD_DEBUG=files"]))
    @test out == "Dose(500.0, \"aspirin\") 1500.0\n" && code == 0
    mapped = [m[1] for m in eachmatch(r"calling init: (\S+)", err)]
    system(l) = basename(l) in (TraitWorld._SYSTEM_LIBRARIES..., "libstdc++.so.6", "libtinfo.so.6", "libselinux.so.1", "libcap.so.2", "libpcre2-8.so.0", "libacl.so.1", "libattr.so.1") || startswith(basename(l), "libnss_")
    @test length(mapped) > 10
    @test filter(l -> !startswith(normpath(l), root) && !system(l), mapped) == String[]
end
println("n271_a_quick_binary: OK")
