# w316 (open issue 316): the control of box.jl: an explicit box at members whose checks pass (`GW{P}`, `HW{P}`), an
# operation's call at the box where it is made. A session prints 2 (one argument) or 3 (three); a binary the same.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct HW{P}; x::P; end
gsz(w::HW) = 3
@implement Grow HW{P} where {P}
# (in the build's process only: whether the library's `__init__`, which installs the member hook, ran there, and where
# the library was loaded from, read as `../../w197/prog/faultmember.jl` reads them)
if Base.generating_output()
    _jl_hooks = let h = Base.Libc.Libdl.dlopen("libjulia-internal"; throw_error = false)
        h === nothing ? nothing : Base.Libc.Libdl.dlsym(h, :jl_library_hooks; throw_error = false)
    end
    Core.println(Core.stderr, "build process: TraitWorld's __init__ ran: ",
                 _jl_hooks === nothing ? any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks) :
                                         (ccall(_jl_hooks, Any, ())::Core.SimpleVector)[2] !== nothing,
                 "; loaded from: ", something(Base.pkgorigins[Base.PkgId(TraitWorld)].cachepath, "source"))
end
function @main(args::Vector{String})::Cint
    d = length(args) > 2 ? Dynamic{Grow}(HW(length(args))) : Dynamic{Grow}(GW(length(args)))
    println(Core.stdout, gsz(d))
    return Cint(0)
end
