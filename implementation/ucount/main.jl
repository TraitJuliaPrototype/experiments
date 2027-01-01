# see walk.jl
const WFILE, OUT = ARGS[1], ARGS[2]
const HEAD, WORK = split(read(WFILE, String), "#--- work\n")
include_string(Main, HEAD, basename(WFILE))
Walk.walk()                                  # the walker's own code is compiled before the first count
const BEFORE = Walk.walk()
include_string(Main, WORK, basename(WFILE))
const AFTER = Walk.walk()
Walk.write_(OUT, BEFORE, AFTER)
println("done: ", length(BEFORE), " instances with a named type variable after `using`, ", length(AFTER), " after the work")
