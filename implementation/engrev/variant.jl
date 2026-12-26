# `VARIANT=noread`: the engine without its reading of Julia's code at open values (`read_call` answers with its fallback where the
# function is Julia's), replaced in this process only. What it still passes needs none of that code.
if get(ENV, "VARIANT", "") == "noread"
    let s = read(pkgdir(TraitWorld, "src", "bounds.jl"), String), i = first(findfirst("function read_call(clean", s)), j = last(findnext("\nend\n", s, i))
        Core.eval(TraitWorld.Bounds, Meta.parse(replace(s[i:j], "function read_call(clean" => "function read_call_0(clean")))
        Core.eval(TraitWorld.Bounds, :(function read_call(clean, interp::BoundsInterp, st::State, sv, @nospecialize(kft), ms, reader, fallback; raises::Bool = false)
            fm = fn_module(kft)
            return fm === nothing || is_julias(fm) ? fallback("") : read_call_0(clean, interp, st, sv, kft, ms, reader, fallback; raises)
        end))
    end
end
