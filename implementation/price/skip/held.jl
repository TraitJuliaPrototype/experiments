# held.jl <package,...>: after the packages are loaded in this order, every code instance (Julia's owner) that holds, one line each, with D where it rests on
# facts. What holds with the validation skipped and not with it done is stale: the validation would have ended it.
for p in split(ARGS[1], ","); Core.eval(Main, Meta.parse("using $p")); end
str(@nospecialize(T), mi) = try; string(T); catch; string("cannot be printed: ", mi.def.sig, " #", hash(T)); end      # Julia's printing of some NamedTuple types raises
const R = Base.Compiler.ReinferUtils
println(stderr, "deep instances met by the validation ", R.SKIPPED[], ", others ", R.VALIDATED[])
Base.visit(Core.methodtable) do m
    m isa Method || return
    for mi in Base.specializations(m)
        isdefined(mi, :cache) || continue
        c = mi.cache
        while true
            c.owner === nothing && c.max_world == typemax(UInt) && println((c.flags & 0x10) != 0 ? "D" : "-", (c.flags & 0x20) != 0 ? "F" : "p", " ", str(mi.specTypes, mi), " @ ", m.module)
            isdefined(c, :next) || break; c = c.next
        end
    end
end
