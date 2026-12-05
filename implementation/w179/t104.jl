# T-104: a plain caller that inlines a method in fully typed mode runs its check
struct NotFT <: Exception end
ccall(:jl_set_fully_typed_hook, Cvoid, (Any,), site -> site[2] == 2 ? throw(NotFT()) : nothing)
sink(a) = a
eval(Base.pushmeta!(:(@inline ibad(v::Vector{Any}) = sink(v[1])), :fully_typed_enforce))
icall(v::Vector{Any}) = ibad(v) + 0 * 0
src = Base.code_typed(icall, (Vector{Any},))[1][1]
inl = !any(st -> Meta.isexpr(st, :invoke) && occursin("ibad", string(st.args[1])), src.code)
println("inlined: ", inl)
println("raises: ", try icall(Any[1]); false catch e; e isa NotFT end)
