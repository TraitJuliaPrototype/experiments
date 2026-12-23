# w352 (finding 352): a member's first use in a package's __init__, whose compile fails the member's check. No workload:
# the image holds the definitions only. The rule (compiler §10.4): FW's ImplementError at every call; GW's 2.
module PkgW352
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
nspf(n) = nsp(FW(n))
nspg(n) = nsp(GW(n))
run1(f, x) = try repr(f(x)) catch e; "raised " * first(replace(sprint(showerror, e), '\n' => ' '), 60) end
function func()
    for i in 1:1; end
    return run1(nspf, 3)
end
function funcg()
    for i in 1:1; end
    return run1(nspg, 3)
end
const AT_INIT = String[]
function __init__()
    push!(AT_INIT, func(), func(), funcg())
    # a block with a loop evaluated at __init__: compiled as a thunk, its first use of FW in it
    Core.eval(@__MODULE__, :(begin for i in 1:1; end; push!(AT_INIT, run1(nspf, 4)); end))
end
end
