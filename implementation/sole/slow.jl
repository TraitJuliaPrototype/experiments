# which asked calls cost most in a first check, and what the asking costs in all. julia slow.jl <module>
using TraitWorld, TraitTables, TraitCSV, TraitMakie, TraitDifferentialEquations
const B = TraitWorld.Bounds; const N = Symbol(ARGS[1])
const M = N === :TableCore ? TraitTables.TableCore : N === :CSVCore ? TraitCSV.CSVCore : N === :PlotCore ? TraitMakie.PlotCore : only(m for m in Base.loaded_modules_array() if nameof(m) === N)
const T = Any[]; const S = Ref(0.0)
sub(f, k) = (t = time(); r = f(); push!(T, (time() - t, k)); r)
const w0 = Base.get_world_counter()
@eval B function answer!(A::Asking, @nospecialize(sig)); haskey(A.C.ahead, sig) && return A.C.ahead[sig]; $sub(() -> Base.invoke_in_world($w0, answer!, A, sig), sig); end
@eval B function settle_builds!(A::Asking, st::State, v::BoundsVerdict); t = time(); r = Base.invoke_in_world(Base.get_world_counter(), settle0!, A, st, v); $S[] += time() - t; r; end
@eval B settle0!(A, st, v) = Base.invoke_in_world($w0, settle_builds!, A, st, v)
t = @timed Base.invokelatest(check_bounds, M)
println("== $N first check $(round(t.time; digits = 2)) s, settling $(round(S[]; digits = 2))")
S[] = 0; B.reset!(); empty!(B.JRT); t = @timed Base.invokelatest(check_bounds, M)
println("== $N second $(round(t.time; digits = 2)) s, settling $(round(S[]; digits = 2))")
