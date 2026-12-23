# t527 (E-912): which types an `@implement` with a union in a bound puts in the set, against what its pattern names (`S <: the pattern`).
#     union.jl            each row is a declaration in a module of its own, and (type, wanted) pairs
using TraitWorld, Test
struct RA; end; struct RB; end; struct RN; end
const ROWS = Any[
 ("an element", "@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}", ["Vector{Float64} <: Q" => true, "Vector{Int} <: Q" => true, "Vector{AbstractFloat} <: Q" => true, "Vector{Union{Float32,Int}} <: Q" => true, "Vector{String} <: Q" => false, "Vector{Integer} <: Q" => false, "f(Float32[1]) == 1" => true, "f([\"\"]) == 2" => true]),
 ("concrete parts", "@implement Q Vector{T} where {T<:Union{Float64,Int}}", ["Vector{Float64} <: Q" => true, "Vector{Int} <: Q" => true, "Vector{Union{Float64,Int}} <: Q" => true, "Vector{Float32} <: Q" => false]),
 ("a nested union", "@implement Q Vector{T} where {T<:Union{Union{AbstractFloat,Int},Vector{<:Union{Signed,Char}}}}", ["Vector{Float32} <: Q" => true, "Vector{Vector{Int8}} <: Q" => true, "Vector{Vector{Char}} <: Q" => true, "Vector{Vector{String}} <: Q" => false]),
 ("two variables", "@implement Q Dict{K,V} where {K<:Union{Symbol,AbstractString}, V<:Union{AbstractFloat,Int}}", ["Dict{Symbol,Float64} <: Q" => true, "Dict{String,Int} <: Q" => true, "Dict{String,Float32} <: Q" => true, "Dict{Int,Int} <: Q" => false, "Dict{String,String} <: Q" => false]),
 ("a variable twice", "@implement Q Pair{T,T} where {T<:Union{AbstractFloat,Int}}", ["Pair{Float64,Float64} <: Q" => true, "Pair{Int,Int} <: Q" => true, "Pair{Float64,Int} <: Q" => false, "Pair{Float64,Float32} <: Q" => false]),
 ("in the trait's parameters", "@implement P{T} Vector{T} where {T<:Union{AbstractFloat,Int}}", ["Vector{Float64} <: P{Float64}" => true, "Vector{Int} <: P{Int}" => true, "Vector{Float64} <: P{Int}" => false, "Vector{Float64} <: P{AbstractFloat}" => false, "Vector{Float64} <: P" => true, "g(Float64[]) === Float64" => true]),
 ("a trait as a part", "@implement R RA; @implement Q Vector{T} where {T<:Union{R,Int}}", ["Vector{RA} <: Q" => true, "Vector{Int} <: Q" => true, "Vector{RN} <: Q" => false, "Vector{RB} <: Q" => false, "(@eval (@implement R RB); Vector{RB} <: Q)" => true]),
 ("type values", "err = nothing; try; @implement Q Type{T} where {T<:Union{AbstractFloat,Int}}; catch e; global err = e; end", ["Float64 isa Q || err isa TraitWorld.ImplementError" => true, "String isa Q" => false]),
 ("type values, one bound", "err = nothing; try; @implement Q Type{T} where {T<:AbstractFloat}; catch e; global err = e; end", ["Float64 isa Q || err isa TraitWorld.ImplementError" => true]),
 ("a bound that names a variable", "@implement Q Pair{S,T} where {S<:Union{AbstractFloat,Int}, T<:Vector{S}}", ["Pair{Float64,Vector{Float64}} <: Q" => true, "Pair{Float64,Vector{Int}} <: Q" => false, "Pair{Int,Vector{Int}} <: Q" => true]),
 ("the whole member", "@implement Q T where {T<:Union{Int8,Int16}}", ["Int8 <: Q" => true, "Int16 <: Q" => true, "Int <: Q" => false]),
 ("the whole member, an abstract part", "@implement Q T where {T<:Union{AbstractFloat,Int}}", ["Float64 <: Q" => true, "Int <: Q" => true, "Int8 <: Q" => false]),
 ("the whole member, a trait as a part", "@implement R RA; @implement Q T where {T<:Union{R,Int}}", ["RA <: Q" => true, "Int <: Q" => true, "RN <: Q" => false]),
 ("the whole member, in the trait", "@implement P{T} T where {T<:Union{Int8,Int16}}", ["Int8 <: P{Int8}" => true, "Int8 <: P{Int16}" => false]),
 ("the whole member, in the trait, an abstract part", "try; @implement P{T} T where {T<:Union{AbstractFloat,Int}}; catch e; global err = e; end", ["Float64 <: P{Float64} || err isa ArgumentError" => true, "Float64 <: P{AbstractFloat}" => false]),
 ("a block", "@implement Z Vector{T} where {T<:Union{AbstractFloat,Int}} begin; size1(x::Self) = length(x); end", ["Vector{Float64} <: Z" => true, "size1([1.0, 2.0]) == 2" => true, "size1([1, 2]) == 2" => true, "Vector{String} <: Z" => false]),
 ("a method with the bound", "size1(x::Vector{T}) where {T<:Union{AbstractFloat,Int}} = length(x); @implement Z Vector{T} where {T<:Union{AbstractFloat,Int}}", ["Vector{Float64} <: Z" => true, "h(Float32[1]) == 1" => true]),
 ("a method missing for a part", "size1(x::Vector{Int}) = length(x); err = nothing; try; @implement Z Vector{T} where {T<:Union{AbstractFloat,Int}}; h(Float64[]); catch e; global err = e; end", ["err isa TraitWorld.ImplementError || err isa MethodError || err isa TraitWorld.OperationError" => true]),
 ("forwarding", "struct Bo{T}; v::Vector{T}; end; size1(x::Vector) = length(x); @implement Z Vector{T} where {T}; @implement Z Bo{T} where {T<:Union{AbstractFloat,Int}} by v", ["Bo{Float64} <: Z" => true, "size1(Bo([1.0])) == 1" => true, "Bo{String} <: Z" => false]),
 ("taken back", "@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}; delete_membership(Q, Vector{T} where {T<:Union{AbstractFloat,Int}})", ["Vector{Float64} <: Q" => false, "Vector{Int} <: Q" => false, "Vector{AbstractFloat} <: Q" => false]),
 ("its mark deleted", "@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}; Base.delete_method(only(methods(getglobal(@__MODULE__, Symbol(\"#implement#\")))))", ["Vector{Float64} <: Q" => false, "Vector{Int} <: Q" => false, "Vector{AbstractFloat} <: Q" => false]),
 ("the whole member's mark deleted", "@implement Q T where {T<:Union{Int8,Int16}}; Base.delete_method(only(methods(getglobal(@__MODULE__, Symbol(\"#implement#\")))))", ["Int8 <: Q" => false, "Int16 <: Q" => false]),
 ("declared twice", "@implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}; @implement Q Vector{T} where {T<:Union{AbstractFloat,Int}}", ["Vector{Float64} <: Q" => true, "f([1.0]) == 1" => true]),
 ("a second instance", "@implement P{Int} Vector{T} where {T<:Union{AbstractFloat,Int}}; err = nothing; try; @implement P{Char} Vector{Float64}; catch e; global err = e; end", ["err isa TraitWorld.ImplementError" => true, "Vector{Float64} <: P{Int}" => true]),
 ("a union of families", "@implement Q T where {T<:Union{Vector{Int},Matrix}}", ["Vector{Int} <: Q" => true, "Matrix{Char} <: Q" => true, "Vector{Char} <: Q" => false]),
]
let bad = 0, n = 0
    for (name, decl, asks) in ROWS
        M = Core.eval(Main, :(module $(gensym(:M)); using TraitWorld; import Main: RA, RB, RN; end))
        out = String[]
        try
            include_string(M, "@trait Q; @trait R; @trait P{T}; @trait Z begin; size1(::Self)::Int; end\nf(x::Q) = 1; f(x) = 2; g(x::P{T}) where {T} = T; h(x::Z) = size1(x)\n" * replace(decl, "; " => "\n", " begin; " => " begin\n"))
            for (q, w) in asks
                n += 1; r = try Base.invokelatest(include_string, M, q) catch e; e isa LoadError ? nameof(typeof(e.error)) : nameof(typeof(e)) end
                r === w || (bad += 1; push!(out, "$q is $r, wanted $w"))
            end
        catch e
            n += 1; bad += 1; push!(out, "refused: " * first(sprint(showerror, e), 400))
        end
        println(rpad(name, 50), isempty(out) ? "right" : "WRONG  " * join(out, "; ")); flush(stdout)
    end
    println("wrong ", bad, " of ", n)
end
