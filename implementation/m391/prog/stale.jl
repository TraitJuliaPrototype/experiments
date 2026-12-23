# m391 (E-845): what an interrupted top-level block leaves in the JIT. N blocks, each interrupted while it is inferred (a
# generated function raises the SIGINT; inference holds it to its end) and so emitted and never compiled; a collection; then
# blocks of the same shape, each with a value of its own. No member, no library.   julia -t 1,0 stale.jl <N> <blocks after>
include(joinpath(@__DIR__, "../../gates/util.jl")); Base.exit_on_sigint(false)
const N, AFTER = parse.(Int, ARGS)
const ON = Ref(false); const RAISED = Ref(0)
@generated gen(::Val{k}) where {k} = (ON[] && (RAISED[] += 1; sigint!()); k)
const OUT = Ref{Any}(nothing)
block(k) = Meta.parse("begin; local s = 0; for i in 1:gen(Val($k)); s += 1; end; OUT[] = (\"block $k\", s); end")
run(k) = (OUT[] = nothing; try; Core.eval(Main, block(k)); catch e; e isa InterruptException || return e; :interrupted; end; OUT[])
run(1); run(2); ran = 0
ON[] = true
for k in 1001:1000+N; run(k) === nothing || (global ran += 1); end
ON[] = false
wrong = Any[]
for r in 1:4
    GC.gc(); GC.gc()
    for k in 2000+(r-1)*AFTER÷4+1:2000+r*AFTER÷4; v = run(k); v == ("block $k", k) || push!(wrong, (k, v)); end
end
println("stale: ", N, " blocks interrupted (", RAISED[], " raised, ", ran, " ran all the same); of ", AFTER, " blocks after, wrong ", length(wrong), ": ", first(wrong, 4))
