# open issue 294 (f294), E-605: fully typed mode's faults in a session, per code instance, before and after the rule.
# Runs the comparison set's session programs (the must-refuse corpus' rows, packages and programs; E-597's CP rows; its
# two session programs), as fta3b's shadow.jl runs them, then lists every code instance of the session (Julia's owner,
# valid now): its instance, its policy, its method's fully typed mode, its bits (`nortsite`, `nodyncall`), and whether its
# code starts with fully typed mode's check (`fully_typed_fault`: a method in the mode, compiled by facts, a bit cleared).
#     julia -t1 --startup-file=no --project=<TraitWorld> faults.jl <out.tsv>
# With `verify <keys.tsv>` it re-derives, after the same runs, the optimized code of each listed instance at its policy
# and lists every call left in it on a path that returns (a call a session dispatches when it runs) and whether it raises
# `MethodError` in a split's rest: the instances whose fault the rule removed must leave no such call (I1's direction).
#     julia -t1 --startup-file=no --project=<TraitWorld> faults.jl <out.txt> verify <keys.tsv>
using TraitWorld, Test
const CC = Base.Compiler
const CORPUS = joinpath(@__DIR__, "..", "must-refuse", "rows")
const PROBE2 = joinpath(@__DIR__, "..", "fta3", "probe2.jl")
say(xs...) = (println(stderr, xs...); flush(stderr))

function load_rows()
    rs = Dict{String,Any}()
    for f in sort(readdir(CORPUS))
        endswith(f, ".jl") || continue
        r = Base.include(Module(), joinpath(CORPUS, f))
        rs[r.id] = r
    end
    return rs
end
function run_row(r)
    src = replace(r.package, "@enforce_fully_typed" => "@warn_not_fully_typed")
    try Test.collect_test_logs(() -> include_string(Main, src)) catch end
    haskey(r, :program) && run_program(r.program)
end
function run_program(program)
    Test.collect_test_logs(() -> include_string(Main, program))
    pname = Symbol(match(r"module\s+(\w+)", program).captures[1])
    P = Base.invokelatest(getglobal, Main, pname)
    mainf = Base.invokelatest(getglobal, P, :main)
    Base.invokelatest(precompile, mainf, (Vector{String},))
    try Base.invokelatest(fully_typed, mainf, (Vector{String},)) catch end
end
function probe2_const(name::String)
    src = read(PROBE2, String)
    i = findfirst("const $name = ", src)
    ex, _ = Meta.parse(src, first(i))
    return Core.eval(Module(), ex.args[1].args[2])
end

rows = load_rows()
ids = split(read(joinpath(@__DIR__, "..", "fta3-review", "logs", "all-row-ids.txt"), String))
for id in ids
    try run_row(rows[String(id)]) catch e; say("row ", id, " failed: ", first(sprint(showerror, e), 300)) end
end
for r in probe2_const("CP_ROWS")
    try run_row(r) catch e; say("row ", r.id, " failed: ", first(sprint(showerror, e), 300)) end
end
for name in ("SESSION_PROGRAM", "SESSION_PROGRAM_2")
    try run_program(probe2_const(name)) catch e; say(name, " failed: ", first(sprint(showerror, e), 300)) end
end

# every code instance of the session, Julia's owner, valid now
function session_codes()
    out = Any[]
    Base.visit(Core.methodtable) do m
        ft = Int(CC.method_fully_typed(m))
        for mi in Base.specializations(m)
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                if ci.owner === nothing && ci.max_world == typemax(UInt)
                    push!(out, (mi, ci, ft))
                end
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
key(mi) = replace(string(mi.specTypes), r"\s+" => " ")

out = ARGS[1]
if length(ARGS) >= 3 && ARGS[2] == "verify"
    want = Set{Tuple{String,Bool}}()
    for l in eachline(ARGS[3])
        f = split(l, '\t')
        push!(want, (String(f[1]), f[2] == "true"))
    end
    world = Base.get_world_counter()
    val(a) = a isa GlobalRef ? (isdefined(a.mod, a.name) ? getglobal(a.mod, a.name) : nothing) : a isa QuoteNode ? a.value : a
    open(out, "w") do io
        for (mi, ci, ft) in session_codes()
            facts = CC.ci_policy_facts(ci)
            (key(mi), facts) in want || continue
            e = CC.decode_effects(ci.ipo_purity_bits)
            println(io, "== ", key(mi), " facts ", facts, " mode ", ft, " nortsite ", CC.is_nortsite(e), " nodyncall ", CC.is_nodyncall(e))
            interp = CC.NativeInterpreter(world; facts)
            res = try Base.code_typed_by_type(mi.specTypes; optimize = true, interp) catch err; err end
            if !(res isa Vector) || length(res) != 1
                println(io, "   (not re-derived: ", res isa Vector ? length(res) : first(sprint(showerror, res), 200), ")")
                continue
            end
            src, rt = res[1]
            src isa Core.CodeInfo || (println(io, "   (no code: constant)"); continue)
            # the blocks from which a path returns a value (as `note_dynamic_calls!` reads them, here on the CodeInfo)
            cfg = CC.compute_basic_blocks(src.code)
            nb = length(cfg.blocks)
            normal = falses(nb)
            work = Int[]
            for b in 1:nb
                t = src.code[last(cfg.blocks[b].stmts)]
                (t isa Core.ReturnNode && isdefined(t, :val)) && (normal[b] = true; push!(work, b))
            end
            while !isempty(work)
                b = pop!(work)
                for p in cfg.blocks[b].preds
                    (p >= 1 && !normal[p]) && (normal[p] = true; push!(work, p))
                end
            end
            left = String[]
            raises = 0
            for b in 1:nb, i in cfg.blocks[b].stmts
                st = src.code[i]
                Meta.isexpr(st, :call) || continue
                f = val(st.args[1])
                f === Core.throw_methoderror && (raises += 1; continue)
                (f isa Core.Builtin || f isa Core.IntrinsicFunction) &&
                    !(f === Core._apply_iterate || f === Core._call_latest || f === Core.invoke_in_world || f === Core.invoke) && continue
                normal[b] || continue
                src.ssavaluetypes[i] === Union{} && continue
                push!(left, string(i, ": ", st))
            end
            println(io, "   raises MethodError in a rest: ", raises, "; calls left on a path that returns: ", length(left))
            for l in left; println(io, "     ", first(l, 300)); end
        end
    end
else
    n = Ref(0)
    open(out, "w") do io
        println(io, "instance\tfacts\tmode\tnortsite\tnodyncall\tcheck")
        for (mi, ci, ft) in session_codes()
            facts = CC.ci_policy_facts(ci)
            e = CC.decode_effects(ci.ipo_purity_bits)
            rt, dyn = CC.is_nortsite(e), CC.is_nodyncall(e)
            check = ft != 0 && facts && !(rt && dyn)
            println(io, key(mi), '\t', facts, '\t', ft, '\t', rt, '\t', dyn, '\t', check)
            n[] += 1
        end
    end
    say("faults.jl: ", n[], " code instances written to ", out, " (julia ", Base.GIT_VERSION_INFO.commit_short, ")")
end
