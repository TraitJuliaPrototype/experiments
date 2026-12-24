# dump.jl <out> [package…]: the result type and effects of every cached instance of Julia's own owner (the sysimage's and the packages' images'), valid now, by signature and policy.
out = popfirst!(ARGS); for p in ARGS; Core.eval(Main, :(using $(Symbol(p)))); end
const HAS = isdefined(Core, :implements); const NG = r"#\d+#?\d*|##\w+#\d+|_\d+\b"
fl(ci) = HAS && (ci.flags & 0x20) != 0; g2(ci) = HAS && (ci.flags & 0x10) != 0
open(out, "w") do io
    function m_(m)
        for mi in Base.specializations(m); ci = isdefined(mi, :cache) ? mi.cache : nothing
            while ci !== nothing
                if ci.owner === nothing && ci.max_world == typemax(UInt) && isdefined(ci, :rettype)
                    s = try string(m.module, " ", mi.specTypes) catch; "?" end; r = try string(ci.rettype) catch; "?" end
                    println(io, replace(string(s, "\t", fl(ci) ? "F" : "P", "\t", r, "\t", string(ci.ipo_purity_bits, base = 16), "\t", g2(ci)), "\n" => " "))
                end
                ci = isdefined(ci, :next) ? ci.next : nothing
            end; end; true
    end
    for mt in (isdefined(Core, :methodtable) ? (Core.methodtable,) : (Core.GlobalMethods,)); Base.visit(m_, mt); end
end
