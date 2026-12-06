# T-109 (5), open issue 184 (b): a member of a family that no image and no call in the session has checked, which the
# program makes and passes where its trait is asked. The build's compile queue runs the member's check; does the
# session's check run it too, and report the program fully typed?
using TraitWorld
@trait Shp begin
    area(s::Shp)::Float64
end
struct Fam{T}; x::T; end
area(f::Fam) = Float64(f.x)
@implement Shp Fam{T} where {T}
total(v::Vector{Shp}) = area(v[1])
function main(args::Vector{String})
    v = Shp[Fam(length(args))]
    println(Core.stdout, total(v))
    return 0
end
r = fully_typed(main, (Vector{String},))
println("family: fully typed ", isfullytyped(r), ", sites ", length(r.sites), ", refusals ", length(r.refusals))
for x in r.refusals; println("  ", x); end
