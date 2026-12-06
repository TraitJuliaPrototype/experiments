# project: TraitWorld
# Gate for W-190's R0 (traits §5.10; compiler §6.7, §9): after the ports load, every checked call of their
# memberships has a valid check instance (under the owner `:member_check`, its edge the serving instance), and the
# instances are the images' own: none is made again where nothing ended. Runs a child process in the environment of
# TraitTables with TraitCSV (`w159/envs/H/demo`), whose images are written first (a precompile in a child of its own).
proj = joinpath(dirname(@__DIR__), "w159", "envs", "H", "demo")
const CHILD = raw"""
using TraitWorld, TraitTables, TraitCSV
const TW = TraitWorld
TW._sync_image_records!()
w = Base.get_world_counter()
n = 0; missing = 0; nodecl = 0
for recs in TW._CHECKED_LISTS, r in recs
    global n += 1
    TW._declared_result(r) === nothing && (global nodecl += 1; continue)
    TW._valid_check_instance(r.sig, w) === nothing && (global missing += 1)
end
print("RESULT ", n, " ", missing, " ", nodecl, " ", TW._CHECK_MADE_AGAIN[])
"""
jl = Base.julia_cmd()
run(`$jl --startup-file=no --project=$proj -e "using TraitTables, TraitCSV"`)    # the images, written first
out = read(ignorestatus(`$jl --startup-file=no --project=$proj -e $CHILD`), String)
m = match(r"RESULT (\d+) (\d+) (\d+) (\d+)", out)
@assert m !== nothing "the child ran: $out"
n, miss, nodecl, again = parse.(Int, m.captures)
@assert n >= 40 "the ports' checked calls are recorded ($n)"
@assert nodecl == 0 "every record has its declared result: $nodecl without"
@assert miss == 0 "every record has a valid check instance: $miss of $n without"
@assert again == 0 "the check instances are the images' own: $again made again at the load"
println("n72_check_instances: OK ($n checked calls)")
