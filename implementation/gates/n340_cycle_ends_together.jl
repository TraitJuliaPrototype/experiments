# n340 (finding 1042; compiler §3.2): code that used the result of a member of its own inference cycle ends when that member's code ends. Inference has no code for a member that is still
# in progress; a lookup or an `invoke` then named the member's method alone, and an edge to a method leads to no code. v1.13.2 has the fault: an old answer, or an integer read from a value of
# another type. Two programs of the random test (../cycle/cyc.jl, seeds 131 and 99): one in a session, one whose leaf gets a method before the image with the cycle is loaded.
include(joinpath(@__DIR__, "util.jl"))
bad = 0; ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || (global bad += 1); c)
leaf1(n) = 1; leaf2(n) = 2
@noinline m1(n::Integer) = n == 0 ? leaf1(n) : m2((n::Int) - 1)
m2(@nospecialize(n)) = n == 0 ? leaf2(n) : m1(n - 1)
for f in (m1, m2), k in (0, 1, 3, 7); f(k); end
leaf1(n) = "new"
left = [ci for ci in all_cis(m2) if ci.max_world == typemax(UInt) && ci.rettype === Int]
ok(isempty(left), "a session, the leaf defined again: code that says the result is an Int still holds: $(length(left)), right: 0"); x = Any[Base.invokelatest(m2, k) for k in (1, 3, 7)]; println("      its answers: $x")
mktempdir() do dir
    L = """module Leaves340\nleaf1(n) = 1; leaf2(n) = 2\nend"""
    C = """module Cycle340\nusing Leaves340: leaf1, leaf2
        @noinline m1(n::Integer) = n == 0 ? leaf1(n) : m2(n - 1); m2(n) = n == 0 ? 2 : (Base.promote_op(m3, Int); m3(n - 1)); @noinline m3(@nospecialize(n)) = n == 0 ? leaf1(n) : m1(n - 1)
        r1(n) = n == 0 ? 1 : r2(n - 1); @noinline r2(n) = n == 0 ? 2 : (n > 2 ? r6((n::Int) - 1) : r3((n::Int) - 1)); @noinline r3(n, r...) = n == 0 ? leaf2(n) : r4((n::Int) - 1)
        r4(n, r...) = n == 0 ? leaf1(n) : (x = r5(n - 1); x isa Int ? x + 1 : x); @noinline r5(@nospecialize(n)) = n == 0 ? 5 : (Base.promote_op(r6, Int); r6(n - 1)); @noinline r6(@nospecialize(n)) = n == 0 ? leaf2(n) : r1(n - 1)
        for f in (r1, r2, r3, r4, r5, r6), k in (0, 1, 3, 7); f(k); end
        for f in (m1, m2, m3), k in (0, 1, 3, 7); f(k); end\nend"""
    B = """module Change340\nusing Leaves340\nLeaves340.leaf1(n::Integer) = :new\nend"""
    for (n, s) in (("Leaves340", L), ("Cycle340", C), ("Change340", B)); mkpath(joinpath(dir, n, "src")); write(joinpath(dir, n, "src", "$n.jl"), s)
        write(joinpath(dir, n, "Project.toml"), "name = \"$n\"\nuuid = \"00000000-0000-0000-0340-00000000000$(length(n))\"\n" * (n == "Leaves340" ? "" : "[deps]\nLeaves340 = \"00000000-0000-0000-0340-000000000009\"\n")); end
    ask = "for f in (C.r1, C.r2, C.r3, C.r4, C.r5, C.r6, C.m1, C.m2, C.m3), k in (0, 1, 3, 7); println(try; repr(Base.invokelatest(f, k)); catch e; typeof(e); end); end"
    for s in (isdefined(Base.Compiler, :ci_policy_facts) ? (`--compile-by-facts=no`, `--compile-by-facts=all`) : (``,))
        run_(pre, e) = readlines(addenv(`$(joinpath(Sys.BINDIR, "julia")) --startup-file=no $s $pre -e $e`, "JULIA_LOAD_PATH" => "$dir:@stdlib", "JULIA_DEPOT_PATH" => join([joinpath(dir, "depot"); DEPOT_PATH; ""], ':')))
        run_(``, "using Cycle340"); run_(``, "using Change340")
        a = run_(``, "using Change340, Cycle340; const C = Cycle340; " * ask); r = run_(`--compiled-modules=no`, "using Change340, Cycle340; const C = Cycle340; " * ask)
        ok(length(a) == 36 && a == r, "an image, the leaf's method loaded first, $(s): $(count(i -> a[i] != r[i], 1:min(length(a), length(r)))) of $(length(r)) answers differ from those without an image")
    end
end
bad == 0 ? println("PASS") : (println("FAIL: $bad"); exit(1))
