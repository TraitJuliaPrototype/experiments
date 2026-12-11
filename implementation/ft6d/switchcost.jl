# The cost of jl_switch's net (compiler §10.4: a task switch refused while the task holds a runtime lock): two tasks that
# yield to each other n times on one thread; the minimum of 7 runs, in ns per switch. Run on the build before the net and
# on the build with it, on the same node: julia -t 1 switchcost.jl
function pingpong(n)
    t = @task for i in 1:n; yield(); end
    schedule(t)
    for i in 1:n; yield(); end
    wait(t)
end
pingpong(1000)
n = 1_000_000
ts = [(@elapsed pingpong(n)) for _ in 1:7]
println("ns per switch, min of 7: ", round(minimum(ts) / (2n) * 1e9; digits = 1), "  (all: ", join(round.(ts / (2n) * 1e9; digits = 1), " "), ")")
