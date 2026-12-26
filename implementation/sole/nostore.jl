# A session whose compiler does not see a part of the answers that the images hold (finding 1090: which answers an image holds is chance of its build).
#     FRAC=<0..1: the part it does not see> SEED=<which> DEPTH=<frames in one inference at which it is stopped, its frames printed> julia --project=<TraitWorld> nostore.jl <script>
const CC = Base.Compiler
Core.eval(CC, quote
const HIDE = Any[0.0, UInt(0), 100000, 0]
function get(wvc::WorldView{InternalCodeCache}, mi::MethodInstance, default)
    r = ccall(:jl_rettype_inferred_policy, Any, (Any, Any, UInt, UInt, Cint), wvc.cache.owner, mi, first(wvc.worlds), last(wvc.worlds), wvc.cache.policy)
    if r === nothing
        o = wvc.cache.owner
        k = o isa ClosedCheck ? o.kept : nothing
        k === nothing && return default
        r = ccall(:jl_rettype_inferred_policy, Any, (Any, Any, UInt, UInt, Cint), k, mi, first(wvc.worlds), last(wvc.worlds), wvc.cache.policy)
        r === nothing && return default
    end
    f = HIDE[1]::Float64
    if f > 0 && ccall(:jl_object_in_image, UInt8, (Any,), r) != 0 && (((ccall(:jl_type_hash, UInt, (Any,), mi.specTypes) * 0x9e3779b97f4a7c15) ⊻ HIDE[2]::UInt) * 0xbf58476d1ce4e5b9) >> 40 < f * 16777216.0
        # (what this session inferred in its place is seen)
        c = isdefined(mi, :cache) ? getfield(mi, :cache, :monotonic) : nothing
        while c isa CodeInstance
            c.owner === (r::CodeInstance).owner && xor(getfield(c, :flags, :monotonic), getfield(r, :flags, :monotonic)) & 0b10100000 == 0 && ccall(:jl_object_in_image, UInt8, (Any,), c) == 0 &&
                getfield(c, :min_world, :monotonic) <= first(wvc.worlds) && last(wvc.worlds) <= getfield(c, :max_world, :monotonic) && isdefined(c, :inferred) && return c
            c = isdefined(c, :next) ? getfield(c, :next, :monotonic) : nothing
        end
        HIDE[4] = HIDE[4]::Int + 1
        return default
    end
    return r::CodeInstance
end
end)
import Base.Compiler: typeinf
let src = read(joinpath(Sys.BINDIR, "..", "share", "julia", "Compiler", "src", "abstractinterpretation.jl"), String)
    i = first(findfirst("function typeinf(interp::AbstractInterpreter, frame::InferenceState)", src))
    s = string(src[i:Base.prevind(src, last(Meta.parse(src, i)))])
    s = replace(s, r"print\(Core\.stderr, \"info: inference of [^\n]*\n" => "too_deep(callstack)\n")
    @assert occursin("too_deep", s)
    Core.eval(CC, :(function too_deep(cs)
        length(cs) < HIDE[3] && return
        $println(Core.stdout, "DEEP ", length(cs))
        n = length(cs)
        for i in [1:min(40, n); max(41, n - 60):n]
            f = cs[i]; f isa InferenceState && $println(Core.stdout, i, " cyc ", f.cycleid, " ", $first($string(f.linfo.specTypes), 330), " @ ", f.linfo.def isa Method ? $string(f.linfo.def.file, ":", f.linfo.def.line) : "")
        end
        ccall(:_exit, Cvoid, (Cint,), 3)
    end))
    Core.eval(CC, Meta.parse(s))
end
Core.eval(CC, :(warnlength = $(parse(Int, get(ENV, "DEPTH", "2500")))))
CC.HIDE[3] = parse(Int, get(ENV, "DEPTH", "2500"))
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
atexit(() -> println("HIDDEN ", CC.HIDE[4]))
using TraitWorld
CC.HIDE[2] = hash(parse(UInt, get(ENV, "SEED", "0"))); CC.HIDE[1] = parse(Float64, get(ENV, "FRAC", "1"))
include(abspath(ARGS[1]))
