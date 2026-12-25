# census.jl (E-992): who owns what in a loaded session, and what its compiled code rests on.
#   julia --project=<env> census.jl Pkg1,Pkg2,...
# Part A, the ownership census: each method a package defines, by whether its definer owns the function or a type
#   it names. Part B, the edge census: each code instance's recorded edges by kind, and whether the signature is concrete.
# Runs on plain Julia v1.13.2 and on the changed Julia (there it also counts absence edges and the policy flags).
# It reports; it asserts nothing.
pkgs = isempty(ARGS) ? String[] : String.(split(ARGS[1], ","))
for p in pkgs
    @eval using $(Symbol(p))
end

const STD = Sys.STDLIB
# an extension's parent and triggers: from the loader's table, else from the parent's project file
const EXTINFO = Dict{Module, Any}()
function extinfo(r::Module)
    get!(EXTINFO, r) do
        id = Base.PkgId(r)
        if haskey(Base.EXT_PRIMED, id) && length(Base.EXT_PRIMED[id]) > 1
            v = Base.EXT_PRIMED[id]
            return (Symbol(v[1].name), Symbol[Symbol(t.name) for t in v[2:end]])
        end
        src = pathof(r)
        src === nothing && return nothing
        parts = splitpath(src)
        k = findlast(==("ext"), parts)
        (k === nothing || k < length(parts) - 2) && return nothing
        pf = Base.locate_project_file(joinpath(parts[1:k-1]...))
        pf isa String || return nothing
        d = Base.parsed_toml(pf)
        exts = get(d, "extensions", nothing)
        (exts isa Dict && haskey(exts, String(nameof(r)))) || return nothing
        t = exts[String(nameof(r))]
        return (Symbol(d["name"]), Symbol[Symbol(x) for x in (t isa String ? [t] : t)])
    end
end
# families: a package and its "Core", "Base", "API" split count as one owner where FAMILIES is set (a rough reading of names)
const FAMILIES = get(ENV, "CENSUS_FAMILIES", "0") == "1"
family(s::Symbol) = FAMILIES ? Symbol(replace(String(s), r"(Core|Base|API|Interface)$" => "")) : s
function owner(m::Module)
    r = Base.moduleroot(m)
    (r === Core || r === Base) && return :Julia
    r === Main && return :Main
    id = Base.PkgId(r)
    e = extinfo(r)
    e !== nothing && return family(e[1])   # an extension is its parent's
    p = pathof(r)
    (Base.in_sysimage(id) || (p !== nothing && startswith(p, STD))) && return :Julia   # Julia is one owner
    return family(Symbol(id.name))
end
extid(m::Module) = extinfo(Base.moduleroot(m)) === nothing ? nothing : Base.moduleroot(m)
triggers(r::Module) = extinfo(r)[2]
rootname(m::Module) = Symbol(nameof(Base.moduleroot(m)))

function names!(acc::Vector{Core.TypeName}, @nospecialize(t), depth::Int = 0)
    depth > 8 && return acc
    if t isa UnionAll
        names!(acc, Base.unwrap_unionall(t), depth)   # the type first (a type of many parameters is not cut by the depth), then its variables' bounds
        while t isa UnionAll
            names!(acc, t.var.ub, depth + 1); t = t.body
        end
    elseif t isa Union
        names!(acc, t.a, depth + 1); names!(acc, t.b, depth + 1)
    elseif t isa TypeVar
        names!(acc, t.ub, depth + 1)
    elseif t isa Core.TypeofVararg
        isdefined(t, :T) && names!(acc, t.T, depth + 1)
    elseif t isa DataType
        push!(acc, t.name)
        for p in t.parameters
            names!(acc, p, depth + 1)
        end
    end
    return acc
end

# the function a method belongs to: its type, its owner, and whether its name is exported or public where it lives
function fn_of(m::Method)
    sig = Base.unwrap_unionall(m.sig)::DataType
    ps = sig.parameters
    ft = ps[1]
    first_arg = 2
    if ft === typeof(Core.kwcall) && length(ps) >= 3
        ft = ps[3]; first_arg = 4
    end
    ft = Base.unwrap_unionall(ft)
    while ft isa TypeVar
        ft = Base.unwrap_unionall(ft.ub)
    end
    tn = nothing; pub = nothing
    if ft isa DataType && ft.name === Type.body.name            # a constructor: the function is the type's
        ns = names!(Core.TypeName[], ft.parameters[1])
        tn = isempty(ns) ? nothing : ns[1]
    elseif ft isa DataType
        tn = ft.name
    elseif ft isa Union
        ns = names!(Core.TypeName[], ft)
        tn = isempty(ns) ? nothing : ns[1]
    end
    tn === nothing && return (nothing, :unknown, nothing, first_arg)
    M = tn.module
    name = tn.singletonname
    # public where it is bound: walk from its module to the root
    pub = false
    Mi = M
    while true
        if isdefined(Mi, name) && (Base.isexported(Mi, name) || Base.ispublic(Mi, name))
            pub = true; break
        end
        P = parentmodule(Mi)
        P === Mi && break
        Mi = P
    end
    if !pub   # a name of a submodule that the root re-exports under the same name
        R = Base.moduleroot(M)
        pub = isdefined(R, name) && (Base.isexported(R, name) || Base.ispublic(R, name))
    end
    return (tn, owner(M), pub, first_arg)
end

const HAS_SETS = hasfield(Core.TypeName, :memberships)
isset(n::Core.TypeName) = HAS_SETS && ccall(:jl_is_open_set, Cint, (Any,), n.wrapper) != 0
struct Row
    setonly::Bool
    class::Symbol
    def::Symbol
    fown::Symbol
    pub::Bool
    ext::Bool
    fresh::Bool
    m::Method
end

function census_methods()
    rows = Row[]
    Base.visit(Core.methodtable) do m
        m isa Method || return
        d = owner(m.module)
        d === :Julia && return
        tn, fown, pub, first_arg = fn_of(m)
        tn === nothing && return
        sig = Base.unwrap_unionall(m.sig)::DataType
        ns = Core.TypeName[]
        for i in first_arg:length(sig.parameters)
            names!(ns, sig.parameters[i])
        end
        argowners = Symbol[owner(n.module) for n in ns]
        e = extid(m.module)
        own_type = d in argowners
        class = fown === d ? :own_function : own_type ? :foreign_function_own_type : :pirate
        fresh = true
        if e !== nothing
            ts = triggers(e)
            fresh = (rootname(tn.module) in ts) || any(n -> rootname(n.module) in ts, ns) || extowned(m.module, tn, ns)
        end
        setonly = class === :foreign_function_own_type && !any(i -> argowners[i] === d && !isset(ns[i]), eachindex(ns))
        push!(rows, Row(setonly, class, d, fown, pub === true, e !== nothing, fresh, m))
    end
    return rows
end
function argowners_of(m::Method)
    tn, fown, pub, first_arg = fn_of(m)
    sig = Base.unwrap_unionall(m.sig)::DataType
    ns = Core.TypeName[]
    for i in first_arg:length(sig.parameters)
        names!(ns, sig.parameters[i])
    end
    return Symbol[owner(n.module) for n in ns]
end
# a function or type the extension module itself defines is new with it
extowned(M::Module, tn, ns) = (r = Base.moduleroot(M); Base.moduleroot(tn.module) === r || any(n -> Base.moduleroot(n.module) === r, ns))

function top(io, title, v; n = 12)
    c = Dict{Any, Int}()
    for x in v
        c[x] = get(c, x, 0) + 1
    end
    println(io, "  ", title, ": ", join(["$(k) $(n_)" for (k, n_) in first(sort!(collect(c); by = last, rev = true), n)], ", "))
end

function report_methods(rows)
    println("## A. Ownership of the methods that packages define (Julia's own left out)")
    println("methods: ", length(rows), "; by definer: ", length(unique(r.def for r in rows)), " owners")
    for (cls, txt) in ((:own_function, "of the definer's own function"),
                       (:foreign_function_own_type, "of another owner's function, naming a type of the definer's"),
                       (:pirate, "of another owner's function, naming no type of the definer's (a pirate)"))
        s = filter(r -> r.class === cls, rows)
        println(rpad(txt, 78), length(s), "  (", round(100 * length(s) / max(1, length(rows)); digits = 2), " %)")
        if cls !== :own_function
            npub = count(r -> r.pub, s)
            println("    the function is exported or public where it lives: ", npub, "; neither: ", length(s) - npub)
            top(stdout, "    by definer", [r.def for r in s])
            top(stdout, "    by the function's owner", [r.fown for r in s])
            ni = filter(r -> !r.pub, s)
            top(stdout, "    not public, by function", ["$(r.fown).$(fn_of(r.m)[1].singletonname)" for r in ni]; n = 25)
            println("    not public: ", length(ni), " methods of ", length(unique(["$(r.fown).$(fn_of(r.m)[1].singletonname)" for r in ni])), " functions of ", length(unique([r.fown for r in ni])), " owners, defined by ", length(unique([r.def for r in ni])), " owners")
        end
    end
    so = filter(r -> r.setonly, rows)
    if HAS_SETS
        println("of another owner's function, naming a trait of the definer's and no type of it: ", length(so))
        top(stdout, "    by definer", [r.def for r in so]); top(stdout, "    by function", ["$(r.fown).$(fn_of(r.m)[1].singletonname)" for r in so]; n = 30)
        for r in first(so, 12); println("    ", r.m.module, ": ", first(string(r.m.sig), 200)); end
        rest = filter(r -> fn_of(r.m)[1].singletonname !== :implements, so)   # the methods proper: a membership is no method of a user's
        println("  of them methods proper (not a membership's own method): ", length(rest), "; at a kept form of the trait (Dynamic, Compiled): ", count(r -> occursin(r"Dynamic\{|Compiled\{", string(r.m.sig)), rest))
        for r in rest; println("    ", r.def, " ", r.m.module, ": ", first(string(r.m.sig), 220)); end
    end
    ex = filter(r -> r.ext, rows)
    println("methods defined in extensions: ", length(ex), "; naming nothing of a trigger's or of the extension's own: ", count(r -> !r.fresh, ex))
    top(stdout, "  those, by class", [r.class for r in ex if !r.fresh])
    for r in first(filter(r -> !r.fresh, ex), 25)
        println("    ", r.m.module, ": ", r.m.sig)
    end
    pir = filter(r -> r.class === :pirate, rows)
    println("pirates, by definer, function's owner and the owners of the types named (first 40 groups):")
    top(stdout, "  groups", [string(r.def, " -> ", r.fown, " at ", join(sort!(unique!(argowners_of(r.m))), "+")) for r in pir]; n = 40)
    println("pirates, examples by the largest definers:")
    c = Dict{Symbol, Int}(); for r in pir; c[r.def] = get(c, r.def, 0) + 1; end
    for (d, _) in first(sort!(collect(c); by = last, rev = true), 10), r in first(filter(r -> r.def === d, pir), 5)
        println("    ", r.def, " (", r.m.module, "): ", first(string(r.m.sig), 220))
    end
end

# --- Part B: edges ---
const HAS_ABSENCE = isdefined(Base.Compiler, :is_absence_sig)
concrete(@nospecialize(sig)) = Base.isdispatchtuple(sig)
mutable struct Tally
    cis::Int; cis_edges::Int; cis_all_concrete::Int
    call_concrete::Int; call_abstract::Int
    disp_concrete::Int; disp_abstract::Int; nomethod::Int
    absence::Int; binding::Int; invoke::Int; mtmark::Int
    facts::Int; g2::Int
    Tally() = new(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
end
absences = Any[]
function census_edges()
    T = Dict{Symbol, Tally}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        who = owner(m.module) === :Julia ? :Julia : :packages
        t = get!(Tally, T, who)
        for mi in Base.specializations(m)
            isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                if ci.owner === nothing
                    t.cis += 1
                    fl = hasfield(Core.CodeInstance, :flags) ? UInt(getfield(ci, :flags)) : UInt(0)
                    (fl & 0b100000) != 0 && (t.facts += 1)
                    (fl & 0b10000) != 0 && (t.g2 += 1)
                    es = ci.edges
                    allc = true; any = false
                    j = 1
                    while j <= length(es)
                        e = es[j]
                        any = true
                        if e isa Core.CodeInstance || e isa Core.MethodInstance
                            mi2 = e isa Core.CodeInstance ? e.def : e
                            if mi2 isa Core.MethodInstance && concrete(mi2.specTypes)
                                t.call_concrete += 1
                            else
                                t.call_abstract += 1; allc = false
                            end
                            j += 1
                        elseif e isa Int
                            sig = es[j + 1]; n = abs(e)
                            if n == 0 && HAS_ABSENCE && Base.Compiler.is_absence_sig(sig)
                                t.absence += 1; push!(absences, (sig, m))
                            elseif n == 0
                                t.nomethod += 1; concrete(sig) || (allc = false)
                            elseif concrete(sig)
                                t.disp_concrete += 1
                            else
                                t.disp_abstract += 1; allc = false
                            end
                            j += 2 + n
                        elseif e isa Core.Binding
                            t.binding += 1; j += 1
                        else
                            if es[j + 1] isa Core.MethodTable
                                t.mtmark += 1
                            else
                                t.invoke += 1
                            end
                            j += 2
                        end
                    end
                    any && (t.cis_edges += 1)
                    any && allc && (t.cis_all_concrete += 1)
                end
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return T
end

function report_edges(T)
    println("\n## B. What compiled code rests on: the edges of every code instance in the session after the loads")
    for who in (:Julia, :packages)
        haskey(T, who) || continue
        t = T[who]
        calls = t.call_concrete + t.call_abstract + t.disp_concrete + t.disp_abstract
        println("code of ", who, ": ", t.cis, " code instances, ", t.cis_edges, " with edges; every call edge at a concrete signature in ", t.cis_all_concrete,
            " (", round(100 * t.cis_all_concrete / max(1, t.cis_edges); digits = 1), " %)")
        println("  call edges: ", calls, "; at a concrete signature ", t.call_concrete + t.disp_concrete,
            " (", round(100 * (t.call_concrete + t.disp_concrete) / max(1, calls); digits = 1), " %); at an abstract one ", t.call_abstract + t.disp_abstract)
        println("    as one instance: concrete ", t.call_concrete, ", abstract ", t.call_abstract, "; as a lookup: concrete ", t.disp_concrete, ", abstract ", t.disp_abstract)
        println("  no-method edges ", t.nomethod, "; absence edges ", t.absence, "; binding edges ", t.binding, "; invoke edges ", t.invoke, "; method-table marks ", t.mtmark)
        HAS_ABSENCE && println("  compiled by facts ", t.facts, "; with the G2 bit ", t.g2)
    end
end

function report_absences()
    isempty(absences) && return
    println("\n## C. The absence edges: the pair each rests on")
    kinds = Symbol[]; rel = String[]; sets = String[]
    for (sig, m) in absences
        u = Base.unwrap_unionall(sig)
        ps = u.parameters
        setp = ps[2].parameters[1]; memp = ps[3].parameters[1]
        setT = setp isa TypeVar ? setp.ub : setp
        memT = memp isa TypeVar ? memp.ub : memp
        k = memp isa TypeVar ? (memT === Any ? :every_membership_of_the_set : :abstract_type_or_family) : :one_concrete_type
        push!(kinds, k)
        so = owner(Base.unwrap_unionall(setT).name.module)
        mo = memT === Any ? :any : (names = names!(Core.TypeName[], memT); isempty(names) ? :none : owner(names[1].module))
        co = owner(m.module)
        push!(rel, string(k, ": code of ", co === so ? "the set's owner" : co === mo ? "the type's owner" : "a third owner",
            mo === so ? ", type and set of one owner" : ""))
        push!(sets, string(Base.unwrap_unionall(setT).name.name))
    end
    println("absence edges: ", length(absences))
    top(stdout, "by what the pair names", kinds)
    top(stdout, "by who holds the code", rel; n = 20)
    top(stdout, "by set", sets; n = 20)
end

rows = census_methods()
report_methods(rows)
T = census_edges()
report_edges(T)
report_absences()
println("\nloaded: ", join(pkgs, ", "), "; julia ", VERSION, " ", Base.GIT_VERSION_INFO.commit_short, "; modules loaded: ", length(Base.loaded_modules))
