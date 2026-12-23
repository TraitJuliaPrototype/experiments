# m391-review (E-871): thread 0 holds interrupts for 12 s. sigint: `disable_sigint` around a long call (as packages do around foreign calls); init: `using` a
# package with a slow `__init__`; none: no hold. +alloc: the other threads allocate and drop 8 MB arrays meanwhile.
hook() = (ccall(:write, Cssize_t, (Cint, Cstring, Csize_t), 1, "hook\n", 5); nothing); precompile(hook, ()); atexit(hook)
busy(s) = (t = time(); while time() - t < s; GC.safepoint(); end)
work() = while true; a = Vector{UInt8}(undef, 8 << 20); fill!(a, 1); GC.safepoint(); end
f(c) = c == "none" ? busy(12) : c == "sigint" ? disable_sigint(() -> busy(12)) : Core.eval(Main, :(using SlowSpin))
ENV["SLOW"] = "12"; c = split(ARGS[1], "+"); precompile(busy, (Int,)); precompile(f, (String,)); precompile(work, ())
"alloc" in c && for i in 1:8; Threads.@spawn work(); end
println("ready"); flush(stdout); f(String(c[1])); println("over")
