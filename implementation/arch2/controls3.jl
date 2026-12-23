# Cause 9 nearer still to the port: its own trait (`TraitDatum`), then the trait with fewer members or without its supertrait.   SETTING=on julia controls3.jl
include("controls-row.jl")
A = "9 two arguments tied by an associated type"
pre(sup, ms) = "module PreD\nusing TraitWorld\n@warn_not_fully_typed @trait_module\nexport Dt, asf\n@trait Dt{F <: FloatLike} $sup begin asf(x::Dt{F})::F; end\n" *
    join("@implement Dt{$(startswith(X, "F") ? X : "Float64")} $X begin asf(x) = $(startswith(X, "F") ? "x" : "Float64(x)") end\n" for X in ms) * "end"
two = "using ..PreD\nexport a, b\na(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = m\nb(x::Iterable{T}, m::F) where {F <: FloatLike, T <: Dt{F}} = a(x, m)"
body = replace(two, " = m\n" => " = (s = zero(F); for y in x; s += asf(y) - m; end; s)\n")
kw = "using ..PreD\nexport a, b\nfunction a(x::Iterable{T}, m::F, k::Bool)::F where {F <: FloatLike, T <: Dt{F}}\ns = zero(F)\nfor y in x\ns += asf(y) - m\nend\nk ? s : m\nend\nb(x::Iterable{T}, m::F, k::Bool) where {F <: FloatLike, T <: Dt{F}} = sqrt(a(x, m, k))"
ALL = ("Int8", "Int16", "Int32", "Int64", "Int128", "UInt8", "UInt16", "UInt32", "UInt64", "UInt128", "Float16", "Float32", "Float64")
for (n, sup, ms) in (("13 members, <: Comparable", "<: Comparable", ALL), ("13 members", "", ALL), ("3 members, <: Comparable", "<: Comparable", ("Int64", "Float32", "Float64")), ("Float64 alone, <: Comparable", "<: Comparable", ("Float64",)))
    quiet(() -> include_string(Main, pre(sup, ms)))
    row(A, n * ": a(x, m) = m", two)
    row(A, n * ": a body that reads both", body)
    row(A, n * ": a declared result", kw)
end
