# FT-T2 probe P1: T-199 and the hierarchy on the stage's build
using TraitWorld
const TW = TraitWorld
function defmod(src)
    try
        Core.eval(Main, Meta.parse(src)); println("  defines")
    catch e
        println("  refused: ", first(sprint(showerror, e), 2500))
    end
end
println("== the hierarchy")
@show Int <: Arithmetic Int <: IntegerLike Int <: Base.Equatable Int <: Ordered BigInt <: IntegerLike Int8 <: Bounded
@show Float64 <: FloatLike Float64 <: Arithmetic BigFloat <: FloatLike Rational{Int} <: Arithmetic Rational{Int} <: Ordered
@show Complex{Float64} <: Arithmetic Complex{Float64} <: Ordered Bool <: Arithmetic BigInt <: Bounded Float64 <: Bounded
@show IntegerLike <: Arithmetic IntegerLike <: Additive FloatLike <: Base.Equatable
println("== members at first use")
f1(x::Arithmetic) = x * x + one(x)
f2(x::FloatLike) = x / (x + one(x))
f3(x::Ordered) = isless(x, x)
f4(x::Bounded) = typemax(x)
for (f, v) in ((f1, 3), (f1, big(3)), (f1, 1//2), (f1, 2.0 + 1im), (f2, 1.5), (f2, big"1.5"), (f2, Float16(1)), (f3, 1//2), (f4, Int8(1)))
    println("  ", f, "(", repr(v), ") = ", try repr(f(v)) catch e; sprint(showerror, e) end)
end
println("== boxes")
d = Dynamic{Arithmetic}(3)
@show d + 4 one(d) oftype(d, 5) (try d + d catch err; typeof(err) end)
e = Dynamic{IntegerLike}(Int8(3))
@show e + 1 e <= Int8(5) Int(e) isless(e, Int8(5)) isequal(e, e) e == e
g = Dynamic{FloatLike}(2.0)
@show g / 4.0 isnan(g) eps(g) typemax(g)
for (name, body) in (("P1A", "export onemore\nfunction onemore(xs::X)::IntegerLike where {X <: HasLength}\n length(xs) + one(length(xs))\nend"),
                     ("P1B", "export addi\nfunction addi(a::T, b::T)::T where {T <: IntegerLike}\n a + b\nend"),
                     ("P1C", "export mixi\nfunction mixi(a::T, b::T)::T where {T <: Arithmetic}\n a * b + one(a) - zero(b)\nend"),
                     ("P1D", "export noneq\nfunction noneq(xs::X)::Bool where {X <: HasLength}\n if length(xs) == zero(length(xs))\n return true\n end\n return false\nend"),
                     ("P1E", "export bad1\nfunction bad1(a::T, b::IntegerLike)::IntegerLike where {T <: IntegerLike}\n a + b\nend"),
                     ("P1F", "export eqar\nfunction eqar(a::T, b::T)::Bool where {T <: Arithmetic}\n if a == b\n return true\n end\n return false\nend"),
                     ("P1G", "export fl\nfunction fl(a::T, b::T)::T where {T <: FloatLike}\n isnan(a) ? b : a / (b + eps(b))\nend"),
                     ("P1H", "export ordd\nfunction ordd(a::T, b::T)::T where {T <: Ordered}\n isless(a, b) ? b : a\nend"),
                     ("P1I", "export twoT\nfunction twoT(a::T, b::S)::T where {T <: IntegerLike, S <: IntegerLike}\n a + b\nend"))
    println("== ", name, ": ", replace(body, "\n" => " "))
    defmod("module $name\nusing TraitWorld\n@enforce_fully_typed @trait_module surface = TraitBase\n$body\nend")
    M = Base.invokelatest(getglobal, Main, Symbol(name))
    for f in names(M; all = true)
        x = getglobal(M, f); x isa Function && parentmodule(x) === M && !startswith(string(f), "#") || continue
        for m in methods(x)
            cs = TW.check_signature(m); println("  sig: ", cs.sig)
        end
    end
end
println("== runs")
@show Base.invokelatest(P1A.onemore, [1, 2]) Base.invokelatest(P1B.addi, Int8(3), Int8(4))
