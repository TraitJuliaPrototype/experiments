# X-7 (the plan's §5.5, its second count; W-192 FT-6): the calls left in Base that fully typed code reaches, by the
# build's check (`fully_typed`, the closed build's own check run in the session), per function of Base: the calls the
# build refuses there, and the "no method" statements there (rule 15's `nomethods_elsewhere`, counted for Base).
#     julia --project=<env> x7.jl program <label> <file>     a program's `main` at (Vector{String},)
#     julia --project=<env> x7.jl standins <label>           Base's public functions at the library's opaque stand-ins
# -> logs/x7-<label>.tsv: one row per site: source (program or signature), kind (refused, nomethod), Base's function
#    (the frame's method), its file and line, the call
using TraitWorld
const TW = TraitWorld
const H = @__DIR__
mode, label = ARGS[1], ARGS[2]

# the function of Base that holds a site: the method of the instance whose code holds it, where that is Base's or Core's
function base_function(@nospecialize(code))
    mi = code isa Core.CodeInstance ? code.def : code
    mi isa Core.ABIOverride && (mi = mi.def)
    mi isa Core.MethodInstance || return nothing
    m = mi.def
    m isa Method || return nothing
    r = Base.moduleroot(m.module)
    (r === Base || r === Core || r === Base.Compiler) || return nothing
    return string(m.module, ".", m.name)
end
rows = Any[]
function collect!(src::String, r)
    for s in r.sites
        bf = base_function(s.code)
        bf === nothing && continue
        push!(rows, (src, "refused", bf, string(s.file), s.line, first(replace(s.call, r"\s+" => " "), 200)))
    end
    for s in r.nomethods_elsewhere
        bf = base_function(s.code)
        bf === nothing && continue
        push!(rows, (src, "nomethod", bf, string(s.file), s.line, first(replace(s.call, r"\s+" => " "), 200)))
    end
    return nothing
end

t0 = time()
nsig = 0
if mode == "program"
    file = ARGS[3]
    include(file)
    r = Base.invokelatest(TW.fully_typed, Main.main, (Vector{String},))
    collect!(label, r)
    global nsig = 1
    println(label, ": ", length(r.sites), " refused (", count(x -> x[2] == "refused", rows), " in Base), ",
            length(r.nomethods_elsewhere), " \"no method\" elsewhere (", count(x -> x[2] == "nomethod", rows), " in Base)")
else
    # Base's public functions at stand-ins: the plan's probe A, and each function Base declares, at its declared
    # signature with each open argument an opaque stand-in (`Opaque{1}`, `Opaque{2}`, mutable: a singleton folds `===`)
    O1, O2 = TW.Opaque{1}, TW.Opaque{2}
    sigs = Any[
        (push!, (Vector{O1}, O1)), (pop!, (Vector{O1},)), (getindex, (Vector{O1}, Int)), (setindex!, (Vector{O1}, O1, Int)),
        (length, (Vector{O1},)), (isempty, (Vector{O1},)), (first, (Vector{O1},)), (last, (Vector{O1},)),
        (eltype, (Vector{O1},)), (similar, (Vector{O1},)), (copy, (Vector{O1},)), (reverse, (Vector{O1},)),
        (vcat, (Vector{O1}, Vector{O1})), (append!, (Vector{O1}, Vector{O1})), (collect, (Vector{O1},)),
        (fill, (O1, Int)), (in, (O1, Vector{O1})), (unique, (Vector{O1},)),
        (setindex!, (Dict{O1, Int}, Int, O1)), (getindex, (Dict{O1, Int}, O1)), (get, (Dict{O1, Int}, O1, Int)),
        (setindex!, (Dict{Int, O1}, O1, Int)), (push!, (Set{O1}, O1)), (haskey, (Dict{O1, Int}, O1)),
        (==, (O1, O1)), (isequal, (O1, O1)), (hash, (O1, UInt)), (hash, (O1,)), (isless, (O1, O1)),
        (sort!, (Vector{O1},)), (sum, (Vector{O1},)),
        (show, (IOBuffer, O1)), (show, (IOBuffer, MIME"text/plain", O1)), (print, (IOBuffer, O1)), (println, (IOBuffer, O1)),
        (showerror, (IOBuffer, O1)), (repr, (O1,)), (string, (O1,)), (sprint, (typeof(show), O1)),
        (show, (IOBuffer, Vector{O1})), (print, (IOBuffer, Vector{O1})), (repr, (Vector{O1},)),
        (show, (IOBuffer, Tuple{O1, O2})), (show, (IOBuffer, Pair{O1, O2})), (show, (IOBuffer, Dict{O1, O2})),
        (ndims, (O1,)), (displaysize, (IOBuffer,)),
        (string, (String, O1)), (print, (IOBuffer, String, O1, Int)),
        (showerror, (IOBuffer, ArgumentError)), (showerror, (IOBuffer, BoundsError)), (showerror, (IOBuffer, MethodError)),
        (showerror, (IOBuffer, KeyError)), (showerror, (IOBuffer, DomainError)), (showerror, (IOBuffer, ErrorException)),
        (showerror, (IOBuffer, TaskFailedException)), (showerror, (IOBuffer, CompositeException)),
    ]
    for (f, args) in sigs
        src = string(f, "(", join(args, ", "), ")")
        r = try
            TW.fully_typed(f, args)
        catch err
            println("error: ", src, ": ", first(sprint(showerror, err), 200))
            continue
        end
        global nsig += 1
        n0 = length(rows)
        collect!(src, r)
        println(rpad(src, 70), " refused ", length(r.sites), ", no method elsewhere ", length(r.nomethods_elsewhere),
                "; in Base: ", length(rows) - n0)
    end
end
open(joinpath(H, "logs", "x7-$label.tsv"), "w") do io
    println(io, "source\tkind\tbase_function\tfile\tline\tcall")
    for r in rows
        println(io, join(r, "\t"))
    end
end
println("x7 ", label, ": ", nsig, " signatures, ", length(rows), " sites in Base, ", round(time() - t0; digits = 1), " s; julia ",
        Base.GIT_VERSION_INFO.commit_short, ", TraitWorld ", readchomp(`git -C $(pkgdir(TraitWorld)) rev-parse --short HEAD`),
        ", node ", gethostname(), ", load ", readchomp(`cut -d' ' -f1-3 /proc/loadavg`))
# a program's `@main` would run after this script, with the script's own arguments (the playbook §9): end here
exit(0)
