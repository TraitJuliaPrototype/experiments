# Question 5: a declared result whose place may hold a type, in fully typed code: what the check says and what the run gives, as the code stands; and with WIDE=1 what the check says
# where the bounds check reads the widened result (the builder's proposal for 1219: each such place takes every type).
using TraitWorld
if get(ENV, "WIDE", "0") == "1"
    @eval TraitWorld.Bounds begin
        wide1(@nospecialize(r)) = r isa Union ? Union{wide1(r.a), wide1(r.b)} : r isa DataType && r.name === Tuple.name && !any(p -> p isa Core.TypeofVararg, r.parameters) ?
            Tuple{Any[(q = wide1(p); typeintersect(q, Type) === Union{} ? q : Union{q, Type}) for p in r.parameters]...} : r
    end
    src = read(joinpath(pkgdir(TraitWorld), "src", "bounds.jl"), String); i = findfirst("function CC.declared_operation_result(interp::BoundsInterp", src)[1]; j = findnext("\nend\n", src, i)[1]
    body = replace(src[i:j+3], "return r === nothing ? beside_result(interp.st, atype) : r" => "return r === nothing ? beside_result(interp.st, atype) : wide1(r)")
    occursin("wide1", body) || error("the text changed"); include_string(TraitWorld.Bounds, body)
end
load(s) = try Base.with_logger(() -> include_string(Main, s), Base.CoreLogging.NullLogger()); "passes" catch e; while e isa LoadError; e = e.error; end; "refused: " * first(replace(sprint(showerror, e), "\n" => " / "), 700) end
const HEAD = "using TraitWorld\n@enforce_fully_typed @trait_module\n"
println("a fully typed member: ", load("module F\n$(HEAD)public Ty2, Nx2, P\n@trait Ty2 begin; nm(x::Ty2)::String; end\nnm(::Type{Int})::String = \"Int\"\n@implement Ty2 Type{Int}\n@trait Nx2 begin; nx(x::Nx2)::Tuple{Ty2,Int}; end\nstruct P; end\nnx(p::P) = (Int, 1)\n@implement Nx2 P\nend"))
println("the traits, their members in no mode: ", load("module G\nusing TraitWorld\n@trait_module\nexport nm, nx, P, Q, mk, Ty, Nx, df\n@trait Ty begin; nm(x::Ty)::String; end\nnm(::Type{Int})::String = \"Int\"\n@implement Ty Type{Int}\n@trait Nx begin; nx(x::Nx)::Tuple{Ty,Int}; end\nstruct P; end\nnx(p::P) = (Int, 1)\n@implement Nx P\nstruct Q; end\nnx(p::Q) = (Int, 2)\n@implement Nx Q\nmk()::Vector{Nx} = Nx[P(), Q()]\n@declare df(x::Nx)::Tuple{Ty,Int}\ndf(x::Nx) = (Int, 1)\nend"))
println("nm(nx(p)[1]) at the trait: ", load("module U1\n$(HEAD)using ..G: nm, nx, Nx, Ty\npublic name1\nname1(p::Nx)::String = nm(nx(p)[1])\nend"))
println("the same, unpacked:        ", load("module U2\n$(HEAD)using ..G: nm, nx, Nx, Ty\npublic name2\nname2(v::Vector{Nx})::String = (s = \"\"; for p in v; (t, n) = nx(p); s = string(s, nm(t)); end; s)\nend"))
println("a loop over Iterable{Ty}:  ", load("module U3\n$(HEAD)using ..G: nm, Ty\nusing TraitWorld.BaseTraits: Iterable\npublic name3\nname3(c::Iterable{Ty})::Int = (n = 0; for t in c; n += ncodeunits(nm(t)); end; n)\nend"))
println("a declared function:       ", load("module U4\n$(HEAD)using ..G: nm, df, Nx, Ty\npublic name4\nname4(v::Vector{Nx})::String = ((t, n) = df(v[1]); nm(t))\nend"))
t(f) = try; repr(Base.invokelatest(f)) catch e; first(replace(sprint(showerror, e), "\n" => " / "), 200) end
isdefined(Main, :U1) && println("run, name1(P()): ", t(() -> U1.name1(G.P())))
isdefined(Main, :U2) && println("run, name2(mk()): ", t(() -> U2.name2(G.mk())))
isdefined(Main, :U3) && println("run, name3(Ty[Int, Int]): ", t(() -> U3.name3(G.Ty[Int, Int])))
isdefined(Main, :U4) && println("run, name4(mk()): ", t(() -> U4.name4(G.mk())))
