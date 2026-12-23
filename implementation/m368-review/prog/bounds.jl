# The review of m368 (E-854), with m424: an application whose bound names a set, at parameters that are unions with a set,
# by a call at run time, by compiled code at the types and from an array's element type, before and after memberships change.
# The oracle: `F{P}` is made exactly where P is under the bound by the memberships in force; and it is the type of P, not of
# a type equal to P by a membership.       bounds.jl <first seed> <trials>
using TraitWorld, Random
include(joinpath(@__DIR__, "oracle.jl")); using .Oracle; include(joinpath(@__DIR__, "defs.jl"))
ev(s) = Core.eval(Main, Meta.parse(s)); const cnt = Dict{String,Int}(); inc(k) = (cnt[k] = get(cnt, k, 0) + 1)
out(f, a...) = try Base.invokelatest(f, a...) catch e; e isa TypeError ? :TE : nameof(typeof(e)) end
function trial(id)
    r = MersenneTwister(id); w = newworld(); E, J, Z = Symbol.(("E", "J", "Z"), id)
    ev("struct $E end"); ev("struct $J end"); ev("@trait $Z"); ev("@implement PP $E"); w.mem[E] = Set([:PP]); push!(w.sets, Z); w.mem[Z] = Set{Symbol}()
    nm = (sets = [:PP, :PP, :QQ, Z], conc = [CONC; E; E; J; J], abs = ABS)
    b = rand(r) < 0.6 ? N(rnd(r, nm.sets)) : U(N(rnd(r, nm.sets)), N(rnd(r, [nm.sets; nm.conc])))
    two = rand(r) < 0.3; ev("struct F$id{T<:$(src(b))$(two ? ",S<:T" : "")} end"); F = ev("F$id"); ev("rt$id(p...) = Core.apply_type(F$id, p...)")
    if two; ev("ty$id(::Type{T}, ::Type{S}) where {T,S} = F$id{T,S}"); ev("el$id(::Vector{T}, ::Vector{S}) where {T,S} = F$id{T,S}"); ev("ob$id(::Vector{T}, ::Vector{S}) where {T,S} = F$id{T,S}()")
    else ev("ty$id(::Type{T}) where {T} = F$id{T}"); ev("el$id(::Vector{T}) where {T} = F$id{T}"); ev("ob$id(::Vector{T}) where {T} = F$id{T}()"); end
    ps = Any[closed(r, nm) for _ in 1:4]; append!(ps, [U(x, N(rnd(r, [E, J, Z, :PP]))) for x in ps[1:3]]); hist = String[]
    for phase in 1:4
        if phase > 1
            e = rand(r, 1:3)
            if e == 1 && !isempty(w.mem[E]); ev("delete_membership(PP, $E)"); empty!(w.mem[E]); push!(hist, "E out")
            elseif e == 2; X = rnd(r, [:PP, :QQ, Z]); ev("@implement $X $J"); w.mem[J] = union(get(w.mem, J, Set{Symbol}()), [X]); push!(hist, "J in $X")
            elseif !(:PP in w.mem[Z]); ev("@implement PP $Z"); push!(w.mem[Z], :PP); push!(hist, "Z in PP")
            else ev("delete_membership(PP, $Z)"); delete!(w.mem[Z], :PP); push!(hist, "Z out"); end
        end
        for p in ps
            q = rnd(r, ps); P, Q = Base.invokelatest(ev, src(p)), Base.invokelatest(ev, src(q)); a = two ? (P, Q) : (P,)
            ok = wsub(w, p, b) && (!two || wsub(w, q, p))
            for k in randperm(r, 4)
                g = ev(("rt", "ty", "el", "ob")[k] * string(id)); x = k <= 2 ? out(g, a...) : out(g, map(t -> Vector{t}(undef, 0), a)...); inc("calls"); k == 4 && !(x isa Symbol) && (x = typeof(x))
                good = ok ? (x isa DataType && x.parameters[1] === P && (!two || x.parameters[2] === Q)) : x === :TE
                good && continue
                inc(ok ? "bad_refused_or_other" : "bad_made"); println("MIS trial $id phase $phase ", ("run time", "Type{T}", "Vector{T}", "made")[k], ": F{T<:$(src(b))$(two ? ",S<:T" : "")} at $(src(p))$(two ? ", " * src(q) : ""): $x, oracle $(ok ? "made" : "TypeError") | ", join(hist, ", "))
            end
        end
    end
    inc("types")
end
redirect_stderr(devnull) do
    err = 0
    for id in parse(Int, ARGS[1]):(parse(Int, ARGS[1]) + parse(Int, ARGS[2]) - 1); try Base.invokelatest(trial, id) catch e; err += 1; println("ERR trial $id ", split(sprint(showerror, e), '\n')[1]) end; flush(stdout); end
    println("bounds: errors $err ", join(["$k $(cnt[k])" for k in sort!(collect(keys(cnt)))], " "))
end
