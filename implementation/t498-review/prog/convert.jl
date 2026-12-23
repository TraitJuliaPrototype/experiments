# The ten `convert` methods of n86's list as a user writes them: what a definition of the same shape raises or warns, by the kind
# of module; and the 505/523 shapes.
using TraitWorld
const K = Ref(0)
const DEFS = ["struct S1{T} <: AbstractSet{T}; end\nBase.convert(::Type{T}, x::S1) where {T<:AbstractSet} = T(x)::T",
  "struct D1{K,V} <: AbstractDict{K,V}; end\nBase.convert(::Type{T}, x::D1) where {T<:AbstractDict} = T(x)::T",
  "struct R1 end\nBase.convert(::Type{T}, x::R1) where {T<:Tuple} = T((1,))::T",
  "struct R2 end\nBase.convert(::Type{T}, x::R2) where {T>:Missing} = missing",
  "struct R3 end\nBase.convert(::Type{T}, x::R3) where {T>:Nothing} = convert(Base.nonnothingtype_checked(T), 1)",
  "struct R4 end\nBase.convert(::Type{T}, x::R4) where {T<:AbstractVector} = T([1])::T",
  "struct R5 end\nBase.convert(::Type{T}, x::R5) where {T<:AbstractString} = T(\"a\")::T",
  "struct R6 end\nBase.convert(::Type{T}, x::R6) where {T<:Vector} = T([1])::T"]
for (what, opt) in ["plain" => "", "trait module" => "@trait_module", "warn" => "@warn_not_fully_typed @trait_module", "enforce" => "@enforce_fully_typed @trait_module"], d in DEFS
    path, io = mktemp(); r = "defined"
    redirect_stderr(io) do; Base.CoreLogging.with_logger(Base.CoreLogging.SimpleLogger(io)) do
        try Core.eval(Main, Meta.parse("module M$(K[] += 1)\nusing TraitWorld\n$opt\n$d\nend")) catch e; e isa LoadError && (e = e.error); r = string("REFUSED ", nameof(typeof(e)), ": ", first(replace(sprint(showerror, e), "\n" => " "), 330)) end; end; end
    close(io); said = replace(read(path, String), "\n" => " ")
    println(rpad(what, 13), rpad(split(split(d, "where ")[2], "=")[1], 24), r, isempty(said) ? "" : "   said: " * first(said, 330))
end
