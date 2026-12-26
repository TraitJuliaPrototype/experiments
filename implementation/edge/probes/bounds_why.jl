# finding 1012, its cause: the row "a method at a type not a member" of bounds.jl; the verdict after the membership, then after the check's kept lookups are emptied
using TraitWorld; Base.CoreLogging.disable_logging(Base.CoreLogging.Error)
A = Module(:A); ev(s) = Core.eval(A, Meta.parseall(s)); verdict() = first(sprint(show, MIME("text/plain"), Base.invokelatest(check_bounds, A)), 60)
ev("using TraitWorld; public h; @trait Grow begin gsz(x::Grow)::Int end; struct FX{P}; x::P; end; struct S3 end; gsz(w::FX) = 1; gsz(w::S3) = 1; @implement Grow FX{P} where {P}; o(x) = 1; o(x::S3) = \"a\"; h(x::Grow)::Int = o(x)")
println("before:                     ", verdict()); ev("@implement Grow S3"); println("after `@implement Grow S3`: ", verdict())
ks = Any[(k, v) for d in values(TraitWorld.Bounds.LOOKUPS) for (k, v) in d if occursin("typeof(Main.A.o)", string(k)) || occursin("typeof(A.o)", string(k)) || occursin("(o)", string(k)) || occursin(".o)", string(k))]
for (k, v) in ks; println("a kept lookup: ", k, ": ", v[1] isa Vector ? [m isa Symbol ? m : m.method.sig for m in v[1]] : v[1], TraitWorld.Bounds.valid_in(v[3], v[2], Base.get_world_counter()) ? ", valid" : ", ended"); end
foreach(empty!, values(TraitWorld.Bounds.LOOKUPS)); println("the lookups emptied:        ", verdict())
ev("h2(x::Grow)::Int = o(x); public h2"); println("one more method that asks:  ", verdict())
