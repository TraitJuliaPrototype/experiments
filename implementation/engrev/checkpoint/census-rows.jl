# engjudge: which methods that upstream's packages define of Julia's functions fall within a row one would declare, and return outside it.
#   julia --project=<env> census-rows.jl Pkg1,Pkg2,...      (plain v1.13.2; owners as ../big/census.jl reads them)
# A row: a function, its argument types (variables free), its result. A method is "within" where its signature meets the row's.
# Its result is Julia's own inference of the method at that meeting. "outside": no subtype of the row's result (variables read as any type);
# "disjoint": no value in common. A reading by inference: a method whose result is not inferred counts as outside, and is marked.
src = read("/p/projects/coen/julia-trait-bound/experiments/implementation/big/census.jl", String)
include_string(Main, src[1:prevind(src, findfirst("const HAS_SETS", src)[1])], "census.jl")
const CC = Base.Compiler
T = TypeVar(:T); N = TypeVar(:N); K = TypeVar(:K); V = TypeVar(:V)
rows = Any[
 # (name, function, argument types, variables, result)   -- Julia's containers, in the variable's terms
 ("push!(::Vector{T}, x)::Vector{T}", push!, (Vector{T}, Any), (T,), Vector{T}),
 ("append!(::Vector{T}, x)::Vector{T}", append!, (Vector{T}, Any), (T,), Vector{T}),
 ("pop!(::Vector{T})::T", pop!, (Vector{T},), (T,), T),
 ("getindex(::Array{T,N}, ::Int)::T", getindex, (Array{T,N}, Int), (T, N), T),
 ("setindex!(::Array{T,N}, x, ::Int)::Array{T,N}", setindex!, (Array{T,N}, Any, Int), (T, N), Array{T,N}),
 ("iterate(::Array{T,N})::Union{Nothing,Tuple{T,Int}}", iterate, (Array{T,N},), (T, N), Union{Nothing,Tuple{T,Int}}),
 ("iterate(::Array{T,N}, ::Int)::Union{Nothing,Tuple{T,Int}}", iterate, (Array{T,N}, Int), (T, N), Union{Nothing,Tuple{T,Int}}),
 ("length(::Array)::Int", length, (Array,), (), Int),
 ("first(::Vector{T})::T", first, (Vector{T},), (T,), T),
 ("last(::Vector{T})::T", last, (Vector{T},), (T,), T),
 ("sort(::Vector{T})::Vector{T}", sort, (Vector{T},), (T,), Vector{T}),
 ("sort!(::Vector{T})::Vector{T}", sort!, (Vector{T},), (T,), Vector{T}),
 ("similar(::Array{T,N})::Array{T,N}", similar, (Array{T,N},), (T, N), Array{T,N}),
 ("eachindex(::Vector)::Base.OneTo{Int}", eachindex, (Vector,), (), Base.OneTo{Int}),
 ("lastindex(::Vector)::Int", lastindex, (Vector,), (), Int),
 ("getindex(::Dict{K,V}, k)::V", getindex, (Dict{K,V}, Any), (K, V), V),
 ("setindex!(::Dict{K,V}, v, k)::Dict{K,V}", setindex!, (Dict{K,V}, Any, Any), (K, V), Dict{K,V}),
 ("haskey(::Dict, k)::Bool", haskey, (Dict, Any), (), Bool),
 ("get(::Dict{K,V}, k, ::V)::V", get, (Dict{K,V}, Any, V), (K, V), V),
 # every value
 ("isempty(x)::Bool", isempty, (Any,), (), Bool),
 ("in(x, c)::Bool", in, (Any, Any), (), Bool),
 ("any(f, c)::Bool", any, (Any, Any), (), Bool),
 ("all(f, c)::Bool", all, (Any, Any), (), Bool),
 ("allunique(c)::Bool", allunique, (Any,), (), Bool),
 ("length(x)::Int", length, (Any,), (), Int),
 ("<(a, b)::BoolLike (Union{Bool,Missing} here)", <, (Any, Any), (), Union{Bool,Missing}),
 ("string(xs...)::AbstractString", string, (Vararg{Any},), (), AbstractString),
 ("first(x) (any result: the count of methods)", first, (Any,), (), Any),
 ("iterate(x) (any result: the count of methods)", iterate, (Any,), (), Any),
 ("getindex(x, i...) (any result: the count of methods)", getindex, (Any, Vararg{Any}), (), Any),
 ("push!(x, y...) (any result: the count of methods)", push!, (Any, Vararg{Any}), (), Any),
]
wrap(@nospecialize(t), vars) = (for v in reverse(vars); t = UnionAll(v, t); end; t)
function result_of(m::Method, @nospecialize(ti))
    try
        env = ccall(:jl_type_intersection_with_env, Any, (Any, Any), ti, m.sig)::Core.SimpleVector
        mi = CC.specialize_method(m, env[1], env[2]::Core.SimpleVector)
        r = CC.typeinf_type(CC.NativeInterpreter(), mi)
        return r === nothing ? Any : r
    catch
        return missing
    end
end
println("ROWS\tmethods of packages within\treturn outside\tdisjoint\tnot inferred\tJulia's own outside\tthe row")
for (name, f, args, vars, res) in rows
    sig = wrap(Tuple{typeof(f), args...}, vars); R = wrap(res, vars)
    within = 0; outside = 0; disjoint = 0; unknown = 0; own_out = 0; ex = String[]; jex = String[]
    for m in methods(f)
        ti = typeintersect(m.sig, sig); ti === Union{} && continue
        d = owner(m.module)
        r = result_of(m, ti)
        out = r === missing || !(r <: R)
        if d === :Julia
            out && r !== Union{} && (own_out += 1; length(jex) < 3 && push!(jex, string(first(replace(string(m.sig), r"\s+" => " "), 110), " => ", first(string(r), 50))))
            continue
        end
        d === :Main && continue
        within += 1
        r === missing && (unknown += 1)
        if out && r !== Union{}
            outside += 1
            r !== missing && typeintersect(r, R) === Union{} && (disjoint += 1)
            r !== missing && typeintersect(r, R) === Union{} && println("   DISJOINT\t", d, ": ", first(replace(string(m.sig), r"\s+" => " "), 120), " => ", first(string(r), 60))
            length(ex) < 4 && push!(ex, string(d, ": ", first(replace(string(m.sig), r"\s+" => " "), 120), " => ", first(string(r), 60)))
        end
    end
    println("ROW\t", within, "\t", outside, "\t", disjoint, "\t", unknown, "\t", own_out, "\t", name)
    foreach(e -> println("   EX\t", e), ex); foreach(e -> println("   JULIA\t", e), jex)
end
n = Ref(0); Base.visit(Core.methodtable) do m; m isa Method && owner(m.module) !== :Julia && (n[] += 1); end
println("SUM methods of packages ", n[])
