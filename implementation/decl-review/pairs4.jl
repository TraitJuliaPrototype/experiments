# decl-review: a family's member at which a promotion with a Float64 gives another member; a chain; what is declared by A's own trait
include(joinpath(@__DIR__, "pairs3.jl")); empty!(PS)
R32 = RI * "Base.promote_rule(::Type{Du{Float64}}, ::Type{Float64}) = Du{Float64}\nBase.promote_rule(::Type{Du{Float32}}, ::Type{Float64}) = Du{Float64}\nBase.convert(::Type{Du{Float64}}, x::Du{Float32})::Du{Float64} = Du{Float64}(Float64(x.v), Float64(x.d))"
RI2 = "Base.promote_rule(::Type{Du{Float64}}, ::Type{Int}) = Du{Float64}\nBase.promote_rule(::Type{Du{Float32}}, ::Type{Int}) = Du{Float64}\nBase.convert(::Type{Du{Float64}}, x::Du{Float32})::Du{Float64} = Du{Float64}(Float64(x.v), Float64(x.d))"
for (n, b) in (("half", "0.5 * x"), ("add", "x + 0.5"), ("lt", "x < 0.5 ? x : x"), ("typed", "0.5 * x + x"))
    p("wide32-$n", FL(b), FAM(R32), u("f($D32)"))
end
p("wide32-int", FL("2 * x"), FAM(RI2), u("f($D32)"))
p("same32-lt", FL("x < 0.5 ? x : x"), FAM(RS), u("f($D32)"))
# a member with a method of its own beside a Float64
p("own-mix-other", FL("0.5 * x"), NUM * "Base.:*(a::Float64, b::My)::String = \"a\"", u("f(My(1.0))"))
p("own-mix-f32", FL("0.5 * x"), NUM * "Base.:*(a::Float64, b::My)::Float32 = 1.0f0", u("f(My(1.0))"))
p("own-mix-f64", FL("0.5 * x"), NUM * "Base.:*(a::Float64, b::My)::Float64 = 1.0", u("f(My(1.0))"); want = :ok)
