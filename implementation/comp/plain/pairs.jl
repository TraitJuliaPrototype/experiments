# Each pair of packages at the other's types, and the program's own: a line per case, compared between the builds.
using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables
show3(x) = sprint(show, MIME"text/plain"(), x)
case(f, name) = println(name, ": ", try repr(f()) catch e; "raises " * first(sprint(showerror, e), 160) end)

ms = [1.0 ± 0.1, 3.0 ± 0.2, 2.0 ± 0.1, 5.0 ± 0.3]
rb = RingBuffer(ms; capacity = 3)
xs = [0.0, 1.0, 2.0, 3.0]

# Uncertain and RingBuffers
case("UR sum") do; sum(rb); end
case("UR max") do; maximum(rb); end
case("UR rolling") do; rolling(weightedmean, ms, 2); end
case("UR broadcast") do; collect(rb .* 2); end
case("UR weighted") do; weightedmean(rb); end
case("UR set") do; r = copy(rb); r[1] = 9.0 ± 1.0; push!(r, 1); collect(r); end
case("UR show") do; show3(rb); end
# Uncertain and SortedMaps
case("US keys") do; keys(SortedMap([m => i for (i, m) in enumerate(ms)])); end
case("US floorkey") do; floorkey(SortedMap([m => i for (i, m) in enumerate(ms)]), 2.5 ± 0.0); end
case("US values") do; mapvalues(m -> 2m, SortedMap(zip(xs, ms) |> collect .|> t -> t[1] => t[2])); end
case("US merge") do; m = SortedMap(1 => ms[1]); mergewith!(+, m, Dict(1 => ms[2], 2 => ms[3])); end
case("US count") do; countmap([ms; ms[1:2]]); end
case("US group") do; groupby(m -> value(m) > 2, ms); end
# Uncertain and Numerics
case("UN mean") do; mean(ms); end
case("UN std") do; std(ms); end
case("UN median") do; median(ms); end
case("UN quantile") do; quantile(ms, 0.25); end
case("UN standardize") do; standardize!(copy(ms)); end
case("UN linefit") do; linefit(xs, ms); end
case("UN linefit both") do; linefit(ms, ms); end
case("UN interpolant") do; Interpolant(xs, ms)(1.5); end
case("UN trapezoid") do; trapezoid(xs, ms); end
case("UN bisect") do; bisect(x -> x * x - (2.0 ± 0.1), 0.0 ± 0.0, 2.0 ± 0.0; tol = 1e-6); end
case("UN integrate") do; last(integrate((u, t) -> -u, 1.0 ± 0.1, (0.0, 1.0))); end
case("UN vector") do; last(integrate((u, t) -> -1 .* u, ms, (0.0, 1.0); steps = 10)); end
case("UN rollingmean") do; rollingmean(ms, 2); end
case("UN empty") do; mean(empty(ms)); end
# Uncertain and TextTables
case("UT table") do; string(table(ms)); end
case("UT row") do; string(addrow!(Table("a", "b"), ms[1], ms)); end
case("UT bar") do; bar(ms[2], 5); end
case("UT report") do; string(section!(Report("r"), "m", ms[1])); end
# RingBuffers and SortedMaps
case("RS group") do; groupby(iseven, RingBuffer([1, 2, 3, 4]; capacity = 3)); end
case("RS values") do; SortedMap("a" => RingBuffer([1, 2]), "b" => RingBuffer([3])); end
case("RS count") do; countmap(RingBuffer([1, 2, 2])); end
case("RS buffer") do; RingBuffer(SortedMap(2 => 'b', 1 => 'a')); end
# RingBuffers and Numerics
case("RN stats") do; (mean(rb), std(RingBuffer([1.0, 2.0, 4.0])), median(RingBuffer([3, 1, 2]))); end
case("RN fit") do; linefit(RingBuffer(xs; capacity = 3), RingBuffer([1.0, 2.0, 4.0])); end
case("RN interpolant") do; Interpolant(RingBuffer([2.0, 1.0]), RingBuffer([4.0, 3.0]))(1.5); end
case("RN state") do; last(integrate((u, t) -> -u, RingBuffer([1.0, 2.0]), (0.0, 1.0); steps = 10)); end
case("RN standardize") do; collect(standardize!(RingBuffer([1.0, 2.0, 3.0]))); end
# RingBuffers and TextTables
case("RT table") do; string(table(rb; header = ("i", "m"))); end
case("RT cell") do; string(addrow!(Table("a"), rb)); end
case("RT report") do; string(section!(Report("r"), "rb", rb)); end
# SortedMaps and Numerics
case("SN values") do; m = SortedMap(2.0 => 4.0, 1.0 => 3.0); (mean(values(m)), Interpolant(keys(m), values(m))(1.25), trapezoid(keys(m), values(m))); end
case("SN pairs") do; mean(kv -> kv.second, SortedMap(2 => 4.0, 1 => 3.0)); end
case("SN trajectory") do; SortedMap([t => u for (t, u) in integrate((u, t) -> -u, 1.0, (0.0, 1.0); steps = 4)]); end
case("SN by") do; mapvalues(median, groupby(iseven, [1, 2, 3, 4, 6])); end
# SortedMaps and TextTables
case("ST table") do; string(table(SortedMap{String,Union{Nothing,Float64}}(["b" => 2.0, "a" => nothing]))); end
case("ST report") do; string(section!(Report("r"), "m", SortedMap("b" => 2.0, "a" => 1.0))); end
case("ST rows") do; string(table([(k = k, v = v) for (k, v) in SortedMap(2 => 'x', 1 => 'y')])); end
# Numerics and TextTables
case("NT fit") do; string(addrow!(Table("fit"), linefit(xs, [1.0, 3.0, 5.0, 7.0]))); end
case("NT path") do; string(table([(t = t, u = u) for (t, u) in integrate((u, t) -> -u, 1.0, (0.0, 1.0); steps = 4)])); end
case("NT fails") do; string(section!(() -> bisect(x -> x * x + 1, 0.0, 1.0), Report("r"), "root")); end
