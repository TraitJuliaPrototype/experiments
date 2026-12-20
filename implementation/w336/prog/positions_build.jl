# w336 (open issues 336, 337; E-687): the ways of prog/positions.jl as a trimmed program, one way per build: the way is
# read from W336_WAY where the program is loaded (the build's process, or a session), so that the build compiles that
# way alone. The rule (traits §16, §5.10; compiler §7.6): a build refuses the program and names the member where its
# code needs a membership whose check fails; the control `good` builds, and its binary prints its session's output.
# `main(args)` prints the way's result at n = length(args).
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
ug(x::Union{Nothing, Grow}) = x === nothing ? 0 : gsz(x)
struct UPlace; g::Union{Nothing, Grow}; end
struct TPlace; t::Tuple{Grow, Int}; end
vecel(v::Vector{<:Grow}) = gsz(v[1])
nestel(v::Vector{<:Tuple{Grow, Int}}) = gsz(v[1][1])
va(xs::Grow...) = gsz(xs[1])
nsp(@nospecialize(x::Grow)) = gsz(x)
const WAY = get(ENV, "W336_WAY", "uarg")
# (in the build's process only: whether the library's `__init__`, which installs the member hook, ran there, and where
# the library was loaded from, as ../../w316/prog/box.jl reports them)
if Base.generating_output()
    _jl_hooks = let h = Base.Libc.Libdl.dlopen("libjulia-internal"; throw_error = false)
        h === nothing ? nothing : Base.Libc.Libdl.dlsym(h, :jl_library_hooks; throw_error = false)
    end
    Core.println(Core.stderr, "build process: TraitWorld's __init__ ran: ",
                 _jl_hooks === nothing ? any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks) :
                                         (ccall(_jl_hooks, Any, ())::Core.SimpleVector)[2] !== nothing,
                 "; loaded from: ", something(Base.pkgorigins[Base.PkgId(TraitWorld)].cachepath, "source"), "; way: ", WAY)
end
function run_way(n)
    WAY == "uarg" && return ug(FW(n))
    WAY == "ufield" && return let p = UPlace(FW(n)); p.g === nothing ? 0 : gsz(p.g) end
    WAY == "tfield" && return gsz(TPlace((FW(n), 1)).t[1])
    WAY == "vecw" && return vecel([FW(n)])
    WAY == "nested" && return nestel([(FW(n), 1)])
    WAY == "vafw" && return va(FW(n), GW(n))
    WAY == "vagw" && return va(GW(n), FW(n))
    WAY == "nspw" && return nsp(FW(n))
    # the control: GW through the composite ways
    return ug(GW(n)) + gsz(TPlace((GW(n), 1)).t[1]) + vecel([GW(n)]) + nestel([(GW(n), 1)]) + va(GW(n), GW(n))
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, run_way(length(args)))
    return Cint(0)
end
