# What the port as written (round 1) does where the check spoke: run, setting off.
using TraitWorld
t(n, f) = println(n, "\t", try repr(f()) catch e; "RAISES " * first(sprint(showerror, e), 160) end)
B(x) = Dynamic{Iterable{eltype(x)}}(x)
b = Base.inferencebarrier(B([3, 1, 2]))
t("collect at a box", () -> collect(b))
t("step of a range of UInt8", () -> typeof(step(StepRange(0x01, 1, 0x05))))
t("map narrows", () -> typeof(map(x -> x, Real[1, 2])))
struct R1 <: AbstractRange{Int} end
t("step of an AbstractRange without one", () -> step(R1()))
struct Fl <: AbstractFloat; x::Float64; end
t("a FloatLike / Int", () -> Fl(1.0) / 2)
t("string of an AbstractString", () -> typeof(string(SubString("abc", 1, 2))))
struct S2 <: AbstractString end
t("string of another AbstractString", () -> typeof(string(S2())))
t("in(missing, a set of one's own)", () -> begin @eval struct MySet <: AbstractSet{Any}; v::Vector{Any}; end; @eval Base.length(s::MySet) = length(s.v); @eval Base.iterate(s::MySet, i...) = iterate(s.v, i...); Base.invokelatest(() -> in(missing, MySet([1, 2]))) end)
t("push!(CompositeException)", () -> typeof(push!(CompositeException(), ErrorException("a"))))
t("push!(ENV, ...)", () -> typeof(push!(ENV, "ARCH2" => "1")))
t("copy(WeakKeyDict)", () -> typeof(copy(WeakKeyDict{Any,Int}())))
t("copy(ENV)", () -> typeof(copy(ENV)))
t("isempty(1:3), (LinRange)", () -> (isempty(1:3), isempty(LinRange(1, 2, 3)), isempty(StepRange(1, 1, 3))))
t("iterate(AbstractArray)", () -> typeof(iterate(view([1 2; 3 4], 1:1, 1:2))))
