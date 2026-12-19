# w197-review: what a binary has of the library's state when it starts. The build's process runs the library's `__init__`
# at its load (the fix) and the binary runs it again when it starts: the cursor into the activated memberships is reset
# to 0 by `__init__` (so 0 in the binary where `__init__` ran at its start), the library's load callback is installed
# once, and the library's kept answers of member checks (`_CHECKED`) are what the build's process left in the image.
using TraitWorld
@trait Shape begin
    area(x::Shape)::Float64
end
struct Sq{T}; s::T; end
area(q::Sq) = Float64(q.s)^2
@implement Shape Sq{T} where {T}
twice(x::Shape) = 2 * area(x)
function @main(args::Vector{String})::Cint
    cbs = Base.package_callbacks
    n = 0
    for i in 1:length(cbs)
        cbs[i] === TraitWorld._check_at_load! && (n += 1)
    end
    println(Core.stdout, "cursor ", TraitWorld._ENTRY_CURSOR[], "; _check_at_load! installed ", n, " of ", length(cbs),
            " callbacks; kept answers ", length(TraitWorld._CHECKED), "; twice ", twice(Sq(length(args))))
    return Cint(0)
end
