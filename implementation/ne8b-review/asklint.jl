# ne8b-review (E-768): the places where the bounds engine asks the world on its own, outside the functions that note a question.
#     julia asklint.jl <src/bounds.jl> [allow.txt]        one line per site; exit 1 on a site the allow list does not name
# A site is <function>|<what is asked>, with its count. The allow list gives each a count and a reason; a new site, or one more of a
# kind in a function, fails. It reads the source: it finds a question by its name, not one asked inside a compiler function it does not name.
const ASKS = Set(split("lookup typeintersect jl_type_intersection jl_type_intersection_with_env jl_types_equal jl_type_morespecific _methods_by_ftype " *
    "findall _findsup matches_of declared_function_result declared_call_result declared_operation_result declared_entries_trusted declared_typename operation_entries! " *
    "callable_result callable_args passed discharged residuals_of read_by_check check_signature_of _served_check_signature _serves_operation _is_operation_fn " *
    "check_signature package_entries _member_instance_at getglobal isdefinedglobal isdefined_global isconst methods which hasmethod applicable return_type return_types " *
    "typeinf_ext typeinf_frame typeinf_edge infer_effects abstract_eval_partition_load ispublic typejoin promote_typejoin issubtype apply_type is_member ismember"))
const NOTERS = Set(split("ask_lookup ask_below ask_meet asked! lookup answer_of invoke_answer global_answer"))
const TABLES = Set([:PASSED, :READ, :RESIDUALS])
name(x) = x isa Symbol ? x : x isa QuoteNode && x.value isa Symbol ? x.value : x isa Expr && x.head === :. && length(x.args) == 2 ? name(x.args[2]) :
          x isa Expr && x.head in (:call, :where, :(::), :curly) && !isempty(x.args) ? name(x.args[1]) : nothing
sites = Dict{String,Vector{Int}}(); line = Ref(0)
note(f, w) = push!(get!(Vector{Int}, sites, "$f|$w"), line[])
function walk(x, f)
    x isa LineNumberNode && (line[] = x.line; return)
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
walk(Meta.parseall(read(ARGS[1], String); filename = "bounds.jl"), "top")
allow = Dict{String,Tuple{Int,String}}()
length(ARGS) > 1 && for l in eachline(ARGS[2]); (isempty(l) || l[1] == '#') && continue; a = split(l, ' '; limit = 3); allow[a[1]] = (parse(Int, a[2]), get(a, 3, "")); end
bad = 0
for (k, v) in sort!(collect(sites); by = x -> minimum(x[2]))
    ok = get(allow, k, (0, ""))[1] >= length(v); global bad += !ok
    (length(ARGS) < 2 || !ok) && println(ok ? "  " : "! ", k, " ", length(v), "  lines ", join(v, " "))
end
println(length(sites), " kinds of sites, ", sum(length, values(sites)), " sites, ", bad, " not allowed"); exit(bad > 0)
