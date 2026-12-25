# where `using` of the session's packages spends its time: each package's load, what is compiled, and the process's own CPU time against the clock. using.jl [read]: the images' bytes are read once before
cpu() = (b = zeros(Int64, 18); ccall(:getrusage, Cint, (Cint, Ptr{Int64}), 0, b); b[1] + b[3] + (b[2] + b[4]) / 1e6)
const LIST = joinpath(ENV["TMPDIR"], "using-files.txt")
if "read" in ARGS                                   # (the files brought into the node's memory first)
    t = time(); println("READ\t", sum(length ∘ read, readlines(LIST)) ÷ 2^20, " MB\t", round(time() - t, digits = 3), " s")
end
Base.cumulative_compile_timing(true); c0 = Base.cumulative_compile_time_ns()[1]; t0 = time(); u0 = cpu()
Base.TIMING_IMPORTS[] += 1
using TraitWorld, TraitCSV, TraitTables, TraitMakie, TraitDifferentialEquations, Statistics
Base.TIMING_IMPORTS[] -= 1
println("USING\t", round(time() - t0, digits = 3), " s, CPU ", round(cpu() - u0, digits = 3), " s, compiling ", round((Base.cumulative_compile_time_ns()[1] - c0) / 1e9, digits = 3), " s")
fs = String[]; for o in values(Base.pkgorigins); o.cachepath === nothing && continue; push!(fs, o.cachepath); so = splitext(o.cachepath)[1] * ".so"; isfile(so) && push!(fs, so); end
"read" in ARGS || write(LIST, join(fs, "\n"))
println("FILES\t", length(fs), ", ", sum(filesize, fs) ÷ 2^20, " MB")
