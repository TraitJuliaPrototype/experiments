# Gate n253's program (../gates/n253_assumptions.jl): the packages AShim and ACaller come from their images.
using TraitWorld, AShim, ACaller
const TW = TraitWorld; const B = TW.Bounds; const CC = Base.Compiler
right(ok, what) = println(ok ? "right " : "WRONG ", what)
err(f) = try f(); nothing catch e; e end
# (1) the images' code runs, their lists are read
right(ACaller.run(1) === 2.0 && ACaller.both(1:3) === 1, "the shims run")
L = assumptions(ACaller); own = assumptions(ACaller; own = true)
right(length(L) == 5 && isempty(own) && all(a -> a.mod === AShim, L), "ACaller rests on AShim's 5 assumptions, and makes none: $(length(L)), $(length(own))")
a = only(filter(a -> a.method.name === :total, L))
right(a.site.text == "circshift!(v, -1)::Vector{F}" && a.site.line == 8 && endswith(string(a.site.file), "AShim.jl") && a.call <: Tuple{typeof(circshift!), Vector, Int} && a.result <: Vector, "each with its place, call and types: $a")
# (2) a checked module over them, and what its report says
include_string(Main, "module Down\nusing TraitWorld, ACaller\n@enforce_fully_typed @trait_module\nexport d\n(d(v::Vector{F})::F) where {F <: FloatLike} = calc(v)\nend")
right(B.passed(ACaller) && B.passed(AShim) && B.RECHECKED[] == 0, "both pass by their images' verdicts")
s = Base.invokelatest(() -> sprint(show, MIME"text/plain"(), check_bounds(Main.Down)))
right(occursin("fully typed, given 5 assumptions (5 of the packages it uses)", s), "the message counts them: $s")
# (3) a wrong assumption raises where it stands
e = err(() -> AShim.lie(["a"]))
right(e isa AssumptionError && occursin("fill(1, length(v))::Vector{T}", sprint(showerror, e)) && occursin("AShim.jl:17", sprint(showerror, e)), "a wrong assumption names itself")
right(AShim.lie([1, 2]) == [1, 1], "and holds where it holds")
# (4) a later package that adds a method for its own type to each assumed function: the code of the images it ends
mine(m) = any(x -> TW.within_module(m.module, x), (AShim, ACaller))
function live()
    out = IdSet{Any}()
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            mi isa Core.MethodInstance && isdefined(mi, :cache) || continue
            ci = mi.cache
            while true
                (mine(m) || any(p -> p isa Type && p <: Vector{Float64}, mi.specTypes isa DataType ? mi.specTypes.parameters : ())) && ci.max_world == typemax(UInt) && push!(out, ci)
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
    return out
end
c0 = live(); nmine = count(ci -> mine(CC.get_ci_mi(ci).def), c0)
@eval using ALater
ended = [ci for ci in c0 if ci.max_world != typemax(UInt)]
right(nmine >= 7 && isempty(ended), "a later method of each assumed function ends none of $nmine code instances of the two packages, nor of $(length(c0) - nmine) of Base's at their types: $(length(ended)) $(first([CC.get_ci_mi(c).specTypes for c in ended], 5))")
include_string(Main, "module Down2\nusing TraitWorld, ACaller\n@enforce_fully_typed @trait_module\nexport d\n(d(v::Vector{F})::F) where {F <: FloatLike} = calc(v)\nend")
right(B.passed(ACaller) && B.RECHECKED[] == 0, "nor a kept verdict: $(B.RECHECKED[]) entries checked again")
right(Base.invokelatest(() -> AShim.mag(only(AShim.uniq([ALater.My(-1.0)])))) === ALater.My(1.0), "and the later type goes through")
# (5) a member that has no method: found by the check of the assumptions
struct NoStep <: AbstractRange{Int} end
r = check_assumptions(ACaller; at = Dict(AShim.steps => [Tuple{NoStep}], AShim.lie => [Tuple{Vector{String}}]))
st(f, sig) = [x.state for x in r.rows if x.assumption.method.name === f && x.sig === sig]
right(st(:steps, Tuple{typeof(steps), NoStep}) == [:no_method], "a member Base has no method for")
right(st(:lie, Tuple{typeof(lie), Vector{String}}) == [:breaks], "an assumption that breaks")
right(!isempty(st(:total, Tuple{typeof(total), Vector{Float64}})) && all(==(:holds), st(:total, Tuple{typeof(total), Vector{Float64}})), "one that holds")
right(any(x -> x.state === :unknown && x.sig === nothing, r.rows), "and what cannot be told is said")
