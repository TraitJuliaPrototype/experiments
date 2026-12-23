# What a check at the members costs a package: the closed check, the engine's rules read there, and the build (`precompile`), at each instance of a list.
# A process per arm; the first instance is run once before, so that the checker's own compiling is not counted twice; its cost is given as "warm-up".
#     julia cost-members.jl <closed|engine|build> <piece's directory or package> <files or -> <modules> <instances>
using TraitWorld
const TW = TraitWorld
arm, piece, files, mods, inst = ARGS
if files != "-"
    for f in split(files, ','); Base.with_logger(() -> include(joinpath(@__DIR__, piece, f)), Base.CoreLogging.NullLogger()); end
    for m in split(mods, ','); Core.eval(Main, Meta.parse("using .$m")); end
else
    include(joinpath(@__DIR__, mods))                  # the program whose instances they are; not run
    for m in values(Base.loaded_modules); isdefined(Main, nameof(m)) || Core.eval(Main, :(const $(nameof(m)) = $m)); end
end
const SIGS = Base.IdDict{Any,Any}(); const MEMBERS = Ref(false)
if arm == "engine"
    src = read(joinpath(ENV["LIB"], "src/bounds.jl"), String)
    a = findfirst("\nfunction check_signatures_of(m::Method)", src); b = findnext("\nend\n", src, last(a))
    Core.eval(TW.Bounds, Meta.parse(replace(src[first(a)+1:last(b)], "check_signatures_of" => "_check_signatures_of0")))
    Core.eval(TW.Bounds, :(check_signatures_of(m::Method) = $MEMBERS[] ? get($SIGS, m, TW.CheckSignature[]) : _check_signatures_of0(m)))
end
work = arm == "closed" ? (s, m) -> Base.invokelatest(TW.fully_typed_by_type, s) :
       arm == "build" ? (s, m) -> precompile(s) :
       (s, m) -> (empty!(SIGS); SIGS[m] = TW.CheckSignature[TW.CheckSignature(m, s, TW.StandInVar[], String[])]; MEMBERS[] = true;
                  try Base.invokelatest(check_bounds, m.module; ms = Method[m]) finally MEMBERS[] = false end)
sigs = Any[]; skipped = 0
for l in eachline(joinpath(@__DIR__, inst))
    (isempty(strip(l)) || startswith(l, '#') || occursin("TraitWorld.Opaque", l)) && continue
    s = try Core.eval(Main, Meta.parse(l)) catch; global skipped += 1; continue end
    ms = Base._methods_by_ftype(s, 2, Base.get_world_counter())
    ms isa Vector && length(ms) == 1 || (global skipped += 1; continue)
    push!(sigs, (s, ms[1].method))
end
t0 = @elapsed (try work(sigs[1]...) catch end)
raised = 0
t = @elapsed for (s, m) in sigs[2:end]; try work(s, m) catch; global raised += 1 end; end
nm = length(unique(last.(sigs)))
println("COST\t", piece, "\t", arm, "\tinstances ", length(sigs), " of ", nm, " methods, skipped ", skipped, ", raised ", raised, "\twarm-up ", round(t0, digits = 2), " s\tthe rest ", round(t, digits = 2), " s")
