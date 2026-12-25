# patch.jl: -L <this> on a built julia: the stage's inference from the sources of wt/rec-julia, evaluated into this session's compiler and set as the
# runtime's: a trial before a build. The package images and the system image keep what the build inferred.
let CC = Base.Compiler, src = get(ENV, "SRC", "/p/projects/coen/julia-trait-bound/wt/rec-julia/Compiler/src")
    s = read(joinpath(src, "abstractinterpretation.jl"), String)
    fun(n) = (i = first(findfirst("\nfunction $n(", s)); s[i:first(findnext("\nend\n", s, i))+3])
    i = first(something(findfirst("# The signature at which the call `sig` is inferred", s), findfirst("# In code by facts and in a closed build, a call is taken for", s))); j = first(findfirst("# This function is used for computing alternate limit", s))
    r = s[i:prevind(s, j)]
    haskey(ENV, "PASS") && (r = replace(r, "const MAX_FRAMES_PASSED_OVER = 3" => "const MAX_FRAMES_PASSED_OVER = " * ENV["PASS"]))     # another bound
    Core.eval(CC, Meta.parseall(r))
    f = fun("abstract_call_method")
    # LIMITS=<file>: each call the inference limited is written there: the method, the caller, the call, the frame it is taken for a recursion of
    if haskey(ENV, "LIMITS")
        Core.eval(CC, :(const LIMITS = Any[]))
        f = replace(f, "        if newsig !== sig\n" => "        if newsig !== sig\n            note_limit(interp, method, sig, newsig, topmost, sv, washardlimit)\n")
        # and each call the rule lets pass that Julia would have limited: with the number of its method's frames on the stack passed over
        f = replace(f, "passed += 1\n" => "passed += 1; push!(apart, sv′)\n",
                       "    washardlimit = hardlimit\n" => "    washardlimit = hardlimit\n    topmost === nothing && !edgecycle && !isempty(apart) && note_apart(interp, method, sig, apart, sv, hardlimit)\n", "edgelimited = false\n    topmost = nothing\n" => "edgelimited = false\n    topmost = nothing; apart = Any[]\n")
        Core.eval(CC, :(note_apart(interp, method, sig, apart, sv, hard) = begin
            n = 0; for top in apart
                c = method === frame_instance(sv).def ? frame_instance(sv).specTypes : !hard && isa(top, InferenceState) ? frame_instance(top).specTypes : method.sig
                n += limit_type_size(sig, c, hard ? c : frame_instance(sv).specTypes, InferenceParams(interp).tuple_complexity_limit_depth, length(unwrap_unionall(method.sig).parameters) + 1) !== sig
            end
            n > 0 && push!(LIMITS, svec(closed_build(interp) ? :apart_closed : :apart_facts, n, method, sig, sig, frame_instance(apart[1]), frame_instance(sv))); nothing end))
        Core.eval(CC, :(note_limit(interp, method, sig, newsig, top, sv, hard) =
            (push!(LIMITS, svec(closed_build(interp) ? :closed : recursion_by_definitions(interp, top, sv) ? :facts : :plain, hard ? :hard : :soft, method, sig, newsig, frame_instance(top), frame_instance(sv))); nothing)))
        atexit(() -> open(ENV["LIMITS"], "a") do io
            for l in CC.LIMITS; println(io, "LIMIT\t", join([l[1], l[2], string(l[3].module, ".", l[3].name), l[4], l[5], l[6].specTypes, l[7].specTypes], '\t')); end
        end)
    end
    Core.eval(CC, Meta.parse(f))
end
ccall(:jl_set_typeinf_func, Cvoid, (Any,), Base.Compiler.typeinf_ext_toplevel)     # (a statement of its own: the world it takes)
