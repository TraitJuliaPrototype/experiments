# n339 (finding 996; compiler §3.2): plain code whose recursion into its own instance's signature is no fact does not rest on facts. The recursion is recorded by its lookup, which can name
# the match by its method alone; so a recorded lookup is judged at the call's own signature. The case in Base: `isdir(path...) = isdir(stat(path...))` at `Any`. The code must end when a method of the call comes; and it must not say it rests on facts only.
include(joinpath(@__DIR__, "util.jl"))
const I = Base.Compiler.NativeInterpreter(Base.get_world_counter(); facts = false)
bad = 0; ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || (global bad += 1); c)
deep(c) = c.flags & 0x10 != 0
infer(f, T) = (m = which(f, T); mi = Base.Compiler.specialize_method(m, Tuple{typeof(f), T.parameters...}, Core.svec()); Base.Compiler.typeinf_ext(I, mi, Base.Compiler.SOURCE_MODE_ABI))
@noinline same(x)::Int = Base.inferencebarrier(x) isa Int ? x : same(Base.inferencebarrier(1)); same(::String) = 2
@noinline atfact(x::Int)::Int = x < 1 ? x : atfact(x - 1)
walk(path...) = walk(Base.inferencebarrier(path)); walk(x::Int) = 1
for (f, T, want) in ((same, Tuple{Any}, false), (walk, Tuple{Any}, false), (atfact, Tuple{Int}, true), (isdir, Tuple{Any}, false))
    ci = infer(f, T); ok(ci isa Core.CodeInstance && deep(ci) == want, "$f at $T: rests on facts only: $(deep(ci)), right: $want")
end
bad == 0 ? println("PASS") : (println("FAIL: $bad"); exit(1))
