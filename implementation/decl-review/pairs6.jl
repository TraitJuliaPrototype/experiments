# decl-review: a set named by a package under FloatLike and Floatable, as traits §4.5 writes it
include(joinpath(@__DIR__, "..", "chk2-review", "parts_of.jl"))
NS = "@trait MachineFloat <: (FloatLike, Floatable)\n@implement MachineFloat Float64\n@implement MachineFloat Float32\n"
for (n, b, r) in (("add", "x + x", "T"), ("half", "0.5 * x", "T"), ("f64", "Float64(x + x)", "Float64"), ("zero", "x + zero(T)", "T"))
    p("named-$n", "export f, MachineFloat\n" * NS * "function f(x::T)::$r where {T <: MachineFloat}\nreturn $b\nend\n", "export Own\nstruct Own; raw::Int; end\n", u("f(1.0f0)"); want = :ok)
end
# a range of Julia's whose length is no Int, met through a struct's field (choice 4)
LEN = "export f, H, k\nstruct H{T}; v::AbstractVector{T}; end\nk(n::Int)::Int = n\nfunction f(h::H{T})::Int where {T}\nreturn k(length(h.v))\nend\n"
for (n, r) in (("uint", "UInt(1):UInt(3)"), ("int128", "Int128(1):Int128(3)"), ("int", "1:3"))
    p("len-$n", LEN, "export Own\nstruct Own; raw::Int; end\n", u("f(H($r))"); want = n == "int" ? :ok : :bad)
end
