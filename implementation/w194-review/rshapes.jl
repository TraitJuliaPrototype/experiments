# W-194 review (E-624): recursions over growing types that the stage's shapes do not cover, each through
# `typeinf_ext_toplevel` (the entry every native output takes), plainly and as a trimmed build's queue (TRIM_SAFE).
# One shape per process; the caller's guard (../w194/guard.jl) kills a queue that does not end.
#     julia --startup-file=no rshapes.jl <shape> [trim]
# The shapes (the brief's item 1: order of discovery, two methods that alternate, a callee reached by several chains,
# a growing integer parameter or union):
#   chains   a callee reached by several chains: `cg` grows by a pair at each step and calls `cf` at each level; `cf`
#            grows by nesting. Each instance of `cf` is first reached from a different `cg`.
#   three    three methods in a cycle, each adding an element of another type to a tuple
#   twosite  one method, two call sites, the growth alternating between a tuple's nesting and a `Ref`
#   swap     the arguments swapped at each step, one of them wrapped: growth moved between positions
#   intmut   an integer parameter that grows through two methods, each adding one
#   unionmut a union that grows by a component through two methods
#   roots    several roots: the recursion of `len` entered at tuples of length 1, 2 and 3 (one queue, three roots)
#   nsig     a `@nospecializeinfer` recursion whose widened code makes a dynamic call, so that a closed build infers it
#            at the call's own types: each step's instance named by its caller (entered from `nsigw`, a plain method
#            that calls it at concrete types; in a process of a trimmed build only, CLOSED=1 in probe_rshapes.jl)
#   deep     a recursion whose instance at each step is no more complex than its caller's by `type_more_complex`
#            but new: the two positions exchange a component (finite: the queue must end, all followed)
const CC = Base.Compiler

cf(x, n::Int) = n <= 0 ? 0 : cf((x,), n - 1) + 1
cg(x, n::Int) = n <= 0 ? 0 : cg((x, x), n - 1) + cf(x, n)
t3f(a::Vector{Int}, p) = isempty(a) ? length(p) : t3g(a[2:end], (p..., 1))
t3g(a::Vector{Int}, p) = isempty(a) ? length(p) : t3h(a[2:end], (p..., 2.0))
t3h(a::Vector{Int}, p) = isempty(a) ? length(p) : t3f(a[2:end], (p..., "x"))
twosite(x, n::Int) = n <= 0 ? 0 : (isodd(n) ? twosite((x,), n - 1) : twosite(Ref(x), n - 1)) + 1
swap(a, b, n::Int) = n <= 0 ? 0 : swap(b, (a,), n - 1) + 1
intf(::Val{N}, n::Int) where {N} = n <= 0 ? N : intg(Val(N + 1), n - 1)
intg(::Val{N}, n::Int) where {N} = n <= 0 ? N : intf(Val(N + 1), n - 1)
unf(::Type{T}, ::Val{N}, n::Int) where {T, N} = n <= 0 ? 0 : ung(Union{T, Val{N}}, Val(N + 1), n - 1) + 1
ung(::Type{T}, ::Val{N}, n::Int) where {T, N} = n <= 0 ? 0 : unf(Union{T, Val{N}}, Val(N + 1), n - 1) + 1
function len(a::Vector{String}, pref)
    ret = String[]
    for j in a
        append!(ret, len(a[2:end], (pref..., "")))
    end
    return ret
end
@noinline Base.@nospecializeinfer nsig(@nospecialize(x), n::Int) = n <= 0 ? hash(x) : nsig((x,), n - 1) + UInt(1)
nsigw(x::Int, n::Int) = nsig(x, n)
deep(a, b, n::Int) = n <= 0 ? 0 : deep(b, a, n - 1) + 1

const SHAPES = Dict{String,Tuple{Vector{Any},Vector{Function}}}(
    "chains"   => (Any[Tuple{typeof(cg), Int, Int}], Function[cf, cg]),
    "three"    => (Any[Tuple{typeof(t3f), Vector{Int}, Tuple{Int}}], Function[t3f, t3g, t3h]),
    "twosite"  => (Any[Tuple{typeof(twosite), Int, Int}], Function[twosite]),
    "swap"     => (Any[Tuple{typeof(swap), Int, Float64, Int}], Function[swap]),
    "intmut"   => (Any[Tuple{typeof(intf), Val{1}, Int}], Function[intf, intg]),
    "unionmut" => (Any[Tuple{typeof(unf), Type{Int}, Val{1}, Int}], Function[unf, ung]),
    "roots"    => (Any[Tuple{typeof(len), Vector{String}, Tuple{String}},
                       Tuple{typeof(len), Vector{String}, Tuple{String, String}},
                       Tuple{typeof(len), Vector{String}, Tuple{String, String, String}}], Function[len]),
    "nsig"     => (Any[Tuple{typeof(nsigw), Int, Int}], Function[nsig]),
    "deep"     => (Any[Tuple{typeof(deep), Tuple{Int, Float64}, Tuple{Float64, Int}, Int}], Function[deep]),
)

function main(args)
    name = args[1]
    trim = length(args) >= 2 && args[2] == "trim"
    sigs, fs = SHAPES[name]
    println("# rshape ", name, ": julia ", Base.GIT_VERSION_INFO.commit_short, trim ? ", TRIM_SAFE" : ", TRIM_NO")
    flush(stdout)
    t0 = time()
    code = try
        CC.typeinf_ext_toplevel(Any[Core.svec(Any, s) for s in sigs], [Base.get_world_counter()],
                                trim ? CC.TRIM_SAFE : CC.TRIM_NO, false)
    catch e
        println("the verifier: ", first(split(sprint(showerror, e), '\n')))
        nothing
    end
    t = time() - t0
    n = sum(f -> sum(m -> count(mi -> mi isa Core.MethodInstance, Base.specializations(m)), methods(f)), fs)
    println("rshape ", name, ": ended in ", round(t, digits = 2), " s, ", code === nothing ? "-" : length(code), " entries, ", n,
            " instances of its methods, rss ", Sys.maxrss() ÷ 2^20, " MB")
    for f in fs, m in methods(f), mi in Base.specializations(m)
        mi isa Core.MethodInstance || continue
        println("  instance ", isdefined(mi, :cache) ? "with code    " : "without code ", mi.specTypes)
    end
end
isinteractive() || main(ARGS)
