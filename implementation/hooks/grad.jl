# julia grad.jl <tool> <form>...: the gradient of each form's loss in k by one tool, beside central differences of the
# plain twin. Tools: fwd (ForwardDiff), enzrev, enzfwd (Enzyme), moon (Mooncake). One RESULT line per form.
const H = @__DIR__
include(joinpath(H, "plain.jl"))
const TOOL = ARGS[1]
const FORMS = ARGS[2:end]
any(f -> !startswith(f, "plain"), FORMS) && include(joinpath(H, "trait.jl"))
if TOOL == "fwd"
    import ForwardDiff
    grad(f, k) = ForwardDiff.gradient(f, k)
elseif TOOL == "enzrev"
    import Enzyme
    grad(f, k) = Enzyme.gradient(Enzyme.Reverse, f, k)[1]
elseif TOOL == "enzfwd"
    import Enzyme
    grad(f, k) = collect(Enzyme.gradient(Enzyme.Forward, f, k)[1])
elseif TOOL == "moon"
    import Mooncake
    function grad(f, k)
        cache = Mooncake.prepare_gradient_cache(f, k)
        _, (_, g) = Mooncake.value_and_gradient!!(cache, f, k)
        return collect(g)
    end
end
const K = [0.3, 0.7, 1.1]
twin(form) = form in ("plain_mix", "stored", "boxvec", "stored64", "boxvec64") ? plain_mix :
             startswith(form, "plain_closure") || startswith(form, "call") ? plain_closure : plain_one
function fdiff(f, k; h = 1e-6)
    [(f([k[j] + (i == j) * h for j in 1:3]) - f([k[j] - (i == j) * h for j in 1:3])) / (2h) for i in 1:3]
end
relerr(a, b) = maximum(abs.(a .- b) ./ max.(abs.(b), 1e-12))
for form in FORMS
    f = getfield(Main, Symbol(form))
    ref = fdiff(twin(form), K)
    t0 = time()
    verdict = try
        v = Base.invokelatest(f, K)
        if !isapprox(v, twin(form)(K); rtol = 1e-12)
            "PRIMAL-WRONG $v vs $(twin(form)(K))"
        else
            g = Base.invokelatest(grad, f, K)
            e = relerr(g, ref)
            e < 1e-5 ? "right relerr=$(round(e; sigdigits = 2))" : "WRONG g=$g fd=$ref"
        end
    catch ex
        msg = sprint(showerror, ex)
        println(first(msg, 4000))
        "ERROR $(nameof(typeof(ex))): " * replace(first(msg, 300), '\n' => " / ")
    end
    println("RESULT $TOOL $form $(round(time() - t0; digits = 1))s $verdict")
    flush(stdout)
end
