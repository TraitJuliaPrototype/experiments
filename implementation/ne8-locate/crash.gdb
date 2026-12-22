set pagination off
set confirm off
handle SIGSEGV nostop noprint pass
handle SIGUSR1 SIGUSR2 SIGPROF nostop noprint pass
set breakpoint pending on
break sigdie_handler
break jl_critical_error
run
bt 8
frame function speccache_hash
info locals
info args
frame function smallintset_rehash
info locals
info args
print *a
print *(long*)data
print ((long*)data)[0]
frame function jl_specializations_get_linfo_
info locals
print jl_(m)
print jl_(type)
print jl_svec_len(m->specializations)
quit
