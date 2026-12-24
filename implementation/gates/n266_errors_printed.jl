# Gate (findings 737, 738, stage err): the binary of `make_executable` ends an error in one line on stderr and exit 1, with the frames when asked for;
# prints what the session prints in a handler; prints log messages; keeps an exit code and `nothing`.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n266_errors_printed.jl     (one build)
using TraitWorld
dir = mktempdir(); src = joinpath(dir, "prog.jl")
write(src, """
struct Said <: Exception; n::Int; end
Base.showerror(io::IO, e::Said) = print(io, "said ", e.n)
struct Holds <: Exception; x::Any; end
struct Secret; key::String; end
struct Odd <: Exception; msg::String; what::Any; end
Base.showerror(io::IO, e::Odd) = print(io, "odd ", uppercase(join(e.what)))
@noinline work(k::String, xs::Vector{Float64}) = k == "file" ? ncodeunits(read("none.csv", String)) : k == "arg" ? throw(ArgumentError("no column \\"conc\\"")) : k == "said" ? throw(Said(3)) :
    k == "holds" ? throw(Holds(Secret("s3cret"))) : k == "odd" ? throw(Odd("the message", Any["x"])) : k == "key" ? Dict("a" => 1)[k] : k == "bounds" ? Int(xs[7]) : k == "text" ? throw("a text") : k == "seven" ? 7 : 0
function main(args::Vector{String})
    args[1] == "handled" || return work(args[1], [1.0, 2.0])
    try work(args[2], [1.0, 2.0]) catch e
        @error "it failed" exception = e n = 3
        println(stderr, "prog: ", sprint(showerror, e)); return 2
    end
    @info "it worked"
    return 0
end
""")
include(src)
bad = String[]; must(what, ok) = ok || push!(bad, what)
exe = make_executable(main, joinpath(dir, "prog"))
run_of(as...; env = ()) = (e = IOBuffer(); p = run(pipeline(ignorestatus(addenv(Cmd(`$exe $as`; dir), env...)); stdout = e, stderr = e)); (String(take!(e)), p.exitcode))
for (as, want, code) in ((("file",), "ERROR: SystemError: opening file \"none.csv\": No such file or directory\n", 1), (("arg",), "ERROR: ArgumentError: no column \"conc\"\n", 1),
        ((), "ERROR: BoundsError: attempt to access 0-element Vector{String} at index [1]\n", 1), (("said",), "ERROR: said 3\n", 1), (("key",), "ERROR: KeyError: key \"key\" not found\n", 1),
        (("holds",), "ERROR: Holds(Secret(…))\n", 1), (("odd",), "ERROR: Odd: the message\n", 1), (("text",), "ERROR: \"a text\"\n", 1), (("bounds",), "ERROR: BoundsError: attempt to access 2-element Vector{Float64} at index [7]\n", 1),
        (("seven",), "", 7), (("ok",), "", 0), (("handled", "ok"), "Info: it worked\n", 0),
        (("handled", "arg"), "Error: it failed (exception = ArgumentError: no column \"conc\", n = 3)\nprog: ArgumentError: no column \"conc\"\n", 2))
    got = run_of(as...); must("$as: $got, not $((want, code))", got == (want, code))
end
s, c = run_of("arg"; env = ("JULIA_BACKTRACE" => "1",)); must("the frames when asked for: $s", c == 1 && startswith(s, "ERROR: ArgumentError: no column \"conc\"\n") && count("\n", s) > 2 && contains(s, "work"))
isempty(bad) || (foreach(println, bad); println("n266: FAILED"); exit(1))
println("n266: OK")
