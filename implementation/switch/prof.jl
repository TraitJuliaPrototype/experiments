# where the bounds engine's time goes on one module: the first check (compiling included); a second one after `reset!` under the profiler (the
# engine's own work, its code compiled); a third with every question counted, by kind: how many, how many distinct, how long.
#     julia --project=<work> prof.jl <module>
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations, Profile
const B = TraitWorld.Bounds; const N = Symbol(ARGS[1])
const M = N === :TableCore ? TraitTables.TableCore : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
r1(x) = round(x; digits = 2)
fresh!() = (B.reset!(); empty!(B.JRT); GC.gc())
t = @timed Base.invokelatest(check_bounds, M)
println("== $N: first check $(r1(t.time)) s, compiling $(r1(t.compile_time)) s (again $(r1(t.recompile_time))), collecting $(r1(t.gctime)); entries $(length(t.value.verdicts))")
fresh!(); t = @timed Base.invokelatest(check_bounds, M)
println("== second, warm: $(r1(t.time)) s, compiling $(r1(t.compile_time)) s, collecting $(r1(t.gctime))")
fresh!(); Profile.init(n = 10^8, delay = 0.001); Profile.clear()
t = @timed @profile Base.invokelatest(check_bounds, M)
println("== profiled: $(r1(t.time)) s, compiling $(r1(t.compile_time)) s, collecting $(r1(t.gctime))")
data, lidict = Profile.retrieve(; include_meta = false)
stacks = Vector{UInt64}[]; let cur = UInt64[]; for ip in data; ip == 0 ? (isempty(cur) || push!(stacks, cur); cur = UInt64[]) : push!(cur, ip); end; end
base(f) = replace(string(f), r"^#+" => "", r"#.*$" => "")
frames(s) = [fr for ip in s for fr in lidict[ip]]       # innermost first
stacks = filter(s -> any(fr -> fr.func === :check_bounds || startswith(string(fr.func), "#check_bounds"), frames(s)), stacks)
n = length(stacks); pct(k) = lpad(string(round(100k / n; digits = 1)), 5) * " %"
incl, self, leafc = Dict{String,Int}(), Dict{String,Int}(), Dict{String,Int}()
add!(d, k) = d[k] = get(d, k, 0) + 1
kind(f) = f in ("jl_subtype_env", "ijl_subtype", "jl_subtype", "ijl_subtype_env", "subtype", "forall_exists_subtype") ? "subtype" :
    occursin("intersect", f) ? "typeintersect" : occursin("ml_matches", f) || f == "jl_matching_methods" || f == "ijl_matching_methods" ? "method lookup" :
    occursin("jl_gc", f) || startswith(f, "gc_") ? "collector" : startswith(f, "jl_compile") || occursin("llvm", lowercase(f)) || occursin("emit", f) ? "compiling" : ""
for s in stacks
    fs = frames(s); seen = Set{String}(); own = nothing
    ck = "inference and the engine's Julia code"
    for fr in fs
        fr.from_c && (k = kind(string(fr.func)); k == "" || (ck = k))      # (the outermost C kind under the first Julia frame)
        fr.from_c || break
    end
    add!(leafc, ck)
    for fr in fs
        basename(string(fr.file)) in ("bounds.jl", "standin.jl") || continue
        f = base(fr.func); own === nothing && (own = f); f in seen || (push!(seen, f); add!(incl, f))
    end
    add!(self, own === nothing ? "-" : own)
end
println("samples $n"); println("by what runs at the leaf:"); for (k, v) in sort(collect(leafc); by = x -> -x[2]); println("  ", pct(v), "  ", k); end
println("by the innermost function of the engine:"); for (k, v) in first(sort(collect(self); by = x -> -x[2]), 30); println("  ", pct(v), "  ", k); end
println("with what it calls:"); for (k, v) in first(sort(collect(incl); by = x -> -x[2]), 60); println("  ", pct(v), "  ", k); end
# the questions
const Q = Dict{Symbol,Tuple{Int,Base.IdDict{Any,Set{Any}}}}(); const TM = Dict{Symbol,Vector{Float64}}()
function count!(k, @nospecialize(a), @nospecialize(b)); c, d = get!(() -> (0, IdDict{Any,Set{Any}}()), Q, k); push!(get!(() -> Set{Any}(), d, a), b isa Type || b isa Bool ? objectid(b) : 0); Q[k] = (c + 1, d); nothing; end
timed!(f, k) = (t0 = time_ns(); r = f(); v = get!(() -> [0.0, 0.0], TM, k); v[1] += 1; v[2] += (time_ns() - t0) / 1e9; r)
@eval B asked!(st::State, kind::Symbol, @nospecialize(a), @nospecialize(b) = nothing) = ($count!(kind, a, b); push!(reads_of(st), Ask(kind, a, b)); nothing)
@eval B ask_lookup(st::State, @nospecialize(sig), lim::Int; couldmode::Bool = false) = (asked!(st, :lookup, sig, couldmode); $timed!(() -> lookup(sig, lim, st.world; couldmode), :lookup))
@eval B function ask_below(st::State, @nospecialize(a), @nospecialize(b))
    a === b && return true
    (has_open(a) || has_open(b)) && asked!(st, :subtype, a, b)
    $count!(:below, a, b); return $timed!(() -> a <: b, :subtype)
end
@eval B function ask_meet(st::State, @nospecialize(a), @nospecialize(b))
    (has_open(a) || has_open(b)) && asked!(st, :meet, a, b)
    $count!(:meets, a, b); return $timed!(() -> typeintersect(a, b), :meet)
end
fresh!(); t = @timed Base.invokelatest(check_bounds, M)
println("== counted: $(r1(t.time)) s (the counting's own cost in it)\nquestions, by kind: asked, distinct, times each"); 
for (k, (c, d)) in sort(collect(Q); by = x -> -x[2][1]); e = sum(length, values(d); init = 0); println("  ", rpad(k, 14), lpad(c, 9), lpad(e, 9), lpad(r1(c / e), 8)); end
println("  (below, meets: every test and meet, one that names an open set or not)\ntime in them, s:"); for (k, v) in TM; println("  ", rpad(k, 10), Int(v[1]), "  ", r1(v[2])); end
