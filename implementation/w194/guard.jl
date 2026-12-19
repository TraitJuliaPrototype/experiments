# W-194: run a command under a memory limit and a time limit. The command's process group is polled every 0.2 s; the
# resident set of every process in it is summed from /proc. Past either limit the group is killed. Returns
# (status, peak MB, seconds, output): status :ok, :failed (an exit code other than 0), :memory or :time.
# (Used by the probes and the gates n119 to n121, which run code whose queue may not end.)
function group_rss_mb(pgid::Integer)
    total = 0
    for d in readdir("/proc")
        all(isdigit, d) || continue
        st = try read("/proc/$d/stat", String) catch; continue end
        # fields after the command's closing parenthesis: state ppid pgrp ... (a process that ends between the listing
        # and the read leaves an empty or partial file: skipped, as one gone before the listing)
        i = findlast(')', st)
        i === nothing && continue
        rest = split(st[i+2:end])
        length(rest) >= 3 && tryparse(Int, rest[3]) == pgid || continue
        try
            for l in eachline("/proc/$d/status"; keep = false)
                if startswith(l, "VmRSS:")
                    total += parse(Int, split(l)[2])
                    break
                end
            end
        catch
        end
    end
    return total ÷ 1024
end

function pid_rss_mb(pid::Integer)
    for l in (try eachline("/proc/$pid/status") catch; String[] end)
        startswith(l, "VmRSS:") && return parse(Int, split(l)[2]) ÷ 1024
    end
    return 0
end

# the process group of process `pid` (the fifth field of /proc/<pid>/stat), or -1
function pgrp_of(pid::Integer)
    st = try read("/proc/$pid/stat", String) catch; return -1 end
    rest = split(st[findlast(')', st)+2:end])
    return length(rest) >= 3 ? parse(Int, rest[3]) : -1
end

function guarded(cmd::Cmd; rss_mb::Integer = 3000, seconds::Real = 120, log::Union{Nothing,AbstractString} = nothing)
    out = log === nothing ? tempname() : log
    # a process group of its own, so that every process the command starts is measured and killed with it
    inner = Cmd(Cmd(["setsid", cmd.exec...]); env = cmd.env, dir = cmd.dir)
    # (one handle for both streams: a file named twice would be opened twice, each writing over the other)
    io = open(out, "w")
    p = run(pipeline(inner; stdout = io, stderr = io); wait = false)
    sleep(0.3)
    pid = try getpid(p) catch; -1 end
    # the command's own group, never this process's (a group kill there would end the caller)
    pgid = pid > 0 ? pgrp_of(pid) : -1
    (pgid <= 1 || pgid == pgrp_of(getpid())) && (pgid = -1)
    t0 = time(); peak = 0; status = :ok
    while process_running(p)
        m = pgid > 0 ? group_rss_mb(pgid) : pid > 0 ? pid_rss_mb(pid) : 0
        peak = max(peak, m)
        if m > rss_mb
            status = :memory
        elseif time() - t0 > seconds
            status = :time
        end
        if status !== :ok
            pgid > 0 ? run(ignorestatus(`kill -KILL -$pgid`)) : pid > 0 && run(ignorestatus(`kill -KILL $pid`))
            break
        end
        sleep(0.2)
    end
    wait(p)
    close(io)
    dt = time() - t0
    status === :ok && !success(p) && (status = :failed)
    text = isfile(out) ? read(out, String) : ""
    log === nothing && rm(out; force = true)
    return status, peak, dt, text
end
