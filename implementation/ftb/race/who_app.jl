# The app of `who_build.jl` whose output's inference runs a generator that starts tasks and waits for them, on other threads
@generated function who_g(x::Int)
    Core.Compiler.closed_build() || return :(x)
    ts = who_tasks(100_000_000, 2000)
    while !all(istaskdone, ts); GC.safepoint(); ccall(:usleep, Cint, (Cuint,), 100); end
    Core.println(Core.stderr, "who: a generator's tasks compiled; failed: ", count(istaskfailed, ts), "; the build still in progress: ", Core.Compiler.closed_build())
    return :(x)
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, who_g(length(args)))
    return 0
end
