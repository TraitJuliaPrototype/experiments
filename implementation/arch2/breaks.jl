# The rows that Base, or a type of a package's own, breaks: the call run and its result beside the row's.   SETTING=off
t(row, f, T) = (r = try f() catch e; e end; println(r isa T ? "within " : "BREAKS ", "\t", row, "\t", first(replace(repr(typeof(r)), r"\s+" => " "), 100)))
t("setindex!(d::D, v, k)::D, at ENV", () -> setindex!(ENV, "1", "ARCH2"), Base.EnvDict)
t("push!(c::C, x)::C, at CompositeException", () -> push!(CompositeException(), ErrorException("a")), CompositeException)
t("push!(c::C, x)::C, at ENV", () -> push!(ENV, "ARCH2" => "1"), Base.EnvDict)
struct S2 <: AbstractString end
t("string(xs...)::String, at a string type of one's own", () -> string(S2()), String)
struct Sy <: Real; x::Int; end                 # as Symbolics' `Num`: its order is an expression
Base.:<(a::Sy, b::Sy) = "a < b"
Base.:(==)(a::Sy, b::Sy) = true
t(">(a, b)::BoolLike, at a number with a symbolic order", () -> Sy(1) > Sy(2), Union{Bool,Missing})
struct MySet <: AbstractSet{Any}; v::Vector{Any}; end
Base.length(s::MySet) = length(s.v); Base.iterate(s::MySet, i...) = iterate(s.v, i...)
t("in(x, s::AbstractSet)::Bool, `missing` in a set type of one's own", () -> in(missing, MySet([1, 2])), Bool)
t("length(r::AbstractRange)::IntegerLike, at a length that is a Bool", () -> length(StepRangeLen(1.0, 1.0, true)), Union{Base.BitInteger,BigInt})
t("length(r::AbstractRange)::IntegerLike, at UInt128", () -> length(UInt128(1):UInt128(3)), Union{Base.BitInteger,BigInt})
t("isempty(x)::Bool, at a LinRange", () -> isempty(LinRange(1, 2, 0)), Bool)
t("copy(d::AbstractDict{K, V})::AbstractDict{K, V}, at ENV", () -> copy(ENV), AbstractDict{String,String})
t("copy(d::AbstractDict{K, V})::AbstractDict{K, V}, at a WeakKeyDict", () -> copy(WeakKeyDict{Any,Int}()), AbstractDict{Any,Int})
t("(not entered) step(r::AbstractRange{T})::T", () -> step(StepRange(0x01, 1, 0x05)), UInt8)
t("(not entered) map(f, v)::Vector{T}", () -> map(x -> x, Real[1, 2]), Vector{Real})
t("(not entered) collect(itr::Iterable{T})::Vector{T}, at a matrix", () -> collect([1 2; 3 4]), Vector{Int})
