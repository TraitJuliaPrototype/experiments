"The program's own code: the readings of three weather stations, checked, summed up and printed. The five packages meet only here."
module Lab

using TraitWorld
@warn_not_fully_typed @trait_module

using Uncertain, RingBuffers, SortedMaps, Numerics, TextTables

export report, Station, Dual, TEXT

# F: no line. Where Julia first infers `iterate` at this type while it types `rolling(weightedmean, …)`, the type's check as a `Reiterable` reads
# `Any` and refuses it (finding 660); inferred here first, it passes
iterate(RingBuffer{Measurement{Float64}}(1))

# the program's own key: a station, ordered by its altitude
struct Station
    name::String
    altitude::Int
end
Base.isless(a::Station, b::Station) = isless((a.altitude, a.name), (b.altitude, b.name))
Base.show(io::IO, s::Station) = print(io, s.name, " (", s.altitude, " m)")

# the program's own number: a value with its derivative by one parameter
struct Dual <: Real
    val::Float64
    der::Float64
end
Dual(x::Float64) = Dual(x, 0.0)
Dual(x::Int) = Dual(Float64(x), 0.0)
Base.promote_rule(::Type{Dual}, ::Type{Float64}) = Dual
Base.promote_rule(::Type{Dual}, ::Type{Int}) = Dual
Base.:+(a::Dual, b::Dual) = Dual(a.val + b.val, a.der + b.der)
Base.:-(a::Dual, b::Dual) = Dual(a.val - b.val, a.der - b.der)
Base.:-(a::Dual) = Dual(-a.val, -a.der)
Base.:*(a::Dual, b::Dual) = Dual(a.val * b.val, a.der * b.val + a.val * b.der)
Base.:/(a::Dual, b::Dual) = Dual(a.val / b.val, (a.der - a.val / b.val * b.der) / b.val)
Base.:<(a::Dual, b::Dual) = a.val < b.val
Base.:<=(a::Dual, b::Dual) = a.val <= b.val
Base.isless(a::Dual, b::Dual) = isless(a.val, b.val)
Base.zero(::Type{Dual}) = Dual(0.0)
Base.one(::Type{Dual}) = Dual(1.0)
Base.isequal(a::Dual, b::Dual) = isequal(a.val, b.val)
Base.:(==)(a::Dual, b::Dual) = a.val == b.val
Base.hash(a::Dual, h::UInt) = hash(a.val, h)
Base.abs(a::Dual) = a.val < 0 ? -a : a
Base.isnan(a::Dual) = isnan(a.val)
Base.eps(a::Dual) = Dual(eps(a.val))
Base.typemax(::Type{Dual}) = Dual(Inf)
Base.sqrt(a::Dual) = (r = sqrt(a.val); Dual(r, a.der / 2r))
Base.show(io::IO, x::Dual) = print(io, round(x.val; digits = 4), " (d/dk ", round(x.der; digits = 4), ")")

@implement FloatLike Dual

struct Reading
    station::Station
    hour::Float64
    temperature::Measurement{Float64}
end

const STATIONS = Dict("Potsdam" => Station("Potsdam", 81), "Brocken" => Station("Brocken", 1141), "Zugspitze" => Station("Zugspitze", 2962))

function readline(line)
    cells = split(line, ';')
    length(cells) == 3 || throw(ArgumentError("3 cells expected in $(repr(line))"))
    name = strip(cells[1])
    haskey(STATIONS, name) || throw(KeyError(name))
    return Reading(STATIONS[name], parse(Float64, cells[2]), parse(Measurement, cells[3]))
end
"The readings of `text`, a line each, and what is wrong with the others."
function readall(text)
    readings = Reading[]
    faults = SortedMap{Int,String}()
    for (i, line) in enumerate(eachline(IOBuffer(text)))
        isempty(line) && continue
        try
            push!(readings, readline(line))
        catch e
            faults[i] = sprint(showerror, e)
        end
    end
    return readings, faults
end

"A station's day in numbers."
function summarize(readings)
    ts = map(r -> r.temperature, readings)
    hours = map(r -> r.hour, readings)
    fit = linefit(hours, ts)
    itp = Interpolant(hours, ts)
    return (; best = weightedmean(ts), spread = std(ts), middle = median(ts), slope = fit.slope, noon = itp(12.0), warm = count(>(0), ts))
end

"The temperature of a sensor that cools to that of the air, and its derivative by the rate `k`."
function cooling(k, from, air)
    rate = Dual(k, 1.0)
    path = integrate((u, t) -> -rate * (u - air), Dual(from), (0.0, 10.0); steps = 200, saveat = 40)
    return SortedMap([t => u for (t, u) in path])
end

function report(text)
    readings, faults = readall(text)
    by_station = groupby(r -> r.station, readings)
    days = mapvalues(summarize, by_station)

    overview = Table("station", "best", "spread", "median", "slope", "at noon", "above 0"; title = "The day by station")
    for (station, day) in days
        addrow!(overview, station, day...)
    end
    warmest = last(sort(collect(mapvalues(d -> d.best, days)); by = kv -> kv.second))

    recent = RingBuffer(map(r -> r.temperature, readings); capacity = 5)
    smooth = rolling(weightedmean, [r.temperature for r in by_station[STATIONS["Potsdam"]]], 3)
    chart = Table("window", "mean", "bar")
    for (i, m) in enumerate(smooth)
        addrow!(chart, i, m, bar(value(m), 10))
    end

    out = Report("Weather, $(length(readings)) readings")
    section!(out, "overview", overview)
    section!(out, "warmest", warmest)
    section!(out, "the last readings", recent)
    section!(out, "their mean", mean(recent))
    section!(out, "smoothed", chart)
    section!(out, "readings by hour", table(countmap(map(r -> r.hour, readings)); header = ("hour", "readings"), align = :right))
    section!(out, "cooling", cooling(0.3, 20.0, 5.0))
    section!(out, "at midnight", string(days[STATIONS["Brocken"]].best))
    section!(out, "outside") do
        Interpolant([0.0, 6.0], [1.0 ± 0.1, 2.0 ± 0.1])(12.0)
    end
    section!(out, "faults", faults)
    return string(out)
end

"A day of readings, three of them faulty."
const TEXT = """
Potsdam;0;3.1 ± 0.2
Potsdam;6;2.4 ± 0.2
Potsdam;12;8.9 ± 0.3
Potsdam;18;6.0 ± 0.2
Brocken;0;-1.9 ± 0.4
Brocken;6;-2.6 ± 0.4
Brocken;12;1.2 ± 0.5
Brocken;18;-0.3 ± 0.4
Zugspitze;0;-9.8 ± 0.5
Zugspitze;six;-10.4 ± 0.5
Zugspitze;12;-6.1 ± 0.6
Zugspitze;18
Zugspitze;18;-7.7 ± 0.5
Feldberg;0;1.0 ± 0.1
"""

# compiled into the package's image
if ccall(:jl_generating_output, Cint, ()) == 1
    report(TEXT)
end

end
