# n364 (finding 1060; compiler §2.4): what a dynamic call costs plain code whose site's cache answers it. All that is rare on its path (a miss, code to compile, a policy not read yet, the profiler, the compiler's build mode)
# is out of its frame, and the policy is one test of the code's flags. (1) instructions a call, over 600 call sites, by the processor's counter: v1.13.2 takes 275 (with the loop and the callee), the bound is 292; julia 52cd2771f3 takes 318. Without
# access to the counter it says so and passes. (2) the rare ways answer right: a site whose method's module changes its option, a site whose code ended, a call in an older world, the profiler.
# project: none
fails = 0; ok(c, what) = (c || (global fails += 1; println("WRONG ", what)); c)
f1(x) = x + 1
for i in 1:600; @eval @noinline function $(Symbol(:g, i))(n); s = 0; for i in 1:n; s = f1(Base.inferencebarrier(s)); end; s; end; end
all_(n) = for i in 1:600; getglobal(Main, Symbol(:g, i))(n); end
# perf_event_open(PERF_TYPE_HARDWARE, PERF_COUNT_HW_INSTRUCTIONS), of this thread, user code alone
function counter()
    a = zeros(UInt32, 32); a[2] = 128; a[3] = 1; a[11] = (1 << 5) | (1 << 6)       # size; config: instructions; exclude_kernel, exclude_hv
    GC.@preserve a ccall(:syscall, Clong, (Clong, Ptr{Cvoid}, Cint, Cint, Cint, Culong), 298, pointer(a), 0, -1, -1, 0)
end
ins(fd) = (r = Ref{UInt64}(0); ccall(:read, Cssize_t, (Cint, Ptr{UInt64}, Csize_t), fd, r, 8) == 8 || error("no count"); Int(r[]))
all_(100); fd = Sys.islinux() && Sys.ARCH === :x86_64 ? counter() : -1
if fd < 0; println("no access to the processor's counter: the instructions are not measured")
else
    GC.enable(false); a = ins(fd); all_(1000); b = ins(fd); all_(11000); c = ins(fd); GC.enable(true); per = ((c - b) - (b - a)) / 6e6
    println("instructions a call: ", round(per, digits = 1)); ok(per < 292, "a dynamic call takes $per instructions")
end
# (2)
h(x) = 1; ch(r) = h(r[]); const R = Ref{Any}(1); same(n) = (s = 0; for _ in 1:n; s += ch(R)::Int; end; s); w0 = Base.get_world_counter()
ok(Base.invokelatest(same, 5) == 5, "a site"); @eval h(x) = 2; ok(Base.invokelatest(same, 5) == 10, "after a definition"); ok(Base.invoke_in_world(w0, same, 5) == 5, "the same site in the older world"); @eval h(x::Int) = 3
ok(Base.invokelatest(same, 5) == 15, "after a method for the type"); Base.delete_method(which(h, (Int,))); ok(Base.invokelatest(same, 5) == 10, "after its deletion")
module P; q(x) = (x, 1); end; cq(r) = P.q(r[]); for _ in 1:3; cq(R); end; Core.eval(P, :(Base.Experimental.@compiler_options facts=true)); ok(cq(R) === (1, 1), "after the module's option"); @eval P q(x) = (x, 2); ok(Base.invokelatest(cq, R) === (1, 2), "and a definition")
e = IOBuffer(); run(pipeline(addenv(`$(Base.julia_cmd()) --startup-file=no -e 'hh(x) = x; hh(x::Int) = x; hh(x::String) = x; hh(x::Float64) = x; hh(x::Char) = x; g(r, n) = (for _ in 1:n; hh(r[]); end); g(Ref{Any}(1), 1000)'`, "JULIA_DISPATCH_PROFILE" => "1"); stdout = e, stderr = e))
m = match(r"\s(\d+)\s+Main\.hh\s.*?(\d+)/(\d+)/(\d+)/(\d+)", String(take!(e))); ok(m !== nothing && m[1] == "1000" && parse(Int, m[2]) >= 990, "the profiler counts the calls that a site answers: $(m === nothing ? "none" : m.match)")
println(fails == 0 ? "n364_a_dynamic_call_is_as_v1132s: OK" : "n364_a_dynamic_call_is_as_v1132s: FAILED: $fails"); fails == 0 || exit(1)
