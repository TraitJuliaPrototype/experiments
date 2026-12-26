# asked.jl: gate n287's packages with the bounds engine on, their verdicts from their images (GB calls GA: ../ne10/pkgs). All in one world:
# a package asked before the one that calls it has a verdict of its own; the dependent, which waits while that one is checked, passes once it is
# (finding 907).
using TraitWorld, GA, GB
const B = TraitWorld.Bounds
function asked()
    a = B.passes(B.check_bounds(GA)); then = B.checked(GB)
    b = B.passes(B.check_bounds(GB))
    return "the package $a, its dependent after it $then, asked $b; checked again $(B.RECHECKED[])"
end
println(asked())
