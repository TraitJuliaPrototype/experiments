# Probe P5: older code that calls d at Int, compiled into the image.
module P5C
using P5A
caller(x::Int) = P5A.d(x)
precompile(caller, (Int,))
end
