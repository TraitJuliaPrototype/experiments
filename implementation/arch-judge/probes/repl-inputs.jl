#-- warm
1 + 1
#-- f1
f1(x) = x
#-- f2
f2(x) = x
#-- f1 again
f1(x) = x + 1
#-- struct
struct A1; x::Int; end
#-- a value
A1(1)
#-- struct 2
struct A2; x::Int; end
#-- a value 2
A2(1)
#-- a tuple
(1, 2.0)
#-- a tuple 2
(1, 2.0, "a")
#-- f3
f3(x) = x
