# A second program: only entries of the packages that pass the check, no function handed to a package whose result nothing declares, no caught exception shown.
# Each package is used at another one's type.
using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables
function (@main)(args::Vector{String})::Cint
    ms = Measurement{Float64}[]
    for text in ["3.1 ± 0.2", "2.4 ± 0.2", "8.9 ± 0.3", "6.0 ± 0.2"]
        push!(ms, parse(Measurement{Float64}, text))
    end
    hours = [0.0, 6.0, 12.0, 18.0]
    recent = RingBuffer(ms; capacity = 3)
    byhour = SortedMap([h => m for (h, m) in zip(hours, ms)])
    fit = linefit(hours, ms)
    root = bisect(x -> x * x - (2.0 ± 0.1), 0.0 ± 0.0, 2.0 ± 0.0; tol = 1e-6)
    path = integrate((u, t) -> -u, 1.0 ± 0.1, (0.0, 1.0); steps = 20, saveat = 10)
    print(Core.stdout, string(mean(recent)), "\n", string(std(ms)), "\n", string(median(ms)), "\n", string(fit.slope), "\n", string(Interpolant(hours, ms)(9.0)), "\n")
    print(Core.stdout, string(trapezoid(hours, ms)), "\n", string(root), "\n", string(last(path)[2]), "\n", string(weightedmean(recent)), "\n")
    print(Core.stdout, string(recent), "\n", string(first(byhour)[2]), "\n", string(maximum(recent)), "\n")
    t = table(byhour; header = ("hour", "temperature"))
    sort!(t, "temperature"; rev = true)
    print(Core.stdout, string(t), "\n", string(table(recent; header = ("i", "m"))), "\n")
    counts = countmap([value(m) > 5 ? 1 : 0 for m in ms])
    print(Core.stdout, string(table(counts)), "\n", bar(value(ms[1]), 10), "\n")
    return 0
end
