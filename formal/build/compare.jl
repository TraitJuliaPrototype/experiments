# The other reader (E-1031): takes programs with the model's answers from the binary `compare` (Compare.lean), asks the build the
# same, counts, and makes each kind of disagreement small by machine.
#     julia compare.jl <binary> <seed> <from> <to>     prints COUNT lines, and SMALL blocks with the smallest programs
using TraitWorld
const TW = TraitWorld
const BIN, SEED, FROM, TO = ARGS[1], ARGS[2], parse(Int, ARGS[3]), parse(Int, ARGS[4])
const KEEP = parse(Int, get(ENV, "KEEP", "1"))             # how many of a kind are made small, by all processes of a run together
const CLAIMS = get(ENV, "CLAIMS", mktempdir())              # where they say which
const DETAIL = haskey(ENV, "DETAIL")                       # a line for each disagreement, to compare two builds by
claim(kind) = any(i -> try mkdir(joinpath(CLAIMS, string(hash(kind), "-", i))); true catch; false end, 1:KEEP)

struct Def; tag::String; verdict::String; why::String; src::String; end
struct Call; which::String; out::String; f::String; args::String; end
struct Sub; w::String; z::String; a::String; b::String; end
struct Prog; id::String; full::Bool; defs::Vector{Def}; pairs::Vector{Tuple{Int,Int,String}}; ordered::Vector{Set{Int}}; calls::Vector{Call}; subs::Vector{Sub}; end
"A disagreement: its kind (what is asked, the model's answer, the build's), and the question's place."
struct Dis; kind::String; what::Symbol; at::Int; says::String; end

function read_programs(io)
    out = Prog[]; cur = nothing
    for l in eachline(io)
        p = split(l, '\t'); t = p[1]
        if t == "PROGRAM"; cur = Prog(p[2], p[3] == "full", Def[], Tuple{Int,Int,String}[], Set{Int}[], Call[], Sub[])
        elseif t == "END"; push!(out, cur)
        elseif t == "PAIR"; push!(cur.pairs, (parse(Int, p[2]), parse(Int, p[3]), p[4]))
        elseif t == "NARROWER"; push!(cur.ordered, Set((parse(Int, p[2]), parse(Int, p[3]))))
        elseif t == "CALL"; push!(cur.calls, Call(p[2:5]...))
        elseif t == "SUB"; push!(cur.subs, Sub(p[2:5]...))
        else push!(cur.defs, Def(p...)) end
    end
    return out
end

errtop(e) = (while e isa LoadError; e = e.error; end; e)
say(e) = first(replace(sprint(showerror, e), '\n' => " | "), 400)
const NOW = Ref{Any}(nothing)             # the program being defined, and what its definitions raised
function define(M, k)
    p, raised = NOW[]
    try Core.eval(M, Meta.parseall(p.defs[k].src; filename = "prog", lineno = k)) catch e; raised[k] = errtop(e) end
    nothing
end
const MADE = Ref(0)
const COUNTS = Dict{String,Int}()
count!(k, on) = on && (COUNTS[k] = get(COUNTS, k, 0) + 1)

"The program as a module of the build, and the verdict of each definition."
function make(p::Prog, full::Bool)
    raised = Dict{Int,Any}(); NOW[] = (p, raised)
    names = unique(String[m.captures[1] for d in p.defs for m in eachmatch(r"(?:^struct |^@trait |^function |begin |; )(\w+)[({ ;]", d.src)])
    filter!(x -> !(x in ("a", "b", "x", "y", "z")), names)
    name = "P$(MADE[] += 1)"
    src = "module $name\nusing TraitWorld\n" * (full ? "@enforce_fully_typed @trait_module\n" : "@trait_module bounded = false\n") * "export " * join(names, ", ") * "\n" *
          join(("Main.define(@__MODULE__, $k)\n" for k in eachindex(p.defs))) * "end"
    atend = nothing
    try Core.eval(Main, Meta.parse(src)) catch e; atend = errtop(e) end
    M = Base.invokelatest(getglobal, Main, Symbol(name))
    return M, raised, atend
end

"The build's verdict of each definition: taken, refused and why, or gone (an error that left no method)."
function verdicts(p::Prog, raised, atend)
    vs = Any[("taken", "", "") for _ in p.defs]
    for (k, e) in raised; vs[k] = ("raised", string(nameof(typeof(e))), say(e)); end
    atend === nothing && return vs, ""
    atend isa TW.PackageCheckError || return vs, string(nameof(typeof(atend)), ": ", say(atend))
    for v in atend.report.verdicts
        v.verdict === :pass && continue
        k = v.method.file === :prog ? Int(v.method.line) : 0
        (1 <= k <= length(p.defs) && p.defs[k].tag == "METHOD") || continue
        f = first(v.faults)
        vs[k] = (v.verdict === :refused ? "refused" : string(v.verdict), string(f.kind), join((first(string(g.what), 250) for g in v.faults), " || "))
    end
    return vs, isempty(atend.report.surface) ? "" : "surface " * join(unique(string("rule ", s.rule) for s in atend.report.surface), ", ")
end

# is a call without a method one that two methods fit?
function tied(@nospecialize(sig), world)
    a = Ref{Int32}(0)
    ms = Base._methods_by_ftype(sig, nothing, -1, world, true, Ref(typemin(UInt)), Ref(typemax(UInt)), a)
    return !(ms === nothing || isempty(ms))
end
function which_of(p, f, args)
    sig = Tuple{typeof(f), map(typeof, args)...}
    world = Base.get_world_counter()
    tied(sig, world) || return "none"
    m = Base._which(sig; world, raise = false)
    m === nothing && return "tied"
    m = m.method
    m.file === :prog || return "box"            # a method that the library wrote
    return p.defs[m.line].tag == "METHOD" ? string(m.line) : "box"
end
function outcome(f, args)
    try ("value", Base.invokelatest(f, args...)) catch e
        if e isa MethodError
            e.f === convert && return ("convert", say(e))
            n = string(e.f isa Union{Type,Function} ? nameof(e.f) : typeof(e.f))
            return (Base.invokelatest(tied, Tuple{Core.Typeof(e.f), map(typeof, e.args)...}, Base.get_world_counter()) ? "tied $n" : "nomethod $n", say(e))
        end
        # a value that is not in the trait, put in its box: Julia's `new` raises, where another place has no `convert`
        e isa TypeError && occursin("in new, expected", say(e)) && return ("convert", say(e))
        e isa ArgumentError && occursin("is not a declared field", say(e)) && return ("nofield", say(e))
        (e isa FieldError ? "nofield" : e isa StackOverflowError ? "fuel" : string(nameof(typeof(e))), say(e))
    end
end
class(s) = String(first(split(s, ' ')))

# what a refusal is about, so that each sort is looked at: the function of the build's first fault; the place of the model's
about(says) = (m = match(r"Tuple\{(typeof\(convert\)|Type\{|[^,]*Core|[^,}]*)", says); m === nothing ? "" : m.captures[1] == "typeof(convert)" ? ", a conversion" : m.captures[1] == "Type{" ? ", a constructor" : ", a function")
function place(d)
    m = match(r"\)::(\w+)(\{?)", d.src)
    (class(d.why) == "result" && m !== nothing) || return occursin("convert(", d.why) ? ", a conversion" : ""
    return " at " * (m.captures[1] == "Dynamic" ? "a box" : m.captures[1] in ("X", "Y") ? "a trait" : m.captures[1] in ("T", "Q") ? "a variable" : m.captures[1] == "Union" ? "a union" : m.captures[2] == "{" ? "a type with parameters" : "a type")
end
isrule22(e) = e isa TW.DeclarationError && occursin("do not nest", sprint(showerror, e))
places(e) = Int[parse(Int, m.captures[1]) for m in eachmatch(r"prog:(\d+)", sprint(showerror, e))]

"All disagreements on one program. `counting`: add what was asked to the counts."
function ask(p::Prog, counting::Bool)
    out = Dis[]
    counting && count!("programs " * (p.full ? "full" : "plain"), true)
    M = nothing; refused = true; mine = [d.verdict for d in p.defs]
    if p.full
        # the verdicts: a fully typed module, as a package is
        M, raised, atend = make(p, true)
        vs, other = verdicts(p, raised, atend)
        refused = atend !== nothing || !isempty(raised)
        bad = Set{Int}()                        # what the build refused for two methods' results
        for (k, e) in raised; isrule22(e) && union!(bad, places(e), k); end
        isrule22(atend) && union!(bad, places(atend))
        counting && !isempty(other) && !isrule22(atend) && count!("at the end: " * first(other, 60), true)
        atend === nothing || atend isa TW.PackageCheckError || isrule22(atend) || push!(out, Dis("at the end: $(nameof(typeof(atend)))", :def, 0, say(atend)))
        # (one pair settles the program: what is refused beside it may be the same fault)
        for (i, k, why) in p.pairs
            # (an error for another pair ends the module's check)
            isempty(bad) || i in bad || k in bad || continue
            hit = i in bad || k in bad || vs[i][1] != "taken" || vs[k][1] != "taken"
            count!("two methods' results: model refused, build $(hit ? "refused" : "taken")", counting)
            hit || push!(out, Dis("pair: model refused, build taken", :def, i, why))
        end
        if isempty(p.pairs) && !isempty(bad)
            how = any(o -> issubset(o, bad), p.ordered) ? "one narrower" : "neither narrower"
            count!("two methods' results, $how: model taken, build refused", counting)
            e = isrule22(atend) ? atend : first(e for (k, e) in raised if isrule22(e))
            push!(out, Dis("pair, $how: model taken, build refused", :def, 0, say(e)))
        end
        isempty(p.pairs) && isempty(bad) && for (k, d) in enumerate(p.defs)
            v = vs[k]; theirs = v[1] == "taken" ? "taken" : "refused"
            d.tag == "TYPE" && (theirs == "taken" || push!(out, Dis("type: $(v[2])", :def, k, v[3])); continue)
            # a module that an error ended early has no verdict of its methods
            d.tag == "METHOD" && v[1] == "taken" && any(x -> x isa Exception, values(raised)) && !(atend isa TW.PackageCheckError) && continue
            what = d.tag == "MEMBER" ? "member" : "method"
            count!("$what: model $(mine[k]), build $theirs", counting)
            mine[k] == theirs || d.verdict == "replaced" || push!(out, Dis(theirs == "taken" ? "$what: model refused ($(class(d.why))$(place(d))), build taken" : "$what: model taken, build $(v[1]) $(v[2])$(about(v[3]))", :def, k, v[3]))
        end
    end
    if refused
        # the calls are asked where nothing is refused for its typing
        M, raised, atend = make(p, false)
        atend === nothing || push!(out, Dis("plain module, at the end: $(nameof(typeof(atend)))", :def, 0, say(atend)))
        for (k, d) in enumerate(p.defs)
            d.tag == "METHOD" && haskey(raised, k) && push!(out, Dis("plain module, a method raises: $(nameof(typeof(raised[k])))", :def, k, say(raised[k])))
            p.full || d.tag != "MEMBER" || count!("member: model $(mine[k]), build $(haskey(raised, k) ? "refused" : "taken")", counting)
            d.tag == "MEMBER" && haskey(raised, k) == (mine[k] == "taken") && push!(out, Dis("plain module, member: model $(mine[k]), build $(haskey(raised, k) ? "refused" : "taken")", :def, k, haskey(raised, k) ? say(raised[k]) : ""))
        end
        any(d -> startswith(d.kind, "plain module"), out) && (count!("programs whose definitions differ: no calls asked", counting); return out)
    elseif any(d -> startswith(d.kind, "member"), out); count!("programs whose definitions differ: no calls asked", counting); return out
    end
    count!("calls asked in " * (refused ? "a plain module" : "a checked module"), counting)
    for (k, c) in enumerate(p.calls)
        args = Base.invokelatest(Core.eval, M, Meta.parse("(" * c.args * ",)"))
        f = Base.invokelatest(getglobal, M, Symbol(c.f))
        w = Base.invokelatest(which_of, p, f, args)
        kw = x -> x in ("none", "tied", "box", "fuel") ? x : "method"
        count!("which: model $(kw(c.which)), build $(w == c.which ? "the same" : kw(w))", counting)
        w == c.which || push!(out, Dis("which: model $(kw(c.which)), build $(kw(w) == kw(c.which) ? "another" : kw(w))", :call, k, "$(c.which) and $w"))
        if class(c.out) == "fuel" || c.which == "fuel"; count!("run: not asked, the model ran out of fuel", counting); continue; end
        o, x = outcome(f, args)
        mine = class(c.out)
        ok = if mine == "value" && o == "value"
            x === Base.invokelatest(Core.eval, M, Meta.parse(c.out[7:end]))
        else c.out == o end
        count!("run: model $mine, build $(ok ? "the same" : class(o))", counting)
        refused || w in ("none", "tied") || class(o) != "nomethod" || count!("a checked module, the method is entered and the run lacks a method, on both", counting && ok)
        ok || w != c.which || push!(out, Dis("run: model $mine, build $(class(o) == mine ? "another" : class(o))", :call, k, "$(c.out) and $o $(o == "value" ? repr(x) : x)"))
    end
    for (k, s) in enumerate(p.subs)
        A, B = Core.eval(M, Meta.parse(s.a)), Core.eval(M, Meta.parse(s.b))
        # (in the newest world: this function runs in the world it was called in, and `<:` asks the memberships of that one)
        w, z = string(Int(Base.invokelatest(<:, A, B))), string(Int(Base.invokelatest(Base.subtype_declared, A, B)))
        count!("subtype: model $(s.w), build $w", counting); count!("declared subtype: model $(s.z), build $z", counting)
        w == s.w || push!(out, Dis("subtype: model $(s.w), build $w", :sub, k, ""))
        z == s.z || push!(out, Dis("declared subtype: model $(s.z), build $z", :sub, k, ""))
    end
    return out
end
safe(p, counting) = try ask(p, counting) catch e; [Dis("tool: " * first(say(errtop(e)), 120), :def, 1, "")] end

"Steps of the binary as long as a disagreement of the kind stays."
function small(p::Prog, d::Dis, budget::Float64)
    seed, n = split(p.id, '.'); path = Int[]; t0 = time()
    children() = (ps = read_programs(IOBuffer(read(`$BIN step $seed $n $path`))); (ps[1], ps[2:end]))
    cur, says = p, d.says
    # first the one question
    nc = length(p.calls); nq = nc + length(p.subs)
    nq > 1 && push!(path, d.what === :def ? 0 : d.what === :call ? d.at : nc + d.at)
    cur, kids = children()
    k = 1; since = 0
    while time() - t0 < budget && !isempty(kids) && since < length(kids)
        k > length(kids) && (k = 1)
        ds = safe(kids[k], false); i = findfirst(x -> x.kind == d.kind, ds)
        if i === nothing; k += 1; since += 1
        else push!(path, k - 1); says = ds[i].says; cur, kids = children(); since = 0 end
    end
    return cur, says, path, since >= length(kids)
end
function show_small(p::Prog, d::Dis)
    q, says, path, done = small(p, d, 25.0)
    println("SMALL\t", d.kind, "\t", p.id, "\t", sum(length(x.src) for x in q.defs), "\t", done ? "smallest" : "time is up", "\t", join(path, ' '))
    println("   # build: ", says)
    for (k, x) in enumerate(q.defs); println("   ", x.src, x.verdict == "taken" ? "" : "      # model: $(x.verdict), $(x.why)"); end
    for c in q.calls; println("   ", c.f, "(", c.args, ")      # model: method ", c.which, ", ", c.out); end
    for (i, k, why) in q.pairs; println("      # model: the results of ", i, " and ", k, " do not fit: ", why); end
    for s in q.subs; println("   ", s.a, " <: ", s.b, "      # model: ", s.w, ", declared ", s.z); end
    println("END"); flush(stdout)
end

for p in read_programs(IOBuffer(read(`$BIN gen $SEED $FROM $TO`)))
    for d in safe(p, true)
        count!("DIS " * d.kind, true)
        DETAIL && println(join(("DETAIL", p.id, d.what, d.at, d.kind, d.at > 0 && d.what === :def ? p.defs[d.at].src : "", d.says), '\t'))
        claim(d.kind) && show_small(p, d)
    end
end
for (k, n) in sort!(collect(COUNTS)); println("COUNT\t", n, "\t", k); end
println("DONE")
