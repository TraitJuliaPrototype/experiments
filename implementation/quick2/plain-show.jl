println(VERSION)
T = Tuple{typeof(sum),Vector{Pair{Symbol,Tuple{Int,Float64}}},Dict{Symbol,Vector{Int}}}
sprint(show,T); t=@elapsed for i in 1:200; sprint(show,T); end; println("show of a signature, no package: ", t/200*1e3, " ms")
# instances in Julia's own image with no machine code
native(ci) = ci.flags & 0x04 != 0
n=0; bad=String[]
Base.visit(Core.methodtable) do m
  m isa Method || return
  for mi in Base.specializations(m)
    mi===nothing && continue; isdefined(mi,:cache) || continue
    ci=mi.cache; any_=false
    while true; native(ci) && (any_=true); isdefined(ci,:next) || break; ci=ci.next; end
    global n+=1; any_ || push!(bad, string(mi.specTypes))
  end
end
println(n," instances, without machine code ", length(bad)); foreach(println, filter(contains("_methods_by_ftype"), bad))
