f1(x) = x + 1
@noinline g(n) = (s = 0; for i in 1:n; s = f1(Base.inferencebarrier(s)); end; s)
g(10); g(100); ccall(:getppid, Cint, ()); g(1000)
