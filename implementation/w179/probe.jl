module OA
Base.Experimental.@compiler_options facts=true owner_only=true
f(x) = 1
@noinline g(v::Vector{Any}) = f(v[1]) + 0
end
@show OA.g(Any[1])
mi = Base.method_instance(OA.g, (Vector{Any},))
@show isdefined(mi, :cache)
if isdefined(mi, :cache)
  ci = mi.cache
  while true; @show ci.owner ci.max_world ci.flags; isdefined(ci,:next) || break; ci = ci.next; end
end
@show Core.Compiler.is_owner_only(typeof(OA.f))
@show [m.specTypes for m in Base.specializations(only(methods(OA.g)))]
