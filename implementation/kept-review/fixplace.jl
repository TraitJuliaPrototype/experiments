# Finding 955's cause, shown by a rule that lacks: a value forgotten at a type's field is counted before the optimiser takes the object apart
let src = read(joinpath(dirname(ENV["RV_DRIVER"]), "..", "..", "Compiler", "src", "ssair", "passes.jl"), String)
    m = match(r"\nfunction sroa_pass!\(ir::IRCode.*?\nend\n"s, src)
    Core.eval(Core.Compiler, Meta.parse(replace(m.match, "function sroa_pass!(" => "function rv_sroa_pass!("; count = 1)))
end
Core.eval(Core.Compiler, quote
    function rv_places!(ir::IRCode)
        for i in 1:length(ir.stmts)
            stmt = ir[SSAValue(i)][:stmt]
            if isexpr(stmt, :new)
                T = widenconst(argextype(SSAValue(i), ir))
                (T isa DataType && isconcretetype(T)) || continue
                for k in 2:length(stmt.args)
                    k - 1 <= fieldcount(T) || break
                    isconcretetype(fieldtype(T, k - 1)) || rv_forgets!(widenconst(argextype(stmt.args[k], ir)), closed_field_site(T, k - 1))
                end
            elseif isexpr(stmt, :call) && length(stmt.args) >= 4 && singleton_type(argextype(stmt.args[1], ir)) === setfield!
                T = widenconst(argextype(stmt.args[2], ir)); nm = argextype(stmt.args[3], ir)
                (T isa DataType && isconcretetype(T) && nm isa Const && nm.val isa Symbol) || continue
                k = fieldindex(T, nm.val, false)
                k == 0 || isconcretetype(fieldtype(T, k)) || rv_forgets!(widenconst(argextype(stmt.args[4], ir)), closed_field_site(T, k))
            end
        end
    end
    rv_forgets!(@nospecialize(S), @nospecialize(site)) = S isa Union ? (rv_forgets!(S.a, site); rv_forgets!(S.b, site)) : (S isa DataType && isconcretetype(S) && note_used_type!(S, site); nothing)
    function sroa_pass!(ir::IRCode, inlining::Union{Nothing,InliningState} = nothing)
        inlining !== nothing && closed_build(inlining.interp) && rv_places!(ir)
        return rv_sroa_pass!(ir, inlining)
    end
end)
unsafe_store!(cglobal(:jl_require_world, UInt), Base.get_world_counter())
unsafe_store!(cglobal(:jl_typeinf_world, UInt), Base.get_world_counter())
