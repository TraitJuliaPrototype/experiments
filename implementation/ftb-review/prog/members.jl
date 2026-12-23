# A set that gains members around the code the process runs (question (c)), with the library. MEMBERS_ORDER:
# `none`; `between`: the script runs `total` with one member, then declares two more and runs it again;
# `after`: the members first, then the run; `during`: a generator runs it while the output is inferred.
using TraitWorld
const ORDER = get(ENV, "MEMBERS_ORDER", "none")
@trait Shape begin
    area(s::Shape)::Float64
    tag(s::Shape)::Int
end
struct Sq; a::Float64; end
area(s::Sq) = s.a * s.a; tag(s::Sq) = 1
@implement Shape Sq
struct Bag; xs::Vector{Shape}; end
@noinline function total(b::Bag)
    t = 0.0
    for s in b.xs
        t += area(s) * tag(s)
    end
    return t
end
@noinline pick(i::Int, b::Bag)::Shape = b.xs[i]
say(w, x) = Core.println(Core.stderr, "process, ", w, ": ", x)
ORDER == "between" && say("one member", (total(Bag(Shape[Sq(2.0)])), tag(pick(1, Bag(Shape[Sq(2.0)])))))
struct Ci; r::Float64; end
area(s::Ci) = 3.0 * s.r * s.r; tag(s::Ci) = 2
@implement Shape Ci
struct Box{T}; v::T; end
area(s::Box{T}) where {T} = Float64(s.v) + sizeof(T); tag(s::Box{T}) where {T} = 10 + sizeof(T)
@implement Shape Box{T} where {T}
bag() = Bag(Shape[Sq(2.0), Ci(1.0), Box(3), Box(0x04), Box(Int16(5))])
ORDER in ("between", "after") && say("all", (total(bag()), tag(pick(4, bag()))))
# a program's own value at a member no code of the process met
@generated function during(x::Int)
    ORDER == "during" && Core.Compiler.closed_build() && say("while the output is inferred", (total(bag()), tag(pick(4, bag()))))
    return :x
end
function (@main)(args::Vector{String})::Cint
    n = during(length(args) + 1)
    b = bag(); push!(b.xs, Box(Int32(n)))
    println(Core.stdout, "answer ", total(b), " ", tag(pick(6, b)), " ", tag(pick(n + 1, b)))
    return 0
end
