# Gate (traits §5.10; compiler §10.4, C-197; open issue 348): below a Union, the match uses no membership where the
# call's type falls under a member of the Union that holds no set, a type variable of the signature read at the match's
# static parameters, free ones at their bounds; a match through a Union of sets rests on any one member of the Union that
# holds with no failed membership. `../w336b/prog/cases.jl`, each way in a fresh process; each returns as on `next`, at the
# first call, again and by dispatch:
#   - `uv2(x::Union{AbstractVector{T}, Grow}, y::Grow) where T` at `(VG{Int}(), GW(n))`: `3` (VG fails `Grow`; the match
#     goes through `AbstractVector{Int}`); the same with no type variable: `3`; `uv3` with `T` bound by `y`, at
#     `(VG{Int}(), [1])`: `2`; `pv2(x::Union{AbstractVector{T}, PGrow{T}}) where T` at a member that fails `PGrow{Float64}`: `1`;
#   - `un(x::Union{Grow, Named})` at `FW`, which fails `Grow` and passes `Named`: `1`, inferred and dynamic; a vector of it: `2`;
#   - the controls: `GW` through every way (`good`); and where the match needs the failed membership, the member's
#     `ImplementError`: `uv3` at `(VG{Int}(), [1.0])` (T = Float64), `un` at `BW`, which fails both sets.
#     julia --project=<TraitWorld> n140_member_union_session.jl
# project: TraitWorld
const IMPL = normpath(joinpath(@__DIR__, ".."))
const PROG = joinpath(IMPL, "w336b", "prog", "cases.jl")
const PROJ = dirname(Base.active_project())
fails = String[]
function line(w)
    out = read(ignorestatus(pipeline(`$(Base.julia_cmd()) --startup-file=no --project=$PROJ $PROG $w`; stderr = stdout)), String)
    l = findfirst(l -> startswith(l, "cases: $w: "), split(out, '\n'))
    return l === nothing ? "no line: " * first(replace(out, '\n' => ' '), 200) : String(split(out, '\n')[l])
end
for (w, v) in (("c197", "3"), ("c197ctl", "3"), ("uvboundok", "2"), ("uvlocal", "1"), ("twosets", "1"), ("twosetsnest", "2"))
    l = line(w)
    println(first(l, 300))
    occursin("(3) $v; again $v; dynamic $v;", l) || push!(fails, "$w did not return $v: $(first(l, 160))")
end
let l = line("twosetsdyn")
    println(first(l, 300))
    occursin("dynamic 1; again 1; inferred 1;", l) || push!(fails, "twosetsdyn did not return 1: $(first(l, 160))")
end
let l = line("uvlocaldyn")
    println(first(l, 300))
    occursin("dynamic 1;", l) || push!(fails, "uvlocaldyn did not return 1")
end
let l = line("good")
    println(first(l, 300))
    occursin("good: tv 2; nspg 2; nsp dynamic 2; va 2; box true; un 1; unv 2;", l) || push!(fails, "good: $(first(l, 160))")
end
for (w, m) in (("uvbound", "VG{Int64} cannot be a member of Grow"), ("twosetsfail", "BW{Int64} cannot be a member of"))
    l = line(w)
    println(first(l, 300))
    length(collect(eachmatch(Regex("raised ImplementError: " * replace(m, "{" => "\\{", "}" => "\\}")), l))) == 3 ||
        push!(fails, "$w did not raise the member's ImplementError three times: $(first(l, 160))")
end
isempty(fails) || error("n140_member_union_session: " * join(fails, "; "))
println("n140_member_union_session: OK")
