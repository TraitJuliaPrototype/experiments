# w352-review (E-713): a script of N top-level blocks, each with a loop and a use of a member that fails, caught, and some
# ordinary work; no explicit collection. `natural.jl <N>`. A long test file or notebook that shows failures looks so.
using RP
using RP: run1, nspf, nspg
const N = parse(Int, ARGS[1]); const MAXS = parse(Float64, get(ARGS, 2, "60"))
function main()
    wrong = String[]; n = 0; t0 = time()
    for k in 1:N
        time() - t0 > MAXS && break
        n = k
        r = Core.eval(Main, :(let s = 0; for i in 1:2; s += i; end; (run1(nspf, Val($k)), run1(nspg, Val($k))); end))
        x = [string(i) for i in 1:20_000]                                            # work that allocates
        r isa Tuple{String, String} && startswith(r[1], "raised Impl") && r[2] == "2" || push!(wrong, string(k, ": ", first(repr(r), 90)))
    end
    println("natural: ", n, " blocks in ", round(time() - t0; digits = 1), " s, collections ", Base.gc_num().pause, ", wrong ", length(wrong), "; first ", isempty(wrong) ? "none" : join(first(wrong, 3), " ; "))
end
main()
