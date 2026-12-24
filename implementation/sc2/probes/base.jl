# base.jl : what a build on the base does with definitions it has no text of. Each case: its inputs, then both builds and the run.
include("base-try.jl")
macro mk(n) esc(:(eval(Expr(:struct, false, $(QuoteNode(n)), Expr(:block, :(a::Int)))))) end
try_("madebymacro", ["@mk Made1", "main(args::Vector{String}) = (x = Made1(3); print(x.a); 0)"])
try_("typedglobal", ["scale::Int = 5", "main(args::Vector{String}) = (print(scale); 0)"])
write(joinpath(dir, "help.jl"), "helper(x) = 2x")
try_("included", ["include($(repr(joinpath(dir, "help.jl"))))", "main(args::Vector{String}) = (print(helper(length(args))); 0)"])
try_("redefined", ["struct Red\n a::Int\nend", "f(r::Red) = r.a", "struct Red\n a::Int\n b::Int\nend", "f(r::Red) = r.b", "main(args::Vector{String}) = (print(f(Red(1, 2))); 0)"])
