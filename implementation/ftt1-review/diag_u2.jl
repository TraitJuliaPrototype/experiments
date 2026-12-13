# The review of FT-T1: the UndefRefError at a method of `IteratorSize(::Type)` outside the declared union (rows U2, U3).
using TraitWorld
for (label, code) in (("U2 plain, a type returned", """
module DU2
struct WU2; end
Base.IteratorSize(::Type{WU2}) = Base.HasLength
end"""), ("U3 fully typed, a new IteratorSize", """
module DU3
using TraitWorld
@enforce_fully_typed @trait_module
struct WU3; end
struct ChunkedU3 <: Base.IteratorSize; end
Base.IteratorSize(::Type{WU3}) = ChunkedU3()
end"""), ("U2b plain, within the union", """
module DU2b
struct WU2b; end
Base.IteratorSize(::Type{WU2b}) = Base.SizeUnknown()
end"""), ("U2c plain, IteratorEltype outside", """
module DU2c
struct WU2c; end
Base.IteratorEltype(::Type{WU2c}) = :yes
end"""), ("U2d plain, IteratorSize at a value outside (no declaration there)", """
module DU2d
struct WU2d; end
Base.IteratorSize(::WU2d) = :weird
end"""))
    println("## ", label)
    try
        include_string(Main, code); println("defines")
        M = getglobal(Main, Symbol(split(split(code, '\n')[1])[2]))
        println("check_declared: ", [f.kind for f in check_declared(M).faults])
    catch e
        while e isa LoadError; e = e.error; end
        showerror(stdout, e, catch_backtrace()); println()
    end
end
