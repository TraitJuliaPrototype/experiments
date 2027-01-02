# Gate (findings 410 to 414, 423; stage ne8b): what a kept verdict rests on is noted where the bounds engine asks it. Every place in
# `src/bounds.jl` that asks the world on its own, outside the functions that note a question (`ask_lookup`, `ask_below`,
# `ask_meet`, `asked!`), is named in `../ne8b/asks-allowed.txt` with the reason why it needs no note there.
# A place is <function>|<what is asked>, with its count: a new one, one more or one fewer of a kind in a function, or one with no
# reason fails. It reads the source: it knows a question by its name, and sees none asked inside a compiler function (424, 426).
# (The tool is the review's, `../ne8b-review/asklint.jl` on `ne8-review`, E-768. The control: a place added to the source fails.)
# project: TraitWorld
#     julia --project=<TraitWorld tree> n170_bounds_asks_noted.jl
const ASKS = Set(split("lookup typeintersect jl_type_intersection jl_type_intersection_with_env jl_types_equal jl_type_morespecific _methods_by_ftype " *
    "findall _findsup matches_of declared_function_result declared_call_result declared_operation_result declared_entries_trusted declared_typename operation_entries! " *
    "callable_result callable_args passed discharged residuals_of read_by_check check_signature_of _served_check_signature _serves_operation _is_operation_fn " *
    "check_signature check_signatures package_entries _member_instance_at getglobal isdefinedglobal isdefined_global isconst methods which hasmethod applicable return_type return_types " *
    "typeinf_ext typeinf_frame typeinf_edge infer_effects abstract_eval_partition_load ispublic typejoin promote_typejoin issubtype apply_type is_member ismember"))
const NOTERS = Set(split("ask_lookup ask_below ask_meet asked! lookup answer_of invoke_answer global_answer"))
const TABLES = Set([:PASSED, :READ, :RESIDUALS])
name(x) = x isa Symbol ? x : x isa QuoteNode && x.value isa Symbol ? x.value : x isa Expr && x.head === :. && length(x.args) == 2 ? name(x.args[2]) :
          x isa Expr && x.head in (:call, :where, :(::), :curly) && !isempty(x.args) ? name(x.args[1]) : nothing
const SITES = Dict{String,Vector{Int}}(); const LINE = Ref(0)
note(f, w) = push!(get!(Vector{Int}, SITES, "$f|$w"), LINE[])
function walk(x, f)
    x isa LineNumberNode && (LINE[] = x.line; return)
    x isa Expr || return
    h = x.head
    if h === :function || (h === :(=) && x.args[1] isa Expr && x.args[1].head in (:call, :where, :(::)))
        f == "top" && (n = name(x.args[1]); n === nothing || (f = string(n)))
        return foreach(a -> walk(a, f), x.args[2:end])
    end
    h in (:struct, :abstract, :where, :curly) && return
    h === :<: && length(x.args) == 2 && !(f in NOTERS) && note(f, "<:")
    if h === :call && !(f in NOTERS)
        n = name(x.args[1])
        n === :ccall && (n = name(x.args[2]))
        n !== nothing && string(n) in ASKS && note(f, n)
        n === :in && length(x.args) == 3 && name(x.args[3]) in TABLES && note(f, x.args[3])
        n in (:get, :haskey) && length(x.args) > 1 && x.args[2] in TABLES && note(f, x.args[2])
    end
    foreach(a -> walk(a, f), x.args)
end
function faults(src::String, allow)
    empty!(SITES); LINE[] = 0
    walk(Meta.parseall(src; filename = "bounds.jl"), "top")
    bad = String[]
    for (k, v) in sort!(collect(SITES); by = x -> minimum(x[2]))
        a = get(allow, k, nothing)
        why = a === nothing ? "not named in the allow list" : length(v) != a[1] ? "$(length(v)) places, the allow list has $(a[1])" : isempty(a[2]) ? "named with no reason" : continue
        push!(bad, "$k: $why (lines $(join(v, " ")))")
    end
    for k in sort!(collect(keys(allow))); haskey(SITES, k) || push!(bad, "$k: in the allow list, not in the source"); end
    return bad
end
allow = Dict{String,Tuple{Int,String}}()
for l in eachline(joinpath(@__DIR__, "..", "ne8b", "asks-allowed.txt"))
    (isempty(l) || l[1] == '#') && continue
    a = split(l, ' '; limit = 3); allow[a[1]] = (parse(Int, a[2]), strip(get(a, 3, "")))
end
src = read(joinpath(dirname(Base.active_project()), "src", "bounds.jl"), String)
# the controls: a question asked outside the noting functions, of three forms, each found
ok = true
for (what, line) in ("lookup" => "control_ask(st, a, b) = lookup(a, 4, st.world)", "<:" => "function control_ask(st, a, b)\n    return a <: b\nend",
                     "PASSED" => "control_ask(m) = get(PASSED, m, false)")
    n = count(startswith("control_ask|$what:"), faults(src * "\n" * line * "\n", allow))
    n == 1 || (println("the control ", what, ": found ", n, " times"); global ok = false)
end
bad = faults(src, allow)
foreach(x -> println("! ", x), bad)
println(length(SITES), " kinds of places, ", sum(length, values(SITES)), " places, ", length(bad), " faults")
ok &= isempty(bad)
println("n170: ", ok ? "OK" : "FAIL"); exit(ok ? 0 : 1)
