# n338 (finding 1002; compiler §3.2): the members of an inference cycle name each other by their code. So where the plain code of a member ends, the cycle's code by facts, which does not
# rest on it, holds; and where a member's own code by facts ends, the whole cycle ends. `Base.show_sym` and the body of its keywords are such a cycle.
if Base.JLOptions().compile_by_facts != 1
    exit(success(pipeline(`$(joinpath(Sys.BINDIR, "julia")) --startup-file=no --compile-by-facts=all $(@__FILE__)`; stdout, stderr)) ? 0 : 1)
end
include(joinpath(@__DIR__, "util.jl"))
bad = 0; ok(c, what) = (println(c ? "ok    " : "WRONG ", what); c || (global bad += 1); c)
facts(c) = c.flags & 0x20 != 0; live(c) = c.max_world == typemax(UInt)
struct Buf <: IO; end
chain(mi) = (r = Core.CodeInstance[]; c = isdefined(mi, :cache) ? mi.cache : nothing; while c !== nothing; c.owner === nothing && live(c) && push!(r, c); c = isdefined(c, :next) ? c.next : nothing; end; r)
at(f, T) = [c for m in methods(f) for mi in Base.specializations(m) if mi.specTypes == T for c in chain(mi)]
S = Tuple{typeof(Base.show_sym), IO, Symbol}
precompile(Base.show_sym, (IO, Symbol)); top = at(Base.show_sym, S); body = Base.bodyfunction(which(Base.show_sym, (IO, Symbol))); low = at(body, Tuple{typeof(body), Bool, typeof(Base.show_sym), IO, Symbol})
code = [top; low]; ok(any(facts, top) && any(facts, low), "both members have code by facts ($(count(facts, code)) of $(length(code)) pieces)")
named(c) = any(e -> e isa Core.CodeInstance && e in code, c.edges); byinst(c) = any(e -> e isa Core.MethodInstance && e.specTypes in (S, Tuple{typeof(body), Bool, typeof(Base.show_sym), IO, Symbol}), c.edges)
ok(all(c -> named(c) && !byinst(c), filter(facts, code)), "each names the other's code, not its instance")
# a method that only the plain code's calls can meet
Base.write(::Buf, s::String) = ncodeunits(s)
F = filter(facts, code); ok(!any(live, filter(!facts, code)), "the plain code ends"); ok(all(live, F), "the code by facts holds: $(count(live, F)) of $(length(F))")
# a method that a call of one member's code by facts finds: the whole cycle ends
Base.startswith(a::String, b::Char) = !isempty(a) && first(a) == b
ok(!any(live, F), "a method that one member's fact call finds ends every member: $(count(live, F)) hold"); ok(sprint(Base.show_sym, Symbol("a b")) == "var\"a b\"", "and the new code answers")
bad == 0 ? println("PASS") : (println("FAIL: $bad"); exit(1))
