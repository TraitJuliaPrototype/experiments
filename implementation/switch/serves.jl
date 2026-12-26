# what of the library serves the present check alone: the top-level definitions of src/ as a graph of names (a definition uses the names in it),
# reached from everything but the present check's own entries CUT.     julia serves.jl <TraitWorld>
# A name two files define is one node (so a count is a lower bound); lines run from the end of the definition before (its comments are its own).
const SRC = joinpath(ARGS[1], "src")
# (a refusal by either engine is a `PackageCheckError` since stage turn: it stays)
const CUT = Set([:check_fully_typed, :_check_methods, :check_method, :_surface_calls_report, :_RESIDUALS_PRESENT, :_checked_declared])
# (what the two hooks of the check keep once the present check's half is out of them)
const HOOK = Dict(:_package_check_at_end => Set([:_module_mode, :use_bounds, :check_at_end]),
                  :_package_check_edit => Set([:_edit_keys, :_PACKAGE_CHECKED, :_REACHED_KEYS, :_ENTRY_REACH, :_method_in_table, :check_edit, :bounds_entries, :_module_mode]))
struct Def; file::String; names::Vector{Symbol}; uses::Set{Symbol}; lines::UnitRange{Int}; root::Bool; end
syms!(s, x) = (x isa Symbol ? push!(s, x) : x isa QuoteNode ? syms!(s, x.value) : x isa Expr && foreach(a -> syms!(s, a), x.args); s)
function named(x)      # the names a top-level expression defines
    x isa Expr || return Symbol[]
    x.head in (:macrocall,) && return x.args[1] isa Symbol && x.args[1] in (Symbol("@doc"), Symbol("@inline"), Symbol("@noinline")) || x.args[1] isa GlobalRef ? named(x.args[end]) : [gensym()]
    x.head in (:function, :(=)) && return x.args[1] isa Symbol ? [x.args[1]] : named_sig(x.args[1])
    x.head === :struct && return named_sig(x.args[2])
    x.head in (:const, :global) && return named(x.args[1])
    x.head in (:abstract, :primitive) && return named_sig(x.args[1])
    x.head === :macro && return [Symbol("@", named_sig(x.args[1])[1])]
    return Symbol[]
end
named_sig(s) = s isa Symbol ? [s] : s isa Expr ? (s.head in (:call, :where, :(::), :<:, :curly) ? named_sig(s.args[1]) : s.head === :. ? [Symbol(string(s))] : s.head === :tuple ? reduce(vcat, named_sig.(s.args)) : Symbol[]) : Symbol[]
defs = Def[]
function walk!(file, ex, from)
    line = 1; last_ = from
    for x in ex.args
        x isa LineNumberNode && (line = x.line; continue)
        x isa Expr && x.head === :macrocall && x.args[end] isa Expr && x.args[end].head === :module && (x = x.args[end])      # (a module's docstring)
        if x isa Expr && x.head === :module; walk!(file, x.args[3], line); continue; end
        push!(defs, Def(file, named(x), syms!(Set{Symbol}(), x), line:line, false))
    end
end
total = Dict{String,Int}()
for f in filter(endswith(".jl"), readdir(SRC))
    text = read(joinpath(SRC, f), String); n0 = length(defs); total[f] = countlines(joinpath(SRC, f))
    walk!(f, Meta.parseall(text; filename = f), 1)
    for i in n0+1:length(defs)      # each to the start of the next, comments before a definition its own
        e = i < length(defs) ? defs[i+1].lines.start - 1 : total[f]; ls = split(text, '\n')
        while i < length(defs) && e > defs[i].lines.start && (isempty(strip(ls[e])) || startswith(ls[e], "#")); e -= 1; end
        s = i == n0 + 1 ? defs[i].lines.start : last(defs[i-1].lines) + 1
        defs[i] = Def(f, defs[i].names, defs[i].uses, s:max(e, s), isempty(defs[i].names) || any(n -> occursin(r"^(Base|CC|Core)\.", string(n)) || startswith(string(n), "##"), defs[i].names))
    end
end
by = Dict{Symbol,Vector{Int}}(); for (i, d) in enumerate(defs), n in d.names; push!(get!(() -> Int[], by, n), i); end
used = Set{Symbol}(); for d in defs, u in d.uses; u in d.names || push!(used, u); end
function reach(cut)
    seen = Set{Int}(); st = Int[]
    # roots: what nothing in the library names, the exports, a method of Base's (when a name of its own in its signature is reached: taken as a root)
    for (i, d) in enumerate(defs); (d.root || !any(in(used), d.names)) && !any(in(cut), d.names) && push!(st, i); end
    while !isempty(st)
        i = pop!(st); i in seen && continue; push!(seen, i); d = defs[i]
        d.names == [] && :precompile in d.uses && continue
        h = isempty(cut) || isempty(d.names) ? nothing : get(HOOK, d.names[1], nothing)
        for u in (h === nothing ? d.uses : h); u in cut && continue; append!(st, get(by, u, Int[])); end
    end
    seen
end
a = reach(Set{Symbol}())
lost = [d for (i, d) in enumerate(defs) if !(i in a) && !isempty(d.names)]
println("(reached from nowhere, so in no count: $(sum(d -> length(d.lines), lost; init = 0)) lines, ", join([d.names[1] for d in lost], ", "), ")")
# step 1: the module's end and the edit are the engine's. Step 2: rule 10's judge after a definition too (`_judge_results`, which asks `_check_methods`). Step 3: the second net's type tests
# (gate n96: the engine refuses such a call itself)
STEPS = ["the module's end and the edit" => setdiff(CUT, [:_check_methods]), "rule 10 after a definition" => CUT, "the net's type tests" => union(CUT, [:_TESTED, :_tested_items!, :_declared_types])]
before = a
for (what, cut) in STEPS
    b = reach(cut); g = 0; ds0 = [defs[i] for i in setdiff(before, b)]; global before = b
    println("\n== after ", what)
    for f in sort(unique(d.file for d in ds0); by = f -> -sum(length(d.lines) for d in ds0 if d.file == f))
        ds = [d for d in ds0 if d.file == f]; n = sum(d -> length(d.lines), ds); g += n
        println(rpad(f, 18), lpad(n, 6), " of ", total[f], ": ", join(["$(d.names[1]) $(length(d.lines))" for d in sort(ds; by = d -> d.lines.start) if !isempty(d.names)], ", "))
    end
    println("$g lines of ", sum(values(total)))
end
