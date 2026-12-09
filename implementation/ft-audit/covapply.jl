# Item 4 of the audit after the fact: the methods of an audit's table (logs/audit-<label>.tsv) whose body no line of the
# package's tests ran (logs/cov-<label>.info, cov.sh). Appends its line to logs/audit-<label>.txt.
#     julia covapply.jl logs/audit-<label>.tsv logs/cov-<pkg>.info
tsv, info = ARGS[1], ARGS[2]
cov = Dict{String,Dict{Int,Int}}()
cur = nothing
for l in eachline(info)
    if startswith(l, "SF:")
        global cur = get!(Dict{Int,Int}, cov, (p = l[4:end]; try realpath(p) catch; p end))
    elseif startswith(l, "DA:") && cur !== nothing
        a, b = split(l[4:end], ",")[1:2]
        cur[parse(Int, a)] = get(cur, parse(Int, a), 0) + parse(Int, b)
    end
end
rows = [split(l, '\t') for l in eachline(tsv)]
h = Dict(n => i for (i, n) in enumerate(rows[1])); rows = rows[2:end]
filter!(r -> r[h["surface"]] != "default", rows)
starts = Dict{String,Vector{Int}}()
for r in rows; push!(get!(Vector{Int}, starts, r[h["path"]]), parse(Int, r[h["line"]])); end
foreach(sort!, values(starts))
function ran(r)
    f = r[h["path"]]; ln = parse(Int, r[h["line"]])
    c = get(cov, f, nothing); c === nothing && return false
    ls = starts[f]; k = findfirst(>(ln), ls); hi = k === nothing ? typemax(Int) : ls[k] - 1
    any(((l, n),) -> ln <= l <= hi && n > 0, c)
end
rs = [ran(r) for r in rows]
surf = [r[h["surface"]] in ("public", "foreign") for r in rows]
nno = count(!, rs); nsno = count(i -> surf[i] && !rs[i], eachindex(rs))
pct(a, n) = n == 0 ? "-" : string(round(100a / n; digits = 1), " %")
line = string("4. methods the package's tests never ran (no line of the method's body ran; ", basename(info), "): ", nno, " of ", length(rs),
              " (", pct(nno, length(rs)), "); of the surface ", nsno, " of ", count(surf), " (", pct(nsno, count(surf)), ")")
println(line)
never = [r[h["method"]] for (i, r) in enumerate(rows) if !rs[i] && surf[i]]
txt = replace(tsv, r"\.tsv$" => ".txt")
open(txt, "a") do io
    println(io, line)
    isempty(never) || println(io, "   surface methods never run: ", join(never[1:min(end, 25)], "; "), length(never) > 25 ? "; …" : "")
end
