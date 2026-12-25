false && begin  # example
    % proc moe
    PID CPU% MEM% RAM_KB RUNNING_FOR COMMAND
    1491265  1.1  0.0  19040       18:07 moe /home/jabba/.config/fish/functions/proc.fish

    TOTAL: 1 processes | CPU%: 1.1 | MEM%: 0.0
    RAM (sum of RAM_KB): 18.6 MB
    RAM (real, shared counted once): 16.2 MB
end

false && begin  # note
Get detailed info about the resource usage of a process.
end

function proc --description 'Show resource usage of a process'
    set -l name $argv[1]
    if test -z "$name"
        read -P 'Process name: ' name
    end
    test -z "$name"; and return 1

    set -l pids (pgrep -d, -f -- $name)
    if test -z "$pids"
        echo "No such process: $name" >&2
        return 1
    end

    ps --sort=-%cpu -p $pids \
        -o pid=PID \
        -o %cpu=CPU% \
        -o %mem=MEM% \
        -o rss=RAM_KB \
        -o etime=RUNNING_FOR \
        -o cmd=COMMAND

    # Real memory use (PSS): shared memory is split among the processes
    set -l pss 0
    for pid in (string split , $pids)
        set -l v (awk '/^Pss:/ {print $2}' /proc/$pid/smaps_rollup 2>/dev/null)
        test -n "$v"; and set pss (math $pss + $v)
    end

    ps -o %cpu=,%mem=,rss= -p $pids | awk -v pss=$pss '
        { cpu += $1; mem += $2; rss += $3 }
        END {
            printf "\nTOTAL: %d processes | CPU%%: %.1f | MEM%%: %.1f\n", NR, cpu, mem
            printf "RAM (sum of RAM_KB): %.1f MB\n", rss / 1024
            if (pss > 0)
                printf "RAM (real, shared counted once): %.1f MB\n", pss / 1024
        }'
end
