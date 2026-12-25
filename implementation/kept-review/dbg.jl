empty!(ARGS); push!(ARGS, "1", "0"); ccallexit = nothing
src = read(joinpath(@__DIR__, "sweep.jl"), String); src = replace(src, "ccall(:_exit, Cvoid, (Cint,), 0)" => "")
include_string(Main, src)
(m, nf, q) = program(2); foreach(x -> println(Base.remove_linenums!(x)), q[end-nf-4:end])
r = ask(m, :main1); println(decides(r))
k = TW._LAST_ANSWER[]; println("codes ", length(k.codes), " made ", length(k.made), " kept ", k.kept === nothing ? "nothing" : typeof(k.kept), " reads ", length(k.reads), " keep flag ", TW._KEEP_CHECKS[])
for x in k.reads; println("  reads ", x); end
for s in names(m; all=true); f = g(m, s); f isa Function || continue
 for me in Base.invokelatest(methods, f), mi in Base.specializations(me)
  ci = isdefined(mi, :cache) ? mi.cache : nothing
  while ci !== nothing; println("CODE ", mi.specTypes, " ", ci.owner === nothing ? "julia" : typeof(ci.owner), " ", ci.owner === TW._BUILD_BASE, " ", ci.max_world == typemax(UInt)); ci = isdefined(ci, :next) ? ci.next : nothing; end
 end
end
