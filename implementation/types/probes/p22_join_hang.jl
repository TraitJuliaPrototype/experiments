# P22: bisecting P02's hang at typeof([S(), D()]). Each step prints before it runs; a step that hangs is the last line.
include("common.jl")
@trait X begin
    nm(x::X)::Int
end
struct S end;      nm(::S) = 1; @implement X S       # joins by @implement alone
struct D <: X end; nm(::D) = 2; @implement X D       # joins by its definition
struct D2 <: X end; nm(::D2) = 3; @implement X D2
struct S2 end;     nm(::S2) = 4; @implement X S2
step = get(ARGS, 1, "all")
if step in ("all", "a"); tr(() -> typejoin(D, D2), "typejoin(D, D2)"); end
if step in ("all", "b"); tr(() -> typejoin(S, S2), "typejoin(S, S2)"); end
if step in ("all", "c"); tr(() -> typejoin(S, D), "typejoin(S, D)"); end
if step in ("all", "d"); tr(() -> Base.promote_typejoin(S, D), "promote_typejoin(S, D)"); end
if step in ("all", "e"); tr(() -> typeof([D(), D2()]), "typeof([D(), D2()])"); end
if step in ("all", "f"); tr(() -> typeof([S(), S2()]), "typeof([S(), S2()])"); end
if step in ("all", "g"); tr(() -> typeof([S(), D()]), "typeof([S(), D()])"); end
if step in ("all", "h"); tr(() -> typeof(Any[S(), D()]), "typeof(Any[S(), D()])"); end
if step in ("all", "i"); tr(() -> typeof(X[S(), D()]), "typeof(X[S(), D()])"); end
if step in ("all", "j"); tr(() -> typeof((S(), D())), "typeof((S(), D()))"); end
if step in ("all", "k"); tr(() -> typeof(map(identity, Any[S(), D()])), "typeof(map(identity, Any[S(), D()]))"); end
