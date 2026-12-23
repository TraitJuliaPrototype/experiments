module SK
using TraitWorld, SM, SF
@implement Q BV
k(x) = f1(x); kk() = try k(BV()) catch e; e isa MethodError || rethrow() end; kk(); k4(x) = f4(x); try k4(BV[]) catch end; k2(x) = f2(x); try k2(PH{Any}()) catch end
end
