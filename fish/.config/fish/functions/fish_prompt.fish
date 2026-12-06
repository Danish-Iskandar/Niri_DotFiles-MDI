function fish_prompt --description 'Two-line prompt: folder, git, duration, then an arrow'
    set -l last_status $status
    set -l duration $CMD_DURATION

    echo

    # user@host, only over SSH
    if set -q SSH_TTY
        echo -n -s (set_color yellow) $USER @ (prompt_hostname) (set_color normal) ' '
    end

    # Folder and git branch
    echo -n -s (set_color --bold green) (prompt_pwd) (set_color normal)
    echo -n -s (set_color magenta) (fish_git_prompt ' %s') (set_color normal)

    # How long the last command took, if 2 seconds or more
    if test -n "$duration"; and test "$duration" -ge 2000
        echo -n -s (set_color yellow) ' ' (math --scale=1 $duration / 1000) s (set_color normal)
    end

    # Arrow: green, or red if the last command failed
    echo
    if test $last_status -eq 0
        set_color green
    else
        set_color red
    end
    echo -n '❯ '
    set_color normal
end
