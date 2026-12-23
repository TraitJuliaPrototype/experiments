# w352-review (E-713): the values a compiled top-level block gives, with collections around its compile. `gcblocks.jl <way> <N>`
#   fail    each block uses a member that fails (its block is inferred again) and one that passes
#   pass    only the passing member (nothing is inferred again)
#   plain   no member at all, beside the library
using RP
using RP: run0, run1, nspf, nspg
const way = ARGS[1]; const N = parse(Int, get(ARGS, 2, "200"))
two(x) = 2
bad = 0; shown = 0
for k in 1:N
    ex = way == "fail" ? :(let s = 0; for j in 1:3; s += j; end; GC.gc(false); (s, run1(nspf, Val($k)), run1(nspg, Val($k))); end) :
         way == "pass" ? :(let s = 0; for j in 1:3; s += j; end; GC.gc(false); (s, "raised Impl", run1(nspg, Val($k))); end) :
                         :(let s = 0; for j in 1:3; s += j; end; GC.gc(false); (s, "raised Impl", run1(two, Val($k))); end)
    r = Core.eval(Main, ex)
    ok = r[1] == 6 && r[2] isa String && startswith(r[2], "raised Impl") && r[3] == "2"
    ok && continue
    global bad += 1
    if bad <= 3; println("gcblocks: ", way, ": WRONG at ", k, ": ", repr(r)); end
end
println("gcblocks: ", way, ": ", N, " blocks, wrong ", bad)
