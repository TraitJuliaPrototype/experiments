# the reviewer's packages (../engrev/cases/), as modules of one process: load_case(c) defines A, B and C in a module `Case_<c>` of Main and gives it, or the refusal
using TraitWorld
const CASES = joinpath(@__DIR__, "..", "engrev", "cases")
unwrapped(e) = e isa LoadError ? unwrapped(e.error) : e
# the packages' text, each `using A` as the sibling module's; `ps`: which
function case_text(c, ps = ("A", "B", "C"))
    s = ""
    for p in ps
        f = joinpath(CASES, c, p * ".jl"); isfile(f) || continue
        t = replace(read(f, String), r"^using TraitWorld, (.*)$"m => m -> "using TraitWorld, " * join(string.("..", split(m[19:end], ", ")), ", "))
        s *= replace(t, r"^\"[^\"]*\"\n(?=module)" => "") * "\n"
    end
    return s
end
said = String[]                     # what the checks said
function load_case(c)
    M = Core.eval(Main, :(module $(Symbol(:Case_, c)) end))
    logs = Base.CoreLogging.SimpleLogger(IOBuffer(), Base.CoreLogging.Info)
    e = Base.with_logger(logs) do
        try Base.include_string(M, case_text(c), c); nothing catch e; unwrapped(e) end
    end
    push!(said, String(take!(logs.stream)))
    return e === nothing ? M : e
end
# the program: its `main`, in a module beside its packages
function program(M, c)
    P = Core.eval(M, :(module Prog end))
    t = replace(read(joinpath(CASES, c, "prog.jl"), String), r"^using (.*)$"m => m -> "using " * join(string.("..", split(m[7:end], ", ")), ", "), "(@main)" => "main")
    Base.include_string(P, t, c)
    return Base.invokelatest(getglobal, P, :main)
end
# ... and as packages of their own, `WideA`, `WideB`, `WideC`, in an environment beside the active project: said_by(c, code) runs `code` in a process that loads them, and gives whether
# it succeeded and what it printed
const PKGS = mktempdir(); const PDEPOT = mktempdir()
const NAMES = r"\b(A|B|C)\b"
named(c, t) = replace(t, NAMES => n -> uppercasefirst(c) * n)
function said_by(c, code)
    for p in ("A", "B", "C")
        f = joinpath(CASES, c, p * ".jl"); isfile(f) || continue
        n = uppercasefirst(c) * p; mkpath(joinpath(PKGS, n, "src")); write(joinpath(PKGS, n, "src", n * ".jl"), named(c, replace(read(f, String), r"^\"[^\"]*\"\n(?=module)" => "")))
    end
    write(joinpath(PKGS, c * ".jl"), named(c, read(joinpath(CASES, c, "prog.jl"), String)))
    b = IOBuffer()
    p = run(pipeline(ignorestatus(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e $(replace(named(c, code), "PROG" => repr(joinpath(PKGS, c * ".jl"))))`,
        "JULIA_LOAD_PATH" => join(["@"; PKGS; filter(isdir, LOAD_PATH); "@stdlib"], ":"), "JULIA_DEPOT_PATH" => join([PDEPOT; DEPOT_PATH], ":"))); stdout = b, stderr = b))
    s = String(take!(b)); println("## ", c, ": ", code, "\n", first(s, 1500), "\n")
    return success(p), s
end
