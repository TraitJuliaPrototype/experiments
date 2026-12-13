# statediff: compare two dumps (the walk in full, the cut): methods whose fast path METHOD_SIG_LATEST_ONLY (bit 2) the
# cut leaves set where the full walk clears it, and interference entries the cut leaves out (both: state that can
# change a lookup, ml_matches_visitor and verify_call); and the reverse (the cut more conservative).
#   julia compare.jl <full> <cut> [list]
function load(f)
    d = Dict{String,Tuple{Int,Set{String}}}()
    for l in eachline(f)
        k, s, i = split(l, '\t'; limit = 3)
        d[k] = (parse(Int, s), Set(filter(!isempty, split(i, " | "))))
    end
    d
end
function main(a, b, show)
stale = String[]; nmiss = 0; missm = String[]; ncons = 0; nconsi = 0
for (k, (sa, ia)) in a
    haskey(b, k) || continue
    sb, ib = b[k]
    (sb & 2 != 0 && sa & 2 == 0) && push!(stale, k)
    (sb & 2 == 0 && sa & 2 != 0) && (ncons += 1)
    d = setdiff(ia, ib); isempty(d) || (nmiss += length(d); push!(missm, k))
    nconsi += length(setdiff(ib, ia))
end
println("methods ", length(a), "; fast path left set by the cut: ", length(stale), "; interference entries left out: ",
        nmiss, " (in ", length(missm), " methods); the cut more conservative: ", ncons, " bits, ", nconsi, " entries")
show && (foreach(k -> println("  stale fast path: ", k), sort(stale)); foreach(k -> println("  missing entries: ", k), sort(missm)))
end
main(load(ARGS[1]), load(ARGS[2]), length(ARGS) > 2)
