# w197 (W-197, E-635), E-633's program (../../m305/prog/faultmember.jl) with the methods `gtwice` makes printed: a program whose member fails its check. `FW{P}` is a member of `Grow` by its
# pattern; its `gsz` returns a `Float64`, outside the declared `Int`, so the library refuses it at its first use. `main`
# calls `gtwice`, a method at the set, at `FW{Int}`. In a session the call raises the member's `ImplementError`. The
# program's top level prints, in the build's process, whether the library's `__init__`, which installs the hook, ran there.
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
@implement Grow FW{P} where {P}
gtwice(x::Grow) = 2 * gsz(x)
# (TraitWorld's `__init__` installs the hook: read from the runtime's list of hooks where the runtime has it, else from the
# library's load callback, which an image written with the library installed also carries)
const _jl_hooks = let h = Base.Libc.Libdl.dlopen("libjulia-internal"; throw_error = false)
    h === nothing ? nothing : Base.Libc.Libdl.dlsym(h, :jl_library_hooks; throw_error = false)
end
Core.println(Core.stderr, "build process: TraitWorld's __init__ ran: ",
             _jl_hooks === nothing ? any(f -> f === TraitWorld._check_at_load!, Base.package_callbacks) :
                                     (ccall(_jl_hooks, Any, ())::Core.SimpleVector)[2] !== nothing,
             "; loaded from: ", something(Base.pkgorigins[Base.PkgId(TraitWorld)].cachepath, "source"),
             "; methods of gtwice: ", length(methods(gtwice)))
function @main(args::Vector{String})::Cint
    println(Core.stdout, gtwice(FW(length(args))))
    return Cint(0)
end
