# probes of the order's corners: each a line `name: answers`
using TraitWorld
const FS = Function[]
ms(a, b) = (Int(Base.morespecific(a, b)), Int(Base.morespecific(b, a)))
p(n, f) = (r = try Base.invokelatest(f) catch e; string("RAISED ", first(split(sprint(showerror, e), "\n"))) end; println(rpad(n, 34), r); flush(stdout))
abstract type AV end; struct V1 <: AV end; struct V2 <: AV end; struct HT end; struct HU end; struct HV end
@trait Q; @trait R; @trait Sub; @trait PQ; @implement Q Sub
@implement Q HT; @implement Q HU; @implement R HU; @implement Sub HV
struct Fi2{T<:Q,N} end
struct SD <: Q end                       # declared under a set
abstract type AD <: Q end; struct AD1 <: AD end
# 1. a type made while the order is asked: its bound rests on a type's membership
p("1a fix1, bound, define", () -> (Core.eval(Main, quote
    f1a(q::Q, x::NTuple{N,Real}, y::Fi2{HT,N}, z::Vararg{Int,N}) where {N} = 1
    f1a(q::Q, x::NTuple{2,Integer}, y, z::Int, w::Int) = 2
    f1a(q::Q, x::Tuple{Real,Real}, y, z::Int, w::Int) = 3
    end); Base.invokelatest(f1a, HU(), (1.0, 2.0), Fi2{HT,2}(), 1, 2)))
p("1b morespecific", () -> ms(Tuple{Q,NTuple{N,Real},Fi2{HU,N},Vararg{Int,N}} where N, Tuple{Q,Tuple{Real,Real,Real},Any,Int,Int,Int}))
p("1c the bound's membership ended", () -> begin
    t = Tuple{Q,NTuple{N,Real},Fi2{HU,N},Vararg{Int,N}} where N
    Core.eval(Main, :(delete_membership(Q, HU)))
    r = Base.invokelatest(ms, t, Tuple{Q,NTuple{4,Real},Any,Int,Int,Int,Int})
    Core.eval(Main, :(@implement Q HU)); r end)
p("1d plain pair, membership ended", () -> begin
    t = Tuple{NTuple{N,Real},Fi2{HU,N},Vararg{Int,N}} where N
    Core.eval(Main, :(delete_membership(Q, HU)))
    r = Base.invokelatest(ms, t, Tuple{NTuple{5,Real},Any,Int,Int,Int,Int,Int})
    Core.eval(Main, :(@implement Q HU)); r end)
# 2. closed types declared under a set, against another set
for (n, a, b) in (("2a SD, R", Tuple{SD}, Tuple{R}), ("2b AD, R", Tuple{AD}, Tuple{R}), ("2c U{SD,R}, AD", Tuple{Union{SD,R}}, Tuple{AD}),
    ("2d AD, U{SD,R}", Tuple{AD}, Tuple{Union{SD,R}}),
    ("2e whole, X<:AV", Tuple{S,Z} where {X<:AV,S<:X,Z>:S}, Tuple{R,Z} where Z), ("2f whole, X<:AD", Tuple{S,Z} where {X<:AD,S<:X,Z>:S}, Tuple{R,Z} where Z),
    ("2g Ref{>:V1}, Ref{>:R}", Tuple{Ref{T}} where T>:V1, Tuple{Ref{T}} where T>:R), ("2h Ref{>:SD}, Ref{>:R}", Tuple{Ref{T}} where T>:SD, Tuple{Ref{T}} where T>:R),
    ("2i V{<:V1},V{<:R}", Tuple{Vector{<:V1}}, Tuple{Vector{<:R}}), ("2j V{<:SD},V{<:R}", Tuple{Vector{<:SD}}, Tuple{Vector{<:R}}),
    ("2k V{<:AD},V{<:U{R,Int}}", Tuple{Vector{<:AD}}, Tuple{Vector{<:Union{R,Int}}}),
    ("2l Ref{>:R},Ref{>:Sub}", Tuple{Ref{T}} where T>:Q, Tuple{Ref{T}} where T>:Sub),
    ("2m T{AD},T{<:R}", Tuple{Type{AD}}, Tuple{Type{<:R}}), ("2n T{V1},T{<:R}", Tuple{Type{V1}}, Tuple{Type{<:R}}),
    ("2o T{<:AD},T{<:R}", Tuple{Type{<:AD}}, Tuple{Type{<:R}}), ("2p T{V1},R", Tuple{Type{V1}}, Tuple{R}),
    ("2q Any,U{Any..}", Tuple{Any}, Tuple{Q}), ("2r DataType,R", Tuple{DataType}, Tuple{R}),
    ("2s Tuple{},R", Tuple{Tuple{}}, Tuple{R}), ("2t Tuple{Q},R", Tuple{Tuple{Q}}, Tuple{R}),
    ("2u diag T,T <: U{Int,Q}; U,U", Tuple{T,T} where T<:Union{Int,Q}, Tuple{Union{Int,Q},Union{Int,Q}}),
    ("2v diag T,T <: Q ; Number,Q", Tuple{T,T} where T<:Q, Tuple{Number,Q}),
    ("2w Int,Q ; T,T <: U{Number,Q}", Tuple{Int,Q}, Tuple{T,T} where T<:Union{Number,Q}),
    ("2x Vararg", Tuple{Vararg{Union{Int,Q}}}, Tuple{Vararg{Number}}), ("2y Vararg fixed", Tuple{Union{Int,Q},Vararg{Int}}, Tuple{Number,Number}),
    ("2z Bottom type", Tuple{Type{Union{}}}, Tuple{Type{<:Q}}))
    p(n, () -> ms(a, b))
end
# 3. sets with parameters
@trait P{T}; @trait P2{T}
@implement P{Int} P2{Int}
struct M1 end; @implement P2{Float64} M1; @implement P{Float64} M1
p("3a P2{F}, P{F} (only P2{Int} in P)", () -> ms(Tuple{P2{Float64}}, Tuple{P{Float64}}))
p("3b P2{Int}, P{Int}", () -> ms(Tuple{P2{Int}}, Tuple{P{Int}}))
p("3c P2{Int}, P{F}", () -> ms(Tuple{P2{Int}}, Tuple{P{Float64}}))
p("3d P2, P", () -> ms(Tuple{P2}, Tuple{P}))
f3(::P2{Float64}) = 2; f3(::P{Float64}) = 1
p("3e call at a member of both", () -> f3(M1()))
@trait X0; @trait Y0{T}; @implement X0 Y0{T} where {T<:Q}
struct M2 end; @implement Y0{HT} M2; struct M3 end; @implement Y0{V1} M3; @implement X0 M3
p("3f Y0{HT}, X0 (T<:Q)", () -> ms(Tuple{Y0{HT}}, Tuple{X0}))
p("3g Y0{V1}, X0", () -> ms(Tuple{Y0{V1}}, Tuple{X0}))
p("3h V{<:Y0{HT}}, V{<:X0}", () -> ms(Tuple{Vector{<:Y0{HT}}}, Tuple{Vector{<:X0}}))
p("3i U{Y0{HT},X0}, X0", () -> ms(Tuple{Union{Y0{HT},X0}}, Tuple{X0}))
# 4. three and more parts
All = Core.All
for (n, a, b) in (("4a All3,All2", Tuple{All{Q,R,PQ}}, Tuple{All{Q,R}}), ("4b All{Sub,R},All{Q,R}", Tuple{All{Sub,R}}, Tuple{All{Q,R}}),
    ("4c All{Sub,R},All{Q,PQ}", Tuple{All{Sub,R}}, Tuple{All{Q,PQ}}), ("4d All{AV,Q},V1", Tuple{All{AV,Q}}, Tuple{V1}), ("4e All{AV,Q},AV", Tuple{All{AV,Q}}, Tuple{AV}),
    ("4f All{AV,Q},U{AV,R}", Tuple{All{AV,Q}}, Tuple{Union{AV,R}}), ("4g U{All{Q,R},V1},Q", Tuple{Union{All{Q,R},V1}}, Tuple{Q}), ("4h U{All{Q,R},V1},AV", Tuple{Union{All{Q,R},V1}}, Tuple{AV}),
    ("4i V{<:All{Q,R}},V{<:Q}", Tuple{Vector{<:All{Q,R}}}, Tuple{Vector{<:Q}}), ("4j All{Q,R},All{R,PQ}", Tuple{All{Q,R}}, Tuple{All{R,PQ}}))
    p(n, () -> ms(a, b))
end
