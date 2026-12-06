# T-109 (5), the other direction: a member of a family whose check fails (its serving method's result leaves the
# declared one at that member), first met by the session's check. The build's compile queue runs the check, which
# fails, and leaves the call to dispatch: the build refuses. Does the session's check agree?
using TraitWorld
@trait Shp2 begin
    area2(s::Shp2)::Float64
end
struct Fam2{T}; x::T; end
area2(f::Fam2) = f.x                         # a Float64 at Fam2{Float64}; a String at Fam2{String}
@implement Shp2 Fam2{T} where {T}
total2(v::Vector{Shp2}) = area2(v[1])
function main(args::Vector{String})
    v = Shp2[Fam2(join(args))]               # Fam2{String}: its check fails
    println(Core.stdout, total2(v))
    return 0
end
r = fully_typed(main, (Vector{String},))
println("family2: fully typed ", isfullytyped(r), ", refusals ", length(r.refusals))
for x in r.refusals; println("  ", x); end
