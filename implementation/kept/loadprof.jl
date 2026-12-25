# loadprof.jl: where the load of the library spends its time (C frames too), by the functions named
using Profile
Profile.init(n = 10^7, delay = 0.0002); Profile.clear()
t = time_ns(); @profile Base.require(Main, :TraitWorld); println("load: ", (time_ns() - t) / 1e6, " ms")
data, lidict = Profile.retrieve()
names = ["insert_backedges", "scan_new_code!", "scan_new_methods!", "verify_call", "store_backedges", "verify_invokesig", "scan_new_method!", "jl_restore_incremental", "jl_restore_system_image_from_stream_", "jl_restore_system_image_from_stream", "jl_specializations_get_linfo", "jl_specializations_get_or_insert", "jl_lookup_cache_type", "jl_cache_type_", "jl_add_methods", "jl_activate_methods", "jl_update_all_fptrs", "jl_read_reloclist", "jl_promote_ci_to_current", "run_module_init", "jl_init_restored_module", "gc_sweep_page", "_jl_gc_collect","ijl_gc_collect", "isvalid_file_crc", "dlopen", "jl_validate_binding_partition","jl_method_table_activate"]
counts = Dict(n => 0 for n in names); total = 0
seen = Set{String}()
for ip in data
    if ip == 0; isempty(seen) || (global total += 1; for n in seen; haskey(counts, n) && (counts[n] += 1); end); empty!(seen); continue; end
    for f in get(lidict, ip, ()); push!(seen, replace(string(f.func), r"^ijl_" => "jl_")); end
end
println("samples ", total)
for (n, c) in sort(collect(counts); by = x -> -x[2]); c > 0 && println("  ", rpad(n, 44), c); end
