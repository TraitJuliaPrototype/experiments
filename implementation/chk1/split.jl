# chk1: where the time of ODECore's check goes, by its entries' verdicts, by its reads of Julia's code and by the profile (each sample's innermost
# mechanism of the engine).   SETTING=on ENVP=<a demo environment with the library> one.sh split.jl <label>      then: python3 -I split.py <label>
using TraitWorld, Profile
import TraitDifferentialEquations as O
const B = TraitWorld.Bounds; const M = O.ODECore
r = check_bounds(M); GC.gc()
warm() = (B.reset!(); GC.gc(); @elapsed check_bounds(M))
println("WARM\t", join([round(warm(); digits = 3) for _ in 1:5], "\t"))
# each entry alone, nothing kept
for v in r.verdicts
    t = minimum((B.reset!(); @elapsed check_bounds(M; ms = Method[v.method], root = M)) for _ in 1:3)
    println("ENTRY\t", v.method.name, " ", basename(string(v.method.file)), ":", v.method.line, "\t", v.verdict, "\t", round(1000t; digits = 2))
end
# the reads: settled, or given up for the answer at the bound (after the per-entry times: this replaces a method of the engine)
const READS = Dict{Any,Int}()
@eval B trace(kind::Symbol, @nospecialize(x)) = (k = kind === :read ? (:read, x[4] === nothing) : kind; $READS[k] = get($READS, k, 0) + 1; nothing)
ENV["FTA2_TRACE"] = "1"; B.reset!(); Base.invokelatest(check_bounds, M); delete!(ENV, "FTA2_TRACE")
for k in sort!(collect(keys(READS)); by = string); println("COUNT\t", k, "\t", READS[k]); end
# the profile: a sample belongs to the innermost of these it lies in
const KINDS = ("read_call" => "Julia's code read at the open value", "maybe_get_const_prop_profitable" => "at constants", "const_prop_call" => "at constants", "julia_known" => "Julia's own answer at the bound, for the raise rule",
    "julia_rtx" => "Julia's own answer at the bound", "code_of" => "Julia's own answer at the bound", "under_bound" => "lookups under the bound", "kwcall(::@NamedTuple{limit" => "lookups under the bound", "findall" => "lookups under the bound", "reach_notes" => "the verdict's walk",
    "covers_set!" => "coverage of a trait's members", "in_variables" => "an arm's result in the variables' terms", "split_raise_rule!" => "the raise rule at splits", "store_escapes!" => "what a store lets out", "first_fault" => "a read's faults")
B.reset!(); GC.gc(); Profile.init(n = 10^8, delay = 0.001); @profile check_bounds(M)
let (data, lid) = Profile.retrieve(; include_meta = false), n = Dict{String,Int}(), incl = Dict{String,Int}(), bt = UInt64[], total = 0
    for ip in data
        if ip != 0; push!(bt, ip); continue; end
        fs = [string(f.func) for i in bt for f in lid[i] if occursin("bounds.jl", string(f.file))]; empty!(bt)
        isempty(fs) && continue
        total += 1; hit = "the module's own code"; seen = Set{String}()
        for f in fs, (k, w) in KINDS
            occursin(k, f) || continue
            isempty(seen) && (hit = w); push!(seen, w)
        end
        n[hit] = get(n, hit, 0) + 1; foreach(w -> incl[w] = get(incl, w, 0) + 1, seen)
    end
    for (k, c) in sort!(collect(n); by = x -> -x[2]); println("PROFILE\t", k, "\t", round(100c / total; digits = 1), " % innermost\t", round(100get(incl, k, c) / total; digits = 1), " % within"); end
end
