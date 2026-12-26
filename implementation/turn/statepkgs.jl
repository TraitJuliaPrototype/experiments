# The generated packages' public functions state their results (rule 5), written from the check's own proposals (stated.jl).     julia --project=<env that has them> statepkgs.jl <package's file>
using TraitWorld
include(joinpath(@__DIR__, "stated.jl"))
f = ARGS[1]; text = read(f, String)
for _ in 1:4
    global text
    e = try (Base.with_logger(() -> include_string(Main, text), Base.CoreLogging.NullLogger()); nothing) catch e; _root(e) end
    e === nothing && break
    new, n = write_stated(text, _faults(e))
    n == 0 && break
    text = new
end
text == read(f, String) || (write(f, text); println("stated: ", basename(f)))
