# The program of a trimmed build with `who.jl`: the app WHO_APP, and tasks of the build's process that compile while its output is inferred
include("who.jl")
@noinline who_tiny(::Val{N}) where {N} = N + 1
for k in 1:Threads.nthreads()-1
    Threads.@spawn(begin
        i = 1_000_000k
        while i < 1_000_000k + 100_000; Base.invokelatest(who_tiny, Val(i += 1)); GC.safepoint(); end
    end)
end
include(ENV["WHO_APP"])
