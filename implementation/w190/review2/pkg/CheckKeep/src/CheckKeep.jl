# Review 2, addendum, probe P13: does a package image keep a check instance of the third version's kind (a
# CodeInstance under an owner of its own whose edge is the serving instance), and does a load validate it and
# store its backedges, with the runtime as it is? Three places to hold it:
#   A  in the cache chain of the package's own method (`jl_mi_cache_insert`);
#   B  in the cache chain of another image's method at a type of Julia's (Base's `length(::BitVector)`), pushed to the
#      build's newly inferred list as the cache's `setindex!` does;
#   C  in a global of the package only (a list of the library's own, without the runtime's help).
module CheckKeep
const CC = Base.Compiler
struct S end
helper(x) = 1
sz(s::S) = helper(s)          # A1: a method below the body will end it
sz2(s::S) = 1                 # A2: redefined at its signature in the session
szc(s::S) = 1                 # C
function made(f, tt; cache::Bool, newly::Bool = false)
    m = which(f, tt)
    mi = Base.specialize_method(m, Tuple{typeof(f), tt.parameters...}, Core.svec())
    Base.infer_return_type(f, tt)
    callee = mi.cache
    while callee.owner !== nothing; callee = callee.next; end
    edges = Core.svec(callee)
    w = Base.get_world_counter()
    ci = Core.CodeInstance(mi, :member_check, callee.rettype, Any, nothing, nothing, zero(Int32), UInt(w), typemax(UInt),
                           zero(UInt32), nothing, nothing, edges)
    Base.invoke_in_typeinf_world(CC.store_backedges, ci, edges)
    cache && ccall(:jl_mi_cache_insert, Cvoid, (Any, Any), mi, ci)
    newly && ccall(:jl_push_newly_inferred, Cvoid, (Any,), ci)
    return ci
end
made(sz, Tuple{S}; cache = true)
made(sz2, Tuple{S}; cache = true)
made(length, Tuple{BitVector}; cache = true, newly = true)
const HELD = Any[made(szc, Tuple{S}; cache = false)]
end
