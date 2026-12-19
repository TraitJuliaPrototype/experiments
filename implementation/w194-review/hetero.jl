# W-194 review (E-624, item 1): a recursion over a heterogeneous tree, whose types do not grow: `walk` is called at an
# abstract type's value, which a closed build splits over the types the build uses (A, C and the parametric E{Float64}).
# Inference compares a branch's instance with its caller's where the call's edge repeats (`walk` to `walk`), and a
# parametric member against an unparameterized one is "more complex" by `type_more_complex`. Does the build's queue
# leave a branch, and does the build then refuse a program whose recursion ends? Run in a process of a trimmed build
# (`--trim=safe --experimental`), through `typeinf_ext_toplevel` as a trimmed build's queue.
#     julia --startup-file=no --trim=safe --experimental hetero.jl
const CC = Base.Compiler
abstract type Node end
struct A <: Node; kids::Vector{Node}; end
struct C <: Node; kids::Vector{Node}; end
struct E{T} <: Node; v::T; end
kids(x::A) = x.kids
kids(x::C) = x.kids
kids(::E) = Node[]
function walk(x)
    s = 1
    for k in kids(x)
        s += walk(k)
    end
    return s
end
function main(args::Vector{String})::Cint
    println(Core.stdout, walk(A(Node[C(Node[E(1.0), A(Node[])]), E(2.0)])))
    return Cint(0)
end
println("# hetero: julia ", Base.GIT_VERSION_INFO.commit_short, ", trim process ", Base.JLOptions().trim != 0)
println("session: ", walk(A(Node[C(Node[E(1.0), A(Node[])]), E(2.0)])))
t = time()
ok = try
    CC.typeinf_ext_toplevel(Any[Core.svec(Cint, Tuple{typeof(main), Vector{String}})], [Base.get_world_counter()], CC.TRIM_SAFE, false)
    true
catch e
    println("the verifier: ", first(split(sprint(showerror, e), '\n')))
    false
end
println("hetero: queue ended in ", round(time() - t, digits = 2), " s; verified ", ok)
for m in methods(walk), mi in Base.specializations(m)
    mi isa Core.MethodInstance || continue
    println("  instance ", isdefined(mi, :cache) ? "with code    " : "without code ", mi.specTypes)
end
