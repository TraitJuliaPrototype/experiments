# same.jl <out> : the reports of every instance comp's program asks about, each in full: made each alone (what the checks kept dropped before each), in the
# program's order, and in the reverse order. Is a report the same whatever came before it? <out> holds the texts, to compare two libraries.
using Lab
const TW = Base.loaded_modules[Base.PkgId(Base.UUID("7a3c1e52-9b4d-4f6e-8a21-5d0c3b9e7f14"), "TraitWorld")]
const MIS = Core.MethodInstance[]
note(site::Core.SimpleVector) = (site[1] in MIS || push!(MIS, site[1]); nothing)
ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), note); report(TEXT); ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), TW._fully_typed_hook)
# ALL=1: every instance of the packages' own methods, those at values known by a trait among them, and calls that read many members; in two shuffled orders
if get(ENV, "ALL", "") == "1"
    using Random
    for M in (Lab, map(n -> getglobal(Lab, n), (:Uncertain, :RingBuffers, :SortedMaps, :Numerics, :TextTables))...), n in names(M; all = true)
        isdefined(M, n) || continue; f = getglobal(M, n); f isa Union{Function,Type} || continue
        for m in methods(f), mi in Base.specializations(m); m.module === M && Base.isdispatchtuple(mi.specTypes) && !(mi in MIS) && push!(MIS, mi); end
    end
    D = TW.Dynamic; F = TW.FloatLike; I = TW.IntegerLike; C = TW.Comparable
    for (f, A) in ((+, (D{F}, D{F})), (sum, (Vector{D{F}},)), (string, (D{F},)), (sprint, (typeof(show), D{F})), (sort, (Vector{D{C}},)), (maximum, (Vector{D{C}},)), (Lab.mean, (Vector{D{F}},)), (hash, (D{I}, UInt)),
                   (repr, (D{I},)), (Dict{Any,Any}, ()), (string, (Any,)), (sum, (Vector{Any},)), (sum, (Vector{String},)), (map, (Function, Vector{Int})), (print, (IOBuffer, Vector{Any})), (parse, (Type{Float64}, String)))
        mi = try Base.method_instance(f, A) catch; nothing end; mi isa Core.MethodInstance && push!(MIS, mi)
    end
end
site(s) = string(s.kind, " ", s.file, ":", s.line, " ", s.call, " | ", join(s.cause, " <- "))
function full(mi)
    r = Base.invokelatest(TW.fully_typed_by_type, mi.specTypes); io = IOBuffer()
    println(io, "## ", mi, "\nfully typed ", TW.isfullytyped(r), ", result ", r.result, ", complete ", r.complete, ", unread ", r.unread)
    for (n, xs) in ("site" => r.sites, "session" => r.session_sites, "pirate" => r.pirates), x in xs; println(io, n, " ", site(x)); end
    for (n, xs) in ("nomethod" => r.nomethods, "reported" => r.nomethods_reported, "elsewhere" => r.nomethods_elsewhere), x in xs; println(io, n, " ", x.file, ":", x.line, " ", x.call, " | ", join(x.cause, " <- ")); end
    foreach(x -> println(io, "refusal ", x), r.refusals); foreach(x -> println(io, "asserted ", x), r.asserted); println(io, "cause ", join(r.result_cause, " <- "))
    return replace(String(take!(io)), r"/[^ ]*/wt/[a-z0-9]*-tw/" => "TW/", r"#\d+#\d+|##\d+|#\d+" => "#")
end
drop() = (TW._drop_kept_checks!(); isdefined(TW, :_PROGRAM_ENTRY) && (TW._PROGRAM_ENTRY[] = nothing))
if get(ENV, "ALL", "") == "1"       # (two libraries see the instances in one order: by their text)
    sort!(MIS; by = mi -> replace(string(mi), r"#\d+" => "#"))
end
t0 = time(); order = map(full, MIS); t1 = time(); alone = map(mi -> (drop(); full(mi)), MIS); t2 = time(); drop(); back = reverse(map(full, reverse(MIS))); t3 = time()
println(length(MIS), " instances; in order ", round(t1 - t0; digits = 1), " s, each alone ", round(t2 - t1; digits = 1), " s, in reverse ", round(t3 - t2; digits = 1), " s")
shuffled = Any[]
if get(ENV, "ALL", "") == "1"
    for seed in 1:2; drop(); p = shuffle(Xoshiro(seed), eachindex(MIS)); xs = Vector{Any}(undef, length(MIS)); foreach(i -> xs[i] = full(MIS[i]), p); push!(shuffled, "shuffled $seed" => xs); end
end
for (n, xs) in ("in order" => order, "in reverse" => back, shuffled...), i in eachindex(MIS)
    xs[i] == alone[i] && continue
    a, b = split(alone[i], '\n'), split(xs[i], '\n'); println("DIFFERS ", n, " from alone: ", MIS[i]); foreach(l -> println("  - ", first(l, 400)), setdiff(a, b)); foreach(l -> println("  + ", first(l, 400)), setdiff(b, a))
end
println("equal to alone: in order ", count(order .== alone), ", in reverse ", count(back .== alone), map(p -> string(", ", p[1], " ", count(p[2] .== alone)), shuffled)...)
println("fully typed ", count(contains("fully typed true"), alone), "; with a split over members or a value known by a trait ", count(contains("Dynamic{"), alone))
# (the first round is made in a fresh session, as a warning is)
open(io -> (foreach(s -> println(io, "FIRST ", s), order); foreach(s -> println(io, s), alone)), ARGS[1], "w")
