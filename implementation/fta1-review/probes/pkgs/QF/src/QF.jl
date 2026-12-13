# FT-A1 review, probe Q5i: an older function with a method at a never_member type (the memory types, compiler §4.1).
module QF
f(@nospecialize(x)) = :any
f(x::Memory{Int}) = :mem
end
