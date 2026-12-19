# W-195a review: calls that the runtime makes for a code's statement, which no call statement of the optimized code
# shows: `modifyfield!`'s operator (`@atomic a.x += 1`) and a task's body (`Task`, `schedule`, `wait`). For each fully
# typed function: its statements' heads, its LLVM's calls of the generic entry, its bits. Run under the record oracle
# (session.jl) to see whether it names them.
#     julia p_missed.jl
using InteractiveUtils
const CC = Base.Compiler
mutable struct AX; @atomic x::Int; end
eval(Base.pushmeta!(:(ftm(a::AX) = (@atomic a.x += 1)), :fully_typed_warn))
eval(Base.pushmeta!(:(ftt(x::Int) = (t = Task(() -> x + 1); schedule(t); wait(t); nothing)), :fully_typed_warn))
ftm(AX(1)); ftt(1)
for (f, tt) in ((ftm, (AX,)), (ftt, (Int,)))
    ct = code_typed(f, tt)[1].first
    calls = [string(st.head, " ", first(string(st), 90)) for st in ct.code if Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke) || Meta.isexpr(st, :foreigncall)]
    ll = sprint(io -> code_llvm(io, f, tt))
    mi = CC.specialize_method(only(Base._methods_by_ftype(Tuple{typeof(f), tt...}, 1, Base.get_world_counter())))
    ci = mi.cache
    while !(ci.owner === nothing && ci.max_world == typemax(UInt)); ci = ci.next; end
    e = CC.decode_effects(ci.ipo_purity_bits)
    println(nameof(f), ": nodyncall ", CC.is_nodyncall(e), "; the generic entry in its LLVM: ", occursin(r"apply_generic", ll),
            "; statements: ", join(calls, " | "))
end
