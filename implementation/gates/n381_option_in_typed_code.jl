# project: TraitWorld
# Gate (E-1013; ../opt/): what fully typed code knows of `Option`. Its operations state their results, so a package takes a value out, makes one, compares and orders `Option`s, at a known type and where
# `T` is open; one that forgets that a value may be missing is refused at its own end, with the call and the way out.
#     julia --project=<TraitWorld> n381_option_in_typed_code.jl
using Test, TraitWorld
const O = Option{Float64}
said(e) = sprint(showerror, e isa LoadError ? e.error : e)
tm(name, body) = Core.eval(Main, Meta.parse("module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module\nexport f\n$body\nend"))
runs(name, body, args...) = Base.invokelatest(tm(name, body).f, args...)
refused(name, body) = try tm(name, body); "nothing refused" catch e; said(e) end
v = O[1, missing, 3]
@testset "Option in typed code" begin
    @testset "a known type" begin
        @test runs(:Test1, "function f(v::Vector{Option{Float64}})::Float64\n s = 0.0\n for x in v\n  ismissing(x) || (s += x[])\n end\n return s\nend", v) == 4.0
        @test runs(:Else1, "f(v::Vector{Option{Float64}})::Vector{Float64} = [coalesce(x, 0.0) for x in v]", v) == [1, 0, 3]
        @test runs(:Mask, "f(v::Vector{Option{Float64}})::Vector{Bool} = [coalesce(x > 1.0, false) for x in v]", v) == [false, false, true]
        @test runs(:Masks, "f(v::Vector{Option{Float64}})::Vector{Bool} = coalesce.(v .> 1.0, false)", v) == [false, false, true]
        @test isequal(runs(:Over, "f(x::Option{Float64}, y::Option{Float64})::Option{Bool} = x <= y", v[1], v[2]), Option{Bool}(missing))
        @test runs(:Same, "f(x::Option{String}, y::String)::Bool = x == y", Option("a"), "a")
        @test isequal(runs(:Push, "f(v::Vector{Float64})::Vector{Option{Float64}} = (o = Option{Float64}[]; for x in v; push!(o, x); push!(o, missing); end; o)", [1.0]), O[1, missing])
    end
    @testset "where T is open" begin
        @test runs(:Values, "(f(v::Vector{Option{T}})::Vector{T}) where {T} = (o = T[]; for x in v; ismissing(x) || push!(o, x[]); end; o)", Option{String}["a", missing]) == ["a"]
        @test runs(:Else, "(f(v::Vector{Option{T}}, d::T)::Vector{T}) where {T} = T[coalesce(x, d) for x in v]", v, 0.0) == [1, 0, 3]
        @test isequal(runs(:Make, "(f(v::Vector{T}, keep::Vector{Bool})::Vector{Option{T}}) where {T} = Option{T}[keep[i] ? Option{T}(v[i]) : Option{T}(missing) for i in eachindex(v)]", [1.0, 2.0], [true, false]), O[1, missing])
        @test isequal(runs(:Stored, "(f(v::Vector{T})::Vector{Option{T}}) where {T} = (o = Option{T}[]; for x in v; push!(o, x); push!(o, missing); end; o)", [1.0]), O[1, missing])
        @test runs(:Largest, "function f(v::Vector{T})::T where {T <: Base.Comparable}\n b = v[1]\n for x in v\n  isless(b, x) && (b = x)\n end\n return b\nend", v[[1, 3]]) == 3
        @test runs(:Count, "function f(v::Vector{T}, y::T)::Int where {T <: Base.Equatable}\n n = 0\n for x in v\n  x == y && (n += 1)\n end\n return n\nend", v, O(missing)) == 1
        @test isequal(runs(:Twice, "(f(v::Vector{T})::Vector{T}) where {T} = (w = T[v[1]]; push!(w, v[2]); w)", v), v[1:2])          # finding 1118's case: the cells have one type
        # (`[x]` holds items of `x`'s own type: at a `Vector{Real}` the same code raises, `push!([1], 2.5)`)
        @test occursin("`T[x]` holds any `T`", refused(:Own, "(f(v::Vector{T})::Vector{T}) where {T} = (w = [v[1]]; push!(w, v[2]); w)"))
    end
    @testset "forgotten" begin
        @test occursin(r"typeof\(\+\), Float64, .*Option\{Float64\}", refused(:Forgot, "f(v::Vector{Option{Float64}})::Float64 = (s = 0.0; for x in v; s += x; end; s)"))
        @test occursin("Option", refused(:Less, "f(x::Option{Float64})::Bool = x > 1.0"))
        @test occursin("Option", refused(:Branch, "f(x::Option{Float64})::Int = x > 1.0 ? 1 : 2"))
    end
end
println("n381_option_in_typed_code: OK")
