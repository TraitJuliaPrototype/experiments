using Traits
busy(t) = (t0 = time(); while time() - t0 < t; end; nothing)
busy(0.0)
const GO = Threads.Atomic{Int}(0)
case() = (GO[] = 1; a = Threads.threadid(); for i in 1:400; sleep(0.001); Threads.threadid() != a && break; end; 3)
t = Threads.@spawn case()
while GO[] == 0; end
u = Threads.@spawn busy(0.3)
busy(0.05)
r = fetch(t)
s = Threads.Atomic{Int}(0)
Threads.@threads for i in 1:64
    f = eval(:(x -> x + $i)); Base.invokelatest(f, 1); Threads.atomic_add!(s, 1)
end
println("RESULT ", r == 3 && s[] == 64)
