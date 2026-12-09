# `@sync` over `@spawn` and `@async` (open issue 271)
function @main(args::Vector{String})::Cint
    v = zeros(Int, 4)
    @sync begin
        for i in 1:3
            Threads.@spawn v[i] = i * i
        end
        @async v[4] = 16
    end
    println(sum(v))
    r = try
        @sync begin
            Threads.@spawn error("task failed")
        end
        0
    catch e
        e isa CompositeException ? length(e) : -1
    end
    println(r)
    return 0
end
