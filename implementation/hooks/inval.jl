# Step 4: julia inval.jl <tool> <mode>. The library and a small trait program are loaded and run, then the tool is loaded
# with Julia's invalidation log on. mode `log`: what the load ends, by the module of the ended code, and the time of the
# first call after it. mode `time`: the same without the log (the times to read).
const H = @__DIR__
const TOOL = Symbol(ARGS[1])
const LOG = ARGS[2] == "log"
const TW = !isempty(ARGS[3:end]) && ARGS[3] == "trait"
include(joinpath(H, "plain.jl"))
if TW
    include(joinpath(H, "trait.jl"))
end
const K = [0.3, 0.7, 1.1]
work() = TW ? (known(K), boxed(K), boxvec(K), callable(K), boxed64(K)) : (plain_one(K), plain_mix(K), plain_closure(K))
t1 = @elapsed Base.invokelatest(work)
t2 = @elapsed Base.invokelatest(work)
invs = LOG ? ccall(:jl_debug_method_invalidation, Any, (Cint,), 1) : Any[]
tl = TOOL === :none ? 0.0 : @elapsed Core.eval(Main, :(import $TOOL))
LOG && ccall(:jl_debug_method_invalidation, Any, (Cint,), 0)
t3 = @elapsed Base.invokelatest(work)
# new work after the load, which runs the library's own code: a trait declared, joined, checked and called
t4 = TW ? (@elapsed Core.eval(Main, :(module After
    using TraitWorld
    @trait_module
    @trait Late begin
        grow(x::Late)::Float64
    end
    struct L; v::Float64; end
    @implement Late L begin
        grow(x) = 2 * x.v
    end
    total(x::Late) = grow(x) + 1.0
    total(Dynamic{Late}(L(1.0)))
end))) : 0.0
println("TIMES $TOOL $(TW ? "trait" : "plain") $(ARGS[2]): first=$(round(t1; digits = 3)) second=$(round(t2; digits = 4)) load=$(round(tl; digits = 2)) first-after-load=$(round(t3; digits = 4)) new-trait-after-load=$(round(t4; digits = 3))")
if LOG
    mi_of(x) = x isa Core.CodeInstance ? (x.def isa Core.MethodInstance ? x.def : x.def.def) : x
    rootmod(m) = (p = parentmodule(m); p === m || p === Main ? m : rootmod(p))
    seen = Set{Any}()
    for x in invs
        y = mi_of(x)
        y isa Core.MethodInstance && push!(seen, y)
    end
    count = Dict{String, Int}()
    lib = Any[]
    for mi in seen
        m = mi.def isa Method ? mi.def.module : mi.def
        r = string(rootmod(m))
        count[r] = get(count, r, 0) + 1
        (r in ("TraitWorld", "Kinetics") || occursin(r"TraitWorld|Kinetics|Dynamic\{|Compiled\{", string(mi.specTypes))) && push!(lib, mi)
    end
    println("ENDED $TOOL $(TW ? "trait" : "plain"): log entries=$(length(invs)) instances=$(length(seen)) of TraitWorld/Kinetics or at a box=$(length(lib))")
    println("by module: ", join(["$k $v" for (k, v) in sort(collect(count); by = p -> -p[2])], "; "))
    println("tags: ", join(unique(filter(x -> x isa String, invs)), " "))
    for mi in lib
        println("  ", first(string(mi), 300))
    end
end
