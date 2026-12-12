# Gate (W-192 FT-4; traits §14.1, "the check leaves nothing in the world"; T-175): a package in
# `@enforce_fully_typed @trait_module` runs its package check at its module's end, inside its own precompile, and its
# image holds no stand-in type, no method of one and no code instance at one.
# - the package precompiles (the check makes its stand-ins with no binding, and assumes the members at its places as
#   its input, not as methods: an evaluation into the library's module would fail while another package precompiles);
# - loaded from its image: no specialization of its methods, no root of its methods, no method of any function whose
#   signature holds a stand-in; no instance at a stand-in of any method (Base's too) comes with the load; every code instance of its methods' specializations is Julia's own (`owner` nothing), not
#   the check's; the library's `StandIns` module has no binding the check made;
# - the control: in this session, the same check run by hand leaves its stand-in types unbound and its code dropped.
# project: TraitWorld
#     julia --project=<TraitWorld tree> n85_check_leaves_nothing.jl
using Test, TraitWorld
const TW = TraitWorld

dir = mktempdir()
depot = mktempdir()
pushfirst!(DEPOT_PATH, depot)
mkpath(joinpath(dir, "LeavesP", "src"))
write(joinpath(dir, "LeavesP", "src", "LeavesP.jl"), """
module LeavesP
using TraitWorld
@enforce_fully_typed @trait_module
export Col, clen, cget, cput!, copy1!, swap!, Tab, ncells, bump
@trait Col{T} begin
    T = eltype(Self)
    clen(c::Col)::Int
    cget(c::Col{T}, i::Int)::T
    cput!(c::Col{T}, x::T)::Nothing
end
@implement Col{T} Vector{T} where {T} begin
    clen(c) = length(c)
    cget(c, i) = c[i]
    cput!(c, x) = (push!(c, x); nothing)
end
function copy1!(c::Col{T})::Nothing where {T}; cput!(c, cget(c, 1)); end
function swap!(v::Vector{T}, i::Int, j::Int)::Vector{T} where {T}
    v[i], v[j] = v[j], v[i]
    return v
end
struct Tab
    cols::Vector{Col}
    n::Int
end
function ncells(t::Tab)::Int
    k = 0
    for c in t.cols
        k += clen(c)
    end
    return k
end
bump(x::Int)::Int = x + 1
# the program's own use while the package precompiles, so that its image holds Julia's code too
precompile(bump, (Int,))
end
""")
pushfirst!(LOAD_PATH, dir)
names_before = Set(names(TW.StandIns; all = true))
holds0(T) = ccall(:jl_has_standin_type, Cint, (Any, Cint), T, 0) != 0
# every instance at a stand-in in the session, of any method (Base's too), before the load
function at_standins()
    n = 0
    Base.visit(Core.methodtable) do m
        m isa Method || return
        for mi in Base.specializations(m)
            holds0(mi.specTypes) && (n += 1)
        end
    end
    return n
end
n_before = at_standins()
t = @elapsed @eval using LeavesP
println("LeavesP precompiled and loaded in ", round(t; digits = 1), " s; from its image: ", Base.isprecompiled(Base.PkgId(LeavesP)))
@test Base.isprecompiled(Base.PkgId(LeavesP))

holds(T) = ccall(:jl_has_standin_type, Cint, (Any, Cint), T, 0) != 0
ms = Method[]
Base.visit(Core.methodtable) do m
    m isa Method && m.module === LeavesP && push!(ms, m)
end
@test !isempty(ms)
bad = String[]
nspec = 0; nci = 0
for m in ms
    holds(m.sig) && push!(bad, "method $(m.sig)")
    if isdefined(m, :roots) && m.roots !== nothing
        for r in m.roots
            r isa Type && holds(r) && push!(bad, "root $(r) of $(m.name)")
        end
    end
    for mi in Base.specializations(m)
        global nspec += 1
        holds(mi.specTypes) && push!(bad, "specialization $(mi.specTypes)")
        if isdefined(mi, :cache)
            ci = mi.cache
            while true
                global nci += 1
                ci.owner === nothing || push!(bad, "code instance of $(mi.specTypes) owned by $(typeof(ci.owner))")
                isdefined(ci, :next) || break
                ci = ci.next
            end
        end
    end
end
# a stand-in type anywhere in the methods of every function: only the library's own, `Opaque` and `OpaqueBits`
nmeth = 0
Base.visit(Core.methodtable) do m
    m isa Method || return
    global nmeth += 1
    holds(m.sig) && !(m.module === TW) && push!(bad, "method of $(m.name) at $(m.sig)")
end
# the instances at a stand-in the load brought, of any method: the check's own code compiled while the package
# precompiled is not recorded for its image
n_after = at_standins()
n_after == n_before || push!(bad, "the load brought $(n_after - n_before) instances at a stand-in")
new_names = setdiff(Set(names(TW.StandIns; all = true)), names_before)
isempty(new_names) || push!(bad, "StandIns bindings $(collect(new_names))")
println("LeavesP: ", length(ms), " methods, ", nspec, " specializations, ", nci, " code instances; ", nmeth,
        " methods in the session; findings: ", isempty(bad) ? "none" : join(bad, "; "))
@test isempty(bad)

# the control: the same check run by hand in this session leaves its fresh stand-ins unbound and drops its code
r = check_fully_typed(LeavesP; own = true)
@test isfullytyped(r)
S = TW.opaque_under(Real, 999_001)
@test S !== nothing && !isdefined(TW.StandIns, nameof(S)) && supertype(S) === Real && ismutabletype(S)
left = 0
for m in ms, mi in Base.specializations(m)
    isdefined(mi, :cache) || continue
    ci = mi.cache
    while true
        ci.owner isa Base.Compiler.ClosedCheck && (global left += 1)
        isdefined(ci, :next) || break
        ci = ci.next
    end
end
println("after a check by hand: code instances of the check left in the caches: ", left)
@test left == 0

# The image itself (the review of FT-S3, §6; T-194): restored from its file with `completeinfo` in a process of its own, its
# external code instances counted: none at a stand-in, and none of the check's own machinery (compiled into the library's
# image, and the module end's checks run outside the package's image)
let ji = first(Base.find_all_in_cache_path(Base.PkgId(LeavesP))), so = Base.ocachefile_from_cachefile(ji)
    child = raw"""
    ji, so = ARGS
    io = open(ji); Base.isvalid_cache_header(io); _, _, deps, _ = Base.parse_cache_header(io, ji); close(io)
    depmods = Any[Base.require(k) for (k, _) in deps]
    sv = ccall(:jl_restore_package_image_from_file, Any, (Cstring, Any, Cint, Cstring, Cint), so, depmods, 1, "LeavesP", 0)
    sv isa Exception && (println("RESTORE FAILED ", sv); exit(1))
    cis = sv[5]
    st = 0; mach = String[]
    MACH = (:check_signature, :MethodCheck, :SurfaceFault, :_build_base, :_check_methods, :_walk_tests, :_walk_instance,
            :_package_check_at_end, :check_fully_typed, :_walk_and_narrow!, :_boundary!, :_module_end_hook)
    for ci in cis
        ci isa Core.CodeInstance || continue
        mi = Base.Compiler.get_ci_mi(ci)
        ccall(:jl_has_standin_type, Cint, (Any, Cint), mi.specTypes, 0) != 0 && (st += 1)
        m = mi.def
        m isa Method && nameof(Base.moduleroot(m.module)) === :TraitWorld && m.name in MACH && push!(mach, string(m.name))
    end
    println("IMAGE ", length(cis), " ", st, " ", join(unique(mach), ","))
    """
    out = read(addenv(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) -e $child $ji $so`,
                      "JULIA_DEPOT_PATH" => join(DEPOT_PATH, ":")), String)
    m = match(r"IMAGE (\d+) (\d+) (.*)", out)
    @test m !== nothing
    if m !== nothing
        println("LeavesP's image: ", m.captures[1], " external code instances; at a stand-in: ", m.captures[2],
                "; of the check's machinery: ", isempty(m.captures[3]) ? "none" : m.captures[3])
        @test m.captures[2] == "0"
        @test isempty(m.captures[3])
    else
        println(first(out, 2000))
    end
end
println("n85_check_leaves_nothing: OK")
