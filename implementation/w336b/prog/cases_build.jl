# w336b (E-698; gate n141): ways of prog/cases.jl as a trimmed program, one way per build, read from W336B_WAY where the
# program loads (the build's process, or a session). The rules (traits §16, §5.10; compiler §7.6, §10.4): a build refuses
# the program and names the member where its code needs a membership whose check fails; a match through a Union of sets
# rests on any one member of the Union that holds (open issue 348); below a Union, the match uses no membership where the
# call's type falls under a member that holds no set (C-197). `main(args)` prints the way's result at n = length(args).
using TraitWorld
@trait Grow begin
    gsz(x::Grow)::Int
end
@trait Named begin
    nm(x::Named)::Int
end
struct FW{P}; x::P; end
gsz(w::FW) = 1.5
nm(w::FW) = 7
@implement Grow FW{P} where {P}
@implement Named FW{P} where {P}
struct GW{P}; x::P; end
gsz(w::GW) = 2
@implement Grow GW{P} where {P}
struct BW{P}; end
gsz(::BW) = 1.5
nm(::BW) = 1.5
@implement Grow BW{P} where {P}
@implement Named BW{P} where {P}
struct VG{P} <: AbstractVector{Int}; end
Base.size(::VG) = (1,)
Base.getindex(::VG, i::Int) = 1
gsz(::VG) = 1.5
@implement Grow VG{P} where {P}
nsp(@nospecialize(x::Grow)) = gsz(x)
uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where {T} = length(x) + gsz(y)
uv3(x::Union{AbstractVector{T}, Grow}, y::Vector{T}) where {T} = length(x) + length(y)
un(x::Union{Grow, Named}) = 1
const WAY = get(ENV, "W336B_WAY", "good")
# (in the build's process only: whether the library's `__init__`, which installs the member hook, ran there, and where
# the library was loaded from, as ../../w336/prog/positions_build.jl reports them)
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
    WAY == "nspw" && return nsp(FW(n))                        # refused, FW named
    WAY == "uvbound" && return uv3(VG{Int}(), [1.0])         # refused, VG named (the match goes through Grow at x)
    WAY == "twosetsfail" && return un(BW{Int}())             # refused, BW named (it fails both sets)
    WAY == "twosets" && return un(FW(n))                     # builds: FW holds Named (open issue 348)
    WAY == "c197" && return uv2(VG{Int}(), GW(n))            # builds: VG falls under AbstractVector{Int} (C-197)
    return un(GW(n)) + uv3(VG{Int}(), [1]) + nsp(GW(n))      # the control `good`
end
function @main(args::Vector{String})::Cint
    println(Core.stdout, run_way(length(args)))
    return Cint(0)
end
