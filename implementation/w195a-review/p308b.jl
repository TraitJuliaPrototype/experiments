# W-195a review: open issue 308 (b) spot-checked: the optimized code at four of the oracle's lines (full2-next's
# record.fails), on any tree. For each instance, the statement the line names: its head (`call` dispatches, `invoke`
# does not) and its callee.
#     julia p308b.jl
using InteractiveUtils
println("julia ", Base.GIT_VERSION_INFO.commit_short)
function show_stmt(label, f, tt, pat)
    ct = code_typed(f, tt)[1].first
    hits = [(i, st) for (i, st) in enumerate(ct.code) if (Meta.isexpr(st, :call) || Meta.isexpr(st, :invoke)) && occursin(pat, string(st))]
    println(label, ": ", isempty(hits) ? "no statement with $pat" :
            join(["%$i $(st.head) $(first(string(st), 120))" for (i, st) in hits], "; "))
end
show_stmt("occursin(::String, ::AbstractString) [firstindex, rows constant]", occursin, (String, AbstractString), "firstindex")
show_stmt("_searchindex(::AbstractString, ::String, ::Int64) [firstindex]", Base._searchindex, (AbstractString, String, Int64), "firstindex")
show_stmt("register_error_hint(::Any, ::Type) [typename at Type, rows fact]", Base.Experimental.register_error_hint, (Any, Type), "typename")
show_stmt("datatype_pointerfree(::Type{<:NTuple{5,Any}}) [Core.invoke]", Base.datatype_pointerfree, (Type{T} where T<:NTuple{5,Any},), "invoke")
show_stmt("tail(::NTuple{39, Vector{Any}}) [a splat]", Base.tail, (NTuple{39, Vector{Any}},), "_apply_iterate")
