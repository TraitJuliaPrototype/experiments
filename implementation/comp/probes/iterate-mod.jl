# what in a fully typed module of the session widens Julia's inferred `iterate` at a RingBuffer of measurements
using TraitWorld, RingBuffers, Uncertain, Numerics, SortedMaps, TextTables
q(s) = println(s, "\t", Base.return_types(iterate, Tuple{RingBuffer{Measurement{Float64}}}))
v = ARGS[1]
head = v in ("plainmod", "rollplain") ? "" : "@warn_not_fully_typed @trait_module"
body = Dict("plainmod" => "f(xs::Vector{Measurement{Float64}}) = mean(RingBuffer(xs; capacity = 5))",
  "empty" => "", "mean" => "f(xs::Vector{Measurement{Float64}}) = mean(RingBuffer(xs; capacity = 5))",
  "ring" => "f(xs::Vector{Measurement{Float64}}) = RingBuffer(xs; capacity = 5)",
  "loop" => "f(xs::RingBuffer{Measurement{Float64}}) = (for x in xs; x; end; 1)",
  "wm" => "f(xs::RingBuffer{Measurement{Float64}}) = weightedmean(xs)",
  "roll" => "f(xs::Vector{Measurement{Float64}}) = rolling(weightedmean, xs, 3)",
  "rollclosure" => "f(xs::Vector{Measurement{Float64}}) = rolling(w -> weightedmean(w), xs, 3)",
  "rollwarm" => "iterate(RingBuffer{Measurement{Float64}}(1))\nf(xs::Vector{Measurement{Float64}}) = rolling(weightedmean, xs, 3)",
  "rollplain" => "f(xs::Vector{Measurement{Float64}}) = rolling(weightedmean, xs, 3)",
  "section" => "f(r::Report, xs::RingBuffer{Measurement{Float64}}) = section!(r, \"a\", xs)",
  "sectionmean" => "f(r::Report, xs::RingBuffer{Measurement{Float64}}) = section!(r, \"a\", mean(xs))")[v]
include_string(Main, "module Q\nusing TraitWorld, RingBuffers, Uncertain, Numerics, SortedMaps, TextTables\n$head\nexport f\n$body\nend")
q(v)

try println("  run\t", Base.invokelatest(Main.Q.f, [1.0 ± 0.1, 2.0 ± 0.1, 3.0 ± 0.1])) catch e; println("  run\t", first(sprint(showerror, e), 160)) end
