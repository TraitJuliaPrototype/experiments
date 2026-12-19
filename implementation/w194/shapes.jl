# W-194 (compiler C-194, open issue 302): recursions over growing types, each through `typeinf_ext_toplevel`, the
# entry every native output takes (a package image, a system image, a trimmed build). For each shape: whether the
# build's queue ends, its time, the method's instances afterwards, and (on a tree with the report) the instances an
# invoke named, followed and left unresolved. One shape per process: a shape whose queue does not end is killed by the
# caller's guard (`guard.jl`).
#     julia --startup-file=no shapes.jl <shape> [trim]       (trim: TRIM_SAFE instead of TRIM_NO)
# The shapes (a recursion whose step makes a call at a more complex signature than its own):
#   len      JuliaLang/julia#57873: a tuple that grows by one element at each step (Compiler/test/inference.jl's)
#   len8     the same, stopped at a tuple of length 8 (`N >= 8` folds per instance: 7 instances suffice)
#   len64    the same, stopped at 64
#   nest     a tuple that nests one level deeper at each step: f((x,), n - 1)
#   ref      a struct that nests one level deeper: f(Ref(x), n - 1)
#   union    a union that grows by a component at each step: f(Union{T, Val{N}}, Val(N + 1))
#   val      an integer parameter that grows: f(Val(N + 1))
#   mutual   two methods, each calling the other with a tuple one longer
#   vararg   a varargs call that grows by one argument: f(xs..., 1)
#   nsi      (the predicate's C1 end to end) a `@nospecializeinfer` callee that a closed build calls at the call's own
#            types, which inference did not infer: the instance is named by a method of no instance on its chain
#   alt      (C2 end to end) a `@nospecializeinfer` recursion whose step calls at one of three types of one complexity
#   closure  (the pattern, E-622) a closure kept in a field, whose body calls the method with a tuple one level deeper:
#            the queue that compiles a function value made by `new` ahead (Julia's own, for every native output)
const CC = Base.Compiler

function len(a::Vector{String}, pref)
    ret = String[]
    for j in a
        append!(ret, len(a[2:end], (pref..., "")))
    end
    return ret
end
for K in (8, 64)
    f = Symbol(:len, K)
    @eval function $f(a::Vector{String}, pref::NTuple{N,String}) where {N}
        ret = String[]
        N >= $K && return ret
        for j in a
            append!(ret, $f(a[2:end], (pref..., "")))
        end
        return ret
    end
end
nest(x, n::Int) = n <= 0 ? 0 : nest((x,), n - 1) + 1
ref(x, n::Int) = n <= 0 ? 0 : ref(Ref(x), n - 1) + 1
union(::Type{T}, ::Val{N}, n::Int) where {T, N} = n <= 0 ? 0 : union(Union{T, Val{N}}, Val(N + 1), n - 1) + 1
val(::Val{N}, n::Int) where {N} = n <= 0 ? N : val(Val(N + 1), n - 1)
mutual_f(a::Vector{Int}, pref) = isempty(a) ? length(pref) : mutual_g(a[2:end], (pref..., 1))
mutual_g(a::Vector{Int}, pref) = isempty(a) ? length(pref) : mutual_f(a[2:end], (pref..., 2.0))
vararg(n::Int, xs...) = n <= 0 ? length(xs) : vararg(n - 1, xs..., 1)
@noinline Base.@nospecializeinfer nsi_h(@nospecialize(x)) = x isa Int ? 1 : 2
nsi(x::Int) = nsi_h(x) + 1
@noinline Base.@nospecializeinfer alt(@nospecialize(x), n::Int) =
    n <= 0 ? 0 : alt(x isa Int ? 1.0 : x isa Float64 ? 1.0f0 : 1, n - 1) + 1
struct Holder; f::Function; end
closure(x, n::Int) = n <= 0 ? Holder(() -> 0) : Holder(() -> closure((x,), n - 1))

const SHAPES = Dict{String,Tuple{Any,Any,Vector{Function}}}(
    "len"    => (len, Tuple{typeof(len), Vector{String}, Tuple{String}}, Function[len]),
    "len8"   => (len8, Tuple{typeof(len8), Vector{String}, Tuple{String}}, Function[len8]),
    "len64"  => (len64, Tuple{typeof(len64), Vector{String}, Tuple{String}}, Function[len64]),
    "nest"   => (nest, Tuple{typeof(nest), Int, Int}, Function[nest]),
    "ref"    => (ref, Tuple{typeof(ref), Int, Int}, Function[ref]),
    "union"  => (union, Tuple{typeof(union), Type{Int}, Val{1}, Int}, Function[union]),
    "val"    => (val, Tuple{typeof(val), Val{1}, Int}, Function[val]),
    "mutual" => (mutual_f, Tuple{typeof(mutual_f), Vector{Int}, Tuple{Int}}, Function[mutual_f, mutual_g]),
    "vararg" => (vararg, Tuple{typeof(vararg), Int, Int}, Function[vararg]),
    "nsi"    => (nsi, Tuple{typeof(nsi), Int}, Function[nsi, nsi_h]),
    "alt"    => (alt, Tuple{typeof(alt), Int, Int}, Function[alt]),
    "closure" => (closure, Tuple{typeof(closure), Int, Int}, Function[closure]),
)

function main(args)
    name = args[1]
    trim = length(args) >= 2 && args[2] == "trim"
    f, sig, fs = SHAPES[name]
    println("# shape ", name, ": julia ", Base.GIT_VERSION_INFO.commit_short, trim ? ", TRIM_SAFE" : ", TRIM_NO")
    flush(stdout)
    t0 = time()
    # (as a trimmed build's queue, the verifier runs once the queue has ended, and raises where it found errors: the
    # queue ended all the same)
    code = try
        CC.typeinf_ext_toplevel(Any[Core.svec(Any, sig)], [Base.get_world_counter()],
                                trim ? CC.TRIM_SAFE : CC.TRIM_NO, false)
    catch e
        println("the verifier: ", first(split(sprint(showerror, e), '\n')))
        nothing
    end
    t = time() - t0
    n = sum(f -> sum(m -> count(mi -> mi isa Core.MethodInstance, Base.specializations(m)), methods(f)), fs)
    println("shape ", name, ": ended in ", round(t, digits = 2), " s, ", code === nothing ? "-" : length(code), " entries, ", n,
            " instances of its methods, rss ", Sys.maxrss() ÷ 2^20, " MB")
    # each instance of its methods, with whether it has code: what the queue inferred
    for f in fs, m in methods(f), mi in Base.specializations(m)
        mi isa Core.MethodInstance || continue
        println("  instance ", isdefined(mi, :cache) ? "with code    " : "without code ", mi.specTypes)
    end
end
isinteractive() || main(ARGS)
