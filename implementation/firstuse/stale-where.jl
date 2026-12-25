using TraitWorld, InteractiveUtils
struct FX{P}; x::P; end
@trait Grow begin gsz(x::Grow)::Int end
gsz(w::FX) = 1
@implement Grow FX{P} where {P}
viaset(x::Grow) = gsz(x)
s(n) = viaset(FX(n))
vec_(n) = (v = Vector{Grow}(undef, 1); v[1] = FX(n); gsz(v[1]))
vec2(n) = (v = Vector{Grow}(undef, 1); v[1] = FX(n); gsz(v[1]))
@noinline load(v) = gsz(v[1])
dyn(v) = gsz(v[1])
show_(tag) = (println("--- ", tag); for (m, ) in ((only(methods(gsz, (FX{String},))),),), mi in Base.specializations(m); println("  spec ", mi.specTypes); ci = isdefined(mi, :cache) ? mi.cache : nothing; while ci !== nothing; println("     ci worlds ", ci.min_world, " ", ci.max_world == typemax(UInt) ? "max" : ci.max_world, " owner ", ci.owner); ci = isdefined(ci, :next) ? ci.next : nothing; end; end)
println(ARGS); ord = ARGS[1]
ord == "set" && println("set ", s(3)); println("vec ", vec_(3)); println("load ", load(Grow[FX(3)]), " any ", dyn(Any[FX(3)]))
show_("before")
@code_typed(vec_(3)) |> println
@eval gsz(w::FX{Int}) = 3
println("world ", Base.get_world_counter())
show_("after")
ci = Base.method_instance(vec_, (Int,)).cache; println("vec_ code: ", ci.min_world, " ", ci.max_world == typemax(UInt) ? "still valid" : ci.max_world); println("  edges ", ci.edges)
println("after: set ", s(3), " | vec ", vec_(3), " | vec fresh ", vec2(3), " | load ", load(Grow[FX(3)]), " | any ", dyn(Any[FX(3)]), " | top ", gsz(FX(3)))
