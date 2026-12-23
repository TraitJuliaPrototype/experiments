# The alternative: each method of a module at the instances of a list, by the closed check (C), and by the engine's rules read
# at the instance in place of the stand-ins (E; from ../arch/rowrun.jl, `members`).
#     julia members.jl <piece> <file[,file…]> <module path[,…]> <instances file> [closed]
using TraitWorld
const TW = TraitWorld
include("paths.jl")
piece, files, mods, inst = ARGS
for f in split(files, ',')
    Base.with_logger(() -> include(joinpath(@__DIR__, piece, f)), Base.CoreLogging.NullLogger())
end
for m in split(mods, ','); Core.eval(Main, Meta.parse("using .$m")); end        # (a list printed where the module's names were visible)
one(s, n = 260) = first(replace(string(s), r"\s+" => " "), n)
const SIGS = Base.IdDict{Any,Any}(); const MEMBERS = Ref(false)
let src = read(joinpath(ENV["LIB"], "src/bounds.jl"), String)
    a = findfirst("\nfunction check_signatures_of(m::Method)", src); b = findnext("\nend\n", src, last(a))
    Core.eval(TW.Bounds, Meta.parse(replace(src[first(a)+1:last(b)], "check_signatures_of" => "_check_signatures_of0")))
    Core.eval(TW.Bounds, :(check_signatures_of(m::Method) = $MEMBERS[] ? get($SIGS, m, TW.CheckSignature[]) : _check_signatures_of0(m)))
end
function engine_at(M, m, sig)
    empty!(SIGS); SIGS[m] = TW.CheckSignature[TW.CheckSignature(m, sig, TW.StandInVar[], String[])]
    MEMBERS[] = true
    es = Base.invokelatest(TW.Bounds.bounds_entries, M); m in es || push!(es, m)
    r = try Base.invokelatest(check_bounds, M; ms = es) finally MEMBERS[] = false end
    return unique(Any[(string(f.kind), string(basename(string(f.file)), ":", f.line), one(f.what)) for v in r.verdicts for f in v.faults])
end
function closed_at(sig)
    r = Base.invokelatest(TW.fully_typed_by_type, sig)
    o = Any[]
    for s in vcat(r.nomethods, r.nomethods_reported); push!(o, ("nomethod", string(basename(string(s.file)), ":", s.line), one(s.call))); end
    for s in r.sites; push!(o, ("dispatch", string(basename(string(s.file)), ":", s.line), one(s.call))); end
    return o
end
for l in eachline(joinpath(@__DIR__, inst))
    (isempty(strip(l)) || startswith(l, '#')) && continue
    occursin("TraitWorld.Opaque", l) && continue                         # (made at a stand-in by the definition's own check: no member)
    sig = try Core.eval(Main, Meta.parse(l)) catch e; println("I\t?\terror\t", one(l), "\t", one(sprint(showerror, e))); continue end
    ms = Base._methods_by_ftype(sig, 2, Base.get_world_counter())
    if !(ms isa Vector && length(ms) == 1); println("I\t?\tno one method\t", one(l)); continue; end
    m = ms[1].method
    id = string(basename(string(m.file)), ":", m.line, "\t", m.name)
    c = try closed_at(sig) catch e; Any[("harness", "?", one(sprint(showerror, e)))] end
    e = length(ARGS) > 4 ? Any[] : try engine_at(m.module, m, sig) catch e; Any[("harness", "?", one(sprint(showerror, e)))] end
    println("I\t", id, "\tclosed ", length(c), "\tengine ", length(e), "\t", one(join(Base.unwrap_unionall(sig).parameters[2:end], ", ")))
    for x in c; println("C\t", join(x, "\t")); end
    for x in e; println("E\t", join(x, "\t")); end
end
