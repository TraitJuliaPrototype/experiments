# The review of FT-T1, row U8: a package's AbstractString whose iterate state is a UInt, at its first use as Iterable.
using TraitWorld
module PU8
export StrU8
struct StrU8 <: AbstractString; s::String; end
Base.ncodeunits(x::StrU8) = ncodeunits(x.s)
Base.codeunit(x::StrU8) = UInt8
Base.codeunit(x::StrU8, i::Integer) = codeunit(x.s, i)
Base.isvalid(x::StrU8, i::Integer) = isvalid(x.s, i)
Base.iterate(x::StrU8) = iterate(x, UInt(1))
function Base.iterate(x::StrU8, i::UInt)
    r = iterate(x.s, Int(i))
    r === nothing && return nothing
    return (r[1], UInt(r[2]))
end
end
using .PU8
countc(xs::Iterable{Char}) = (n = 0; for _ in xs; n += 1; end; n)
for (l, f) in (("isa Reiterable{Char, Int}", () -> StrU8("ab") isa Reiterable{Char, Int}),
               ("check_member", () -> TraitWorld.check_member(Reiterable{Char, Int}, StrU8)[3]),
               ("countc(StrU8)", () -> countc(StrU8("ab"))),
               ("Dynamic{Iterable{Char, Int}}(StrU8)", () -> typeof(Dynamic{Iterable{Char, Int}}(StrU8("ab")))),
               ("check_laws(Reiterable, [StrU8])", () -> check_laws(Reiterable, Any[StrU8("ab")])))
    r = try f() catch e; string("raises ", typeof(e), ": ", first(split(sprint(showerror, e), '\n'))) end
    println(rpad(l, 40), " ", first(string(r), 300))
end
