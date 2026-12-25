using EP
using EQ
x = Base.get_extension(EP, :EPEQExt)
println("EB's extension loaded while the image was written: ", x.SEEN, ", now: ", Base.get_extension(EP.EB, :EBECExt) !== nothing, "; h(Q()) = ", Base.invokelatest(EP.h, EQ.Q()), ", f(T()) = ", Base.invokelatest(EP.EB.f, EQ.EC.T()))
