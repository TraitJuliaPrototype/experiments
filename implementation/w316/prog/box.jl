# w316 (from ../../w197-review/prog/box.jl): a member whose check fails, reached through a box: `Dynamic{Grow}(FW(n))`, an operation's call at the box
# (its forwarding method opens it when it runs; in a build, a split over the members by use of the box's object).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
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
    d = Dynamic{Grow}(FW(length(args)))
    println(Core.stdout, gsz(d))
    return Cint(0)
end
