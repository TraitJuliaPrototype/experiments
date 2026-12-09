# verify.jl's members-by-use cases: which set types a closed check splits at, under the closed rules as they are
using TraitWorld
lines = readlines(joinpath(dirname(dirname(pathof(TraitWorld))), "test", "verify.jl"))
i0 = findfirst(l -> startswith(l, "const _CC"), lines); i1 = findfirst(l -> startswith(l, "@testset \"closed check: the members by the types"), lines)
include_string(Main, join(lines[i0:i1-1], "\n"))
# variants: each function reaches a place typed by the signature before the call
two9v(n::Int) = sig9a(F9a[double9][1], Float64(n)) + sig9b(F9b[inc9][1], n) + keep9(Holder9(triple9)).f(1)
passed9v(n::Int) = sig9a(F9a[double9][1], Float64(n)) + sig9b(keep9(Holder9(triple9)).f, n)
for f in (two9, passed9, wrapped9, viaany9, two9v, passed9v)
    r = _closed_members(f, (Int,))
    println(f, ": errors ", r.errors, " rounds ", r.rounds, " members ", r.members)
end
for (f, T) in ((sig9a, (typeof(double9), Float64)), (sig9b, (Function, Int)))
    ms = Base._methods_by_ftype(Base.signature_type(f, T), 1, Base.get_world_counter())
    println(f, T, ": ", ms[1].spec_types)
end
