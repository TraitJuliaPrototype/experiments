# Seed 3's definition that does not end (erase.jl), one method at a time, at a trait that erases, one that does not, and an
# abstract type; `plain`: in julia with no library
const PLAIN = "plain" in ARGS
PLAIN || @eval using TraitWorld
if PLAIN
    @eval module P; export Sh, Er, A, B; abstract type Er end; const Sh = Er; struct A <: Er end; struct B <: Er end; end
else
    include_string(Main, "module P\nusing TraitWorld\nexport Sh, Er, A, B\n@trait Sh begin; ar(s::Self)::Int; end\n@trait Er begin; @default_dynamic; er(s::Self)::Int; end\nstruct A; end; struct B; end\nar(::A) = 1; ar(::B) = 2; er(::A) = 1; er(::B) = 2\n@implement Sh A; @implement Sh B; @implement Er A; @implement Er B\nend")
end
using .P
for (i, l) in enumerate(eachsplit(read(joinpath(@__DIR__, "hang3.txt"), String), '\n'; keepempty = false)), tr in (PLAIN ? ["Er"] : ["Sh", "Er"])
    print(tr, " ", l, " ... "); flush(stdout)
    Core.eval(Main, Meta.parse(replace(l, "TR" => tr, "f(" => "f$tr("; count = 20)))
    println("defined"); flush(stdout)
end
