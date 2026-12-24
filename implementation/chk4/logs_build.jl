# `@info` in a package in `@enforce_fully_typed`: in a session, and in a closed build.
#     one.sh logs_build.jl s;   one.sh logs_build.jl b <path of the program to make>
using TraitWorld
module Logs
using TraitWorld
@enforce_fully_typed @trait_module
export twice
function twice(x::Int)::Int
    @info "doubling" x
    return 2x
end
end
main(args::Vector{String}) = (println(Core.stdout, Logs.twice(21)); 0)
if isempty(ARGS)      # (a build includes this file again: what follows is the session's)
    main(String[])
else
    make_executable(main, ARGS[1])
    r = run(ignorestatus(`$(ARGS[1])`)); println("the program: exit ", r.exitcode)
end
