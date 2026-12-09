# X-2: the methods of a session against the proposed declarations of Base's functions (the plan's §5.2, §5.5; the
# design's rule 22). Each method that falls under a proposed declared signature is inferred where both apply, as the
# definition hook's rule 10 reads it (`TraitWorld._infer_new_method` at the intersection), and its result compared
# with the declared one: within, wider, disjoint, or it only throws. Per function and owner.
#     julia --project=<env> declcount.jl <label> [packages to load…]
# <label>: the output's name, logs/decl-<label>.txt and .tsv. Loads every standard library it can, then the packages.
const HERE = @__DIR__
const OUT = get(ENV, "FT_DECL_OUT", joinpath(HERE, "logs"))   # FT-6 writes its counts into its own directory
using TraitWorld
const TW = TraitWorld
label = ARGS[1]
pkgs = ARGS[2:end]
t0 = time()
stdlibs = String[]
for d in sort(readdir(Sys.STDLIB))
    isfile(joinpath(Sys.STDLIB, d, "src", "$d.jl")) || continue
    try
        Core.eval(Main, :(using $(Symbol(d))))
        push!(stdlibs, d)
    catch err
        println("not loaded: ", d, ": ", first(sprint(showerror, err), 120))
    end
end
for p in pkgs
    Core.eval(Main, :(using $(Symbol(p))))
end
world = Base.get_world_counter()
println("loaded ", length(stdlibs), " standard libraries and ", join(pkgs, ", "), " in ", round(time() - t0; digits = 1), " s; julia ",
        Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        "; node ", gethostname(), "; load ", read("/proc/loadavg", String))

# the proposed declarations: the design's rule 22, the plan's §5.2; `==` and `length` both ways (the design's rule 22 as
# settled: `==` Bool by default and a lifted result otherwise, `BoolLike` here as `Union{Bool, Missing}`; `length`
# `Int` and `L <: IntegerLike`, `Integer` here)
const DECLS = Any[
    ("show(io::IO, x)::Nothing",                show,      Tuple{typeof(show), IO, Any},                 Nothing),
    ("show(io::IO, ::MIME, x)::Nothing",        show,      Tuple{typeof(show), IO, MIME, Any},           Nothing),
    ("print(io::IO, x)::Nothing",               print,     Tuple{typeof(print), IO, Any},                Nothing),
    ("showerror(io::IO, e::Exception)::Nothing", showerror, Tuple{typeof(showerror), IO, Exception},     Nothing),
    ("string(x)::String",                       string,    Tuple{typeof(string), Any},                   String),
    ("repr(x)::String",                         repr,      Tuple{typeof(repr), Any},                     String),
    ("hash(x, h::UInt)::UInt",                  hash,      Tuple{typeof(hash), Any, UInt},               UInt),
    ("isequal(a, b)::Bool",                     isequal,   Tuple{typeof(isequal), Any, Any},             Bool),
    ("isless(a, b)::Bool",                      isless,    Tuple{typeof(isless), Any, Any},              Bool),
    ("==(a, b)::Bool",                          ==,        Tuple{typeof(==), Any, Any},                  Bool),
    ("==(a, b)::BoolLike (Union{Bool, Missing})", ==,      Tuple{typeof(==), Any, Any},                  Union{Bool, Missing}),
    ("length(x)::Int",                          length,    Tuple{typeof(length), Any},                   Int),
    ("length(x)::L, L <: IntegerLike (Integer)", length,   Tuple{typeof(length), Any},                   Integer),
    ("ndims(x)::Int",                           ndims,     Tuple{typeof(ndims), Any},                    Int),
    ("displaysize(io::IO)::Tuple{Int, Int}",    displaysize, Tuple{typeof(displaysize), IO},             Tuple{Int, Int}),
    ("iterate(x)::Union{Nothing, Tuple{Any, Any}}", iterate, Tuple{typeof(iterate), Any},                Union{Nothing, Tuple{Any, Any}}),
    ("iterate(x, s)::Union{Nothing, Tuple{Any, Any}}", iterate, Tuple{typeof(iterate), Any, Any},        Union{Nothing, Tuple{Any, Any}}),
]

# FT-6 (W-192): `FT_DECLARED=1` counts the methods against the signatures Base declares (`base/declared.jl`), read from
# the functions' TypeNames, in place of the proposals above; a variable of the result is read where the method meets
# the entry (`declared_result_at`). Each function's methods that lie in none of its entries are counted apart.
const FROM_BASE = get(ENV, "FT_DECLARED", "0") == "1"
const BASE_DECLARED = Any[]
if FROM_BASE
    empty!(DECLS)
    seen = IdDict{Any,Nothing}()
    for name in sort!(collect(names(Base; all = true)))
        isdefinedglobal(Base, name) || continue
        f = getglobal(Base, name)
        (f isa Function && !haskey(seen, f)) || continue
        ds = ccall(:jl_declared_signatures, Any, (Any,), f)
        ds isa Core.SimpleVector || continue
        seen[f] = nothing
        push!(BASE_DECLARED, (f, ds))
        for e in ds
            push!(DECLS, (sprint(Base.show_declared_signature, nameof(f), e[1], e[2]), f, e[1], e[2]))
        end
    end
end

const STDLIB_DIR = realpath(Sys.STDLIB)
function owner_group(m::Method)
    r = Base.moduleroot(m.module)
    (r === Base || r === Core || r === Base.Compiler) && return "Base"
    f = string(m.file)
    (occursin("/share/julia/stdlib/", f) || startswith(f, STDLIB_DIR) || occursin("/stdlib/v1.", f)) && return "stdlib"
    r === TraitWorld && return "TraitWorld"
    p = pathof(r)
    p === nothing && return "other"
    p = string(p)
    for (k, v) in (("/forks/", "ports (forks)"), ("/TraitTables/", "ports (Trait*)"), ("/TraitCSV/", "ports (Trait*)"),
                   ("/TraitMakie/", "ports (Trait*)"), ("/TraitDifferentialEquations/", "ports (Trait*)"), ("/TraitReport/", "ports (Trait*)"))
        occursin(k, p) && return v
    end
    return "packages"
end
ownername(m::Method) = (r = Base.moduleroot(m.module); r === Core || r === Base.Compiler ? "Base" : string(nameof(r)))

rows = Any[]
summary = IOBuffer()
for (name, f, esig, R) in DECLS
    t = time()
    counts = Dict{String,Vector{Int}}()     # group => within, wider, disjoint, throws, partly outside the signature
    byowner = Dict{String,Vector{Int}}()
    examples = Dict{Symbol,Vector{String}}()
    n = 0
    for m in methods(f)
        m = m::Method
        s = typeintersect(m.sig, esig)
        s === Union{} && continue
        n += 1
        rt = TW._infer_new_method(m, s, world)
        Rs = Base.has_free_typevars(R) ? Core.Compiler.declared_result_at(esig, R, s) : R
        kind = rt === Union{} ? :throws : rt <: Rs ? :within : typeintersect(rt, Rs) === Union{} ? :disjoint : :wider
        g = owner_group(m)
        c = get!(() -> zeros(Int, 5), counts, g)
        idx = kind === :within ? 1 : kind === :wider ? 2 : kind === :disjoint ? 3 : 4
        c[idx] += 1
        m.sig <: esig || (c[5] += 1)
        o = get!(() -> zeros(Int, 5), byowner, ownername(m))
        o[idx] += 1
        if kind in (:wider, :disjoint)
            ex = get!(Vector{String}, examples, kind)
            length(ex) < 8 && push!(ex, string(first(replace(sprint(show, m), r" @ .*$" => ""), 110), " -> ", first(string(rt), 60), "  [", ownername(m), "]"))
        end
        push!(rows, (name, ownername(m), g, kind, m.sig <: esig, string(rt), replace(sprint(show, m), r"\s+" => " ")))
    end
    tot = sum(sum(v[1:4]) for v in values(counts); init = 0)
    println(summary, "== ", name, " | methods ", n, " | ", round(time() - t; digits = 1), " s")
    println(summary, "   ", rpad("owner group", 16), " within  wider  disjoint  throws  (partly outside the signature)")
    for g in ("Base", "stdlib", "TraitWorld", "ports (Trait*)", "ports (forks)", "packages", "other")
        haskey(counts, g) || continue
        c = counts[g]
        println(summary, "   ", rpad(g, 16), lpad(c[1], 6), lpad(c[2], 7), lpad(c[3], 10), lpad(c[4], 8), lpad(c[5], 8))
    end
    dis = sort!([(k, v[3]) for (k, v) in byowner if v[3] > 0]; by = x -> -x[2])
    isempty(dis) || println(summary, "   disjoint by owner: ", join(["$k $v" for (k, v) in dis], ", "))
    wid = sort!([(k, v[2]) for (k, v) in byowner if v[2] > 0]; by = x -> -x[2])
    isempty(wid) || println(summary, "   wider by owner: ", join(["$k $v" for (k, v) in wid[1:min(end, 12)]], ", "))
    for k in (:disjoint, :wider)
        for e in get(examples, k, String[])
            println(summary, "     ", k, ": ", e)
        end
    end
end
# the methods of a declared function of Base's in none of its entries: a form of call Base does not declare (rule 5)
if FROM_BASE
    println(summary, "== methods in no declared signature of their function (by owner group)")
    for (f, ds) in BASE_DECLARED
        c = Dict{String,Int}()
        exs = String[]
        for m in methods(f)
            m = m::Method
            any(e -> typeintersect(m.sig, (e::Core.SimpleVector)[1]) !== Union{}, ds) && continue
            g = owner_group(m)
            c[g] = get(c, g, 0) + 1
            g == "Base" && length(exs) < 6 && push!(exs, first(replace(sprint(show, m), r" @ .*$" => ""), 100))
            push!(rows, ("(none) " * string(nameof(f)), ownername(m), g, :outside, false, "", replace(sprint(show, m), r"\s+" => " ")))
        end
        isempty(c) && continue
        println(summary, "   ", rpad(string(nameof(f)), 12), join(["$k $v" for (k, v) in sort!(collect(c))], ", "))
        for e in exs
            println(summary, "     Base: ", e)
        end
    end
end
open(joinpath(OUT, "decl-$label.tsv"), "w") do io
    println(io, "declaration\towner\tgroup\tverdict\twithin_signature\tresult\tmethod")
    for r in rows
        println(io, join(r, "\t"))
    end
end
txt = String(take!(summary))
open(joinpath(OUT, "decl-$label.txt"), "w") do io
    println(io, "julia ", Base.GIT_VERSION_INFO.commit_short, "; TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
            "; standard libraries ", length(stdlibs), "; packages ", join(pkgs, ", "), "; ", Libc.strftime("%Y-%m-%d %H:%M", time()),
            "; node ", gethostname(), "; ", round(time() - t0; digits = 0), " s")
    print(io, txt)
end
print(txt)
