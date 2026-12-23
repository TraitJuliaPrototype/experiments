# What the library reads from a method's signature: every function on the definition hook's, the expansion hook's, the
# image hook's and the module end's paths that takes a signature or a bound apart, and what a user calls on a method.
# Each entry: a name => a function of the method; its answer is printed, a raise is its text.
const TW = TraitWorld
const BOUND_NAMES = r"(?:Opaque|OpaqueBits)\{\d+\}|Under\d*#*\d*|#\d+"
function decomposed(m::Method)              # the expansion hook's argument: the argument types, the variables, the line
    s = m.sig; vs = Any[]
    while s isa UnionAll; push!(vs, s.var); s = s.body; end
    return Core.svec(Core.svec(s.parameters...), Core.svec(vs...), LineNumberNode(Int(m.line), m.file))
end
function expansion(m::Method)
    code = try Base.uncompressed_ast(m) catch; return "no code" end
    code isa Core.CodeInfo || return "no code"
    r = TW._expand_definition(decomposed(m), code, m.module)
    r === nothing && return "none"
    return [begin
                d = p[1]; T = Tuple{d[1]...}
                for v in reverse(collect(d[2])); T = UnionAll(v, T); end
                T
            end for p in r]
end
entries(m) = (s = TW._positional_sig(m); s === nothing ? Core.svec() : TW._entries_at(Base.unwrap_unionall(s).parameters[1]))
cheap(m) = ((vs, rs) = TW._declared_cheap(m, entries(m)); ([(v.kind, v.sig) for v in vs], [r[2] for r in rs]))
const SCAN = (at = IdDict{Any,Vector{Method}}(), alls = IdDict{Any,Vector{Method}}(), other = Method[])
function scanned(m, S, traits)
    at = IdDict{Any,Vector{Method}}(); alls = IdDict{Any,Vector{Method}}(); other = Method[]
    TW._classify_method!(at, alls, other, m, S, Base.unwrap_unionall(S).name, traits)
    return (collect(keys(at)), collect(keys(alls)), length(other))
end
const ANALYSES = Pair{String,Any}[
    # the definition hook, before and after
    "hook_before" => m -> TW._definition_hook(m, false),
    "hook_after" => m -> TW._definition_hook(m, true),
    "at_box_checked" => TW._at_box_checked,
    "trait_arguments" => TW._trait_arguments,
    "argument_traits" => TW._argument_traits,
    "box_signature" => TW.box_signature,
    "names_set" => m -> TW._names_set(m.sig),
    "mentions_callable" => m -> TW._mentions_callable(m.sig),
    "callable_unbound" => m -> [(v.name, i) for (v, i) in TW._callable_unbound(m)],
    "positional_sig" => TW._positional_sig,
    "declared_cheap" => cheap,
    "signature_not_rule6" => m -> length(TW._signature_not_rule6(m.sig)),
    "check_signature" => m -> (c = TW.check_signature(m); c.sig === nothing ? "unhandled" : c.sig),
    "edit_keys" => m -> TW._edit_keys(m),
    "function_type" => m -> TW._function_type_of(m),
    "reach_key" => m -> TW._reach_lookup_key(TW._function_type_of(m)),
    # ownership: the scope's pirates, strict mode
    "owned_method" => TW.owned_method,
    "sig_owners" => m -> sort!([string(o) for o in TW.sig_owners(m.sig)]),
    "sig_alternatives" => m -> length(TW._sig_alternatives(m.sig)),
    "owner_only" => m -> TW._owner_only_ftype(m.sig),
    "pirate_text" => m -> TW._owner_only_owner(m.sig) === nothing ? TW._classic_pirate_text(m.sig, TW.owner(m.module)) :
                          TW._owner_only_what(m.sig) * TW._owner_only_fix(m.sig, TW.owner(m.module)),
    "names_own_type" => m -> TW._names_own_type(m.sig, TW._package_root(m.module)),
    # the expansion hook
    "expansion" => expansion,
    # the image hook
    "membership_calls" => TW._check_membership_calls,
    "ambiguity_scope" => TW._in_ambiguity_scope,
    "ahead" => m -> [TW._ahead_sig(m, X, Int) for X in (TraitWorld.IntegerLike, TraitWorld.Additive)],
    # display and reflection
    "callform" => m -> TW._callform(m.sig),
    "written_method" => TW._written_method,
    "written_of_form" => TW._written_of_form,
    "bounded_head" => m -> TW.box_signature(m) === nothing ? "" : TW._bounded_head(m),
    "function_of_method" => TW._function_of_method,
    "default_ctor" => TW._default_ctor,
    "machinery" => m -> (f = TW._function_of_method(m); f === nothing ? nothing : TW._machinery(m, f)),
    "declared_by" => m -> (f = TW._function_of_method(m); f === nothing || f isa TypeVar ? nothing : TW._declared_by(m, f)),
    "scan_methods" => m -> (scanned(m, Int, Any[TraitWorld.IntegerLike]), scanned(m, Vector{Float64}, Any[TraitWorld.Indexable])),
    "code_text" => m -> TW._written(Base.unwrap_unionall(m.sig), IOContext(IOBuffer(), :module => m.module)),
]
# an answer as text, with the numbers of generated names and stand-ins taken out; a raise as its first line
function answer(f, m)
    r = try
        x = Base.invokelatest(f, m)
        x isa Exception ? "RETURNED " * string(typeof(x)) : sprint(show, x; context = :module => Main)
    catch e
        "RAISED " * first(split(sprint(showerror, e), '\n'))
    end
    return replace(replace(r, '\t' => ' ', '\n' => ' '), BOUND_NAMES => "·")
end
