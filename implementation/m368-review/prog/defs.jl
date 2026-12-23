# the world of the review's probes: three sets (RR in PP), and types in each
@trait PP; @trait QQ; @trait RR; @implement PP RR
struct A1 end; @implement PP A1
struct A2 end; @implement QQ A2
struct A3 end; @implement PP A3; @implement QQ A3
struct A4 end; @implement RR A4
abstract type AV end
struct V1 <: AV end; @implement PP V1
struct V2 <: AV end
struct V3 <: AV end; @implement QQ V3
struct Bx{T}; x::Int; end; Bx{T}() where {T} = Bx{T}(1)
struct Pr{A,B}; x::Int; end; Pr{A,B}() where {A,B} = Pr{A,B}(1)
newworld() = World(Dict(:V1 => :AV, :V2 => :AV, :V3 => :AV, :Int => :Signed, :Signed => :Integer, :Integer => :Real, :Real => :Number, :Float64 => :AbstractFloat, :AbstractFloat => :Real, :String => :AbstractString),
    Set([:PP, :QQ, :RR]), Dict(:A1 => Set([:PP]), :A2 => Set([:QQ]), :A3 => Set([:PP, :QQ]), :A4 => Set([:RR]), :V1 => Set([:PP]), :V3 => Set([:QQ]), :RR => Set([:PP])))
const CONC = [:A1, :A2, :A3, :A4, :V1, :V2, :V3, :Int, :Int, :Float64, :String]; const ABS = [:AV, :Number, :Integer]
