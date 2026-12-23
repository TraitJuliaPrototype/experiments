# The program of a trimmed build with `who.jl`: the app WHO_APP, and tasks of the build's process that compile. Those of the script end
# before the output is compiled: Julia waits until no task runs (`jl_task_wait_empty`, `jl_write_compiler_output`). So other threads
# compile while an output is inferred only where its inference starts them: a generator's, `who_app.jl`.
include("who.jl")
@noinline who_tiny(::Val{N}) where {N} = N + 1
who_tasks(from, n) = [Threads.@spawn(for i in 1:n; Base.invokelatest(who_tiny, Val(from * k + i)); GC.safepoint(); end) for k in 1:Threads.nthreads()-1]
who_tasks(1_000_000, 1000)
include(ENV["WHO_APP"])
