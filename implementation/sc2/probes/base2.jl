# base2.jl : on the base: a method of Base's function for the program's own type, typed at the prompt; is it in the program?
include("base-try.jl")
try_("extended", ["struct Own\n a::Int\nend", "Base.show(io::IO, o::Own) = print(io, \"<own \", o.a, \">\")", "main(args::Vector{String}) = (println(Own(3)); 0)"])
try_("failed", ["const LIMIT = undefinedthing()", "const LIMIT = 3", "main(args::Vector{String}) = (print(LIMIT); 0)"])
try_("fallback", ["scale(x::Int) = 2x", "@eval \$(Symbol(\"help\", \"er\"))(x::Int) = 3x", "main(args::Vector{String}) = (print(try helper(1) catch; scale(1) end); 0)"])
