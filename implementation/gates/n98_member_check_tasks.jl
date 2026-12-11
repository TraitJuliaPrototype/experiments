# Gate (compiler §10.4: a check in progress is the task's state; the library's kept answers): several tasks on several
# threads reach the first use of the same members together. The library's check of a member runs in one task; another
# task that reaches the member while it runs waits for its answer. Only the task's own check reaching its member again is
# a recursion. Where the in-progress mark was the table's, not the task's, a second task raised "the check of … reaches
# … again" (the forks' session check, CSV's threaded conversion of pooled columns). Four tasks, 40 members each, after a
# barrier; in a child process with four threads, three times.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n98_member_check_tasks.jl
const CHILD = raw"""
using TraitWorld
@trait Sized98 begin
    sz98(x::Sized98)::Int
end
struct W98{P}; x::Int; end
sz98(w::W98) = w.x
@implement Sized98 W98{P} where {P}
twice98(x::Sized98) = 2 * sz98(x)
const GO = Threads.Atomic{Bool}(false)
function work()
    while !GO[]; end
    s = 0
    for i in 1:40
        s += Base.invokelatest(twice98, W98{Val{i}}(1))
    end
    return s
end
ts = [Threads.@spawn(try work() catch e; e end) for _ in 1:4]
GO[] = true
rs = fetch.(ts)
println("RESULT ", all(==(80), rs), " ", [r isa Exception ? sprint(showerror, r)[1:min(end, 160)] : r for r in rs])
"""
proj = dirname(Base.active_project())
for run in 1:3
    out = read(ignorestatus(`$(Base.julia_cmd()) --startup-file=no -t 4,0 --project=$proj -e $CHILD`), String)
    m = match(r"RESULT (\w+) (.*)", out)
    println("  run $run: ", m === nothing ? last(out, 600) : m.match)
    @assert m !== nothing && m[1] == "true" "run $run: every task gets every member's answer: $(last(out, 1500))"
end
println("n98_member_check_tasks: OK")
