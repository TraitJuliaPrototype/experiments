# Review of open issue 294's rule (f294), probe p4: a sample of E-605's 547 code instances whose `nodyncall` the rule
# sets (the stage's keys-f1.tsv), in a fresh session with no package loaded: the system image's code instance of each
# (built with the build's own rule), its bit, and its code re-derived at its policy (optimized): a call left on a path
# that returns, and `MethodError` rests. On julia `f294` the bit should be set and no call left; on `next` the bit cleared.
#     julia p4.jl <keys.tsv> <n>
using Test, Markdown
const CC = Base.Compiler
const Compiler = Base.Compiler
keys_ = [split(l, '\t') for l in eachline(ARGS[1])]
n = parse(Int, ARGS[2])
world = Base.get_world_counter()
val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
function codes(mi)
    out = Core.CodeInstance[]
    isdefined(mi, :cache) || return out
    ci = mi.cache
    while true
        (ci.owner === nothing && ci.max_world == typemax(UInt)) && push!(out, ci)
        isdefined(ci, :next) || break
        ci = ci.next
    end
    return out
end
function left_calls(ir)
    blocks = ir.cfg.blocks; nb = length(blocks); normal = falses(nb); work = Int[]
    for b in 1:nb
        t = ir[Core.SSAValue(last(blocks[b].stmts))][:stmt]
        (t isa Core.ReturnNode && isdefined(t, :val)) && (normal[b] = true; push!(work, b))
    end
    while !isempty(work)
        b = pop!(work)
        for p in blocks[b].preds
            (p >= 1 && !normal[p]) && (normal[p] = true; push!(work, p))
        end
    end
    left = String[]; raises = 0
    for b in 1:nb, i in blocks[b].stmts
        inst = ir[Core.SSAValue(i)]; st = inst[:stmt]
        Meta.isexpr(st, :call) || continue
        f = CC.singleton_type(CC.argextype(st.args[1], ir))
        f === Core.throw_methoderror && (raises += 1; continue)
        normal[b] || continue
        inst[:type] === Union{} && continue
        if f isa Core.Builtin || f isa Core.IntrinsicFunction
            (f === Core._apply_iterate || f === Core._call_latest || f === Core.invoke_in_world || f === Core.invoke) || continue
        end
        push!(left, first(string(i, ": ", st), 200))
    end
    return left, raises
end
println("# p4 julia ", Base.GIT_VERSION_INFO.commit_short)
done = 0; set = 0; cleared = 0; lefts = 0
for k in keys_
    global done, set, cleared, lefts
    done >= n && break
    occursin("Main.", k[1]) && continue
    tt = try Core.eval(Main, Meta.parse(k[1])) catch; continue end
    tt isa Type || continue
    facts = k[2] == "true"
    ms = try Base._methods_by_ftype(tt, -1, world) catch; continue end
    ms isa Vector || continue
    i = findfirst(m -> m.spec_types == tt && m.fully_covers, ms)
    i === nothing && continue
    mi = CC.specialize_method(ms[i])
    cis = filter(ci -> CC.ci_policy_facts(ci) == facts, codes(mi))
    isempty(cis) && continue
    e = CC.decode_effects(cis[1].ipo_purity_bits)
    ir = try first(CC.typeinf_ircode(CC.NativeInterpreter(world; facts), mi, nothing)) catch err; err end
    ir isa CC.IRCode || continue
    left, raises = left_calls(ir)
    done += 1; CC.is_nodyncall(e) ? (set += 1) : (cleared += 1); lefts += !isempty(left)
    println(rpad(k[1], 90), " facts ", facts, " nodyncall ", CC.is_nodyncall(e), " | MethodError rests ", raises, " | calls left ", length(left))
    for l in left; println("     ", l); end
end
println("sampled ", done, ": nodyncall set ", set, ", cleared ", cleared, "; with a call left on a path that returns ", lefts)
