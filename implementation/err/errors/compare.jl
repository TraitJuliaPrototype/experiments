# julia --project compare.jl <bindir>: each case of `cases.jl` under each handler, the binary's text and exit code against the
# session's. A case prints only where they differ.
using TraitWorld
include(joinpath(@__DIR__, "cases.jl"))
bindir = ARGS[1]
function session(h, k)
    mktemp() do path, io
        code = redirect_stdio(stderr = io) do
            try
                Base.invokelatest(getfield(Cases, h), [k])
            catch e
                print(stderr, "ERROR: "); showerror(stderr, e); println(stderr); 1
            end
        end
        close(io); (read(path, String), code)
    end
end
function binary(h, k)
    e = IOBuffer(); p = run(pipeline(ignorestatus(`$bindir/all $h $k`); stderr = e, stdout = devnull))
    return String(take!(e)), p.exitcode
end
same = Ref(0); differ = Ref(0)
for h in ("uncaught", "by_showerror", "by_sprint", "by_msg", "by_msg_any", "by_print", "by_interp", "by_rethrow", "by_rethrow_e", "by_log"), k in String.(Cases.KEYS)
    s, b = session(Symbol(h), k), binary(h, k)
    if s == b
        same[] += 1
    else
        differ[] += 1
        println("== ", h, " ", k, "  exit ", s[2], " / ", b[2]); println("  session: ", replace(s[1], "\n" => "\n           ")); println("  binary:  ", replace(b[1], "\n" => "\n           "))
    end
end
println("SAME ", same[], "  DIFFER ", differ[])
