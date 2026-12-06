# Settings for interactive terminals only, so scripts are not affected.
if status is-interactive

    # --- Colours -----------------------------------------------------------
    # Matches Noctalia's Catppuccin Mocha Green: green accent, Mocha colours.
    # These are terminal colour names, so they follow the Noctalia palette.
    set -g fish_color_normal normal
    set -g fish_color_command green
    set -g fish_color_keyword magenta
    set -g fish_color_param normal
    set -g fish_color_option cyan
    set -g fish_color_quote yellow
    set -g fish_color_redirection magenta
    set -g fish_color_end cyan
    set -g fish_color_operator blue
    set -g fish_color_escape magenta
    set -g fish_color_error red
    set -g fish_color_comment brwhite --italics
    set -g fish_color_autosuggestion brwhite --italics
    set -g fish_color_valid_path --underline
    set -g fish_color_cancel red
    set -g fish_color_history_current --bold
    set -g fish_color_selection --background=brblack
    set -g fish_color_search_match --background=brblack

    # Tab menu
    set -g fish_pager_color_prefix green --bold
    set -g fish_pager_color_completion normal
    set -g fish_pager_color_description brwhite --italics
    set -g fish_pager_color_progress black --background=green
    set -g fish_pager_color_selected_background --background=brblack
    set -g fish_pager_color_selected_prefix green --bold
    set -g fish_pager_color_selected_completion normal
    set -g fish_pager_color_selected_description brwhite --italics

    set -gx BAT_THEME ansi

    # --- Prompt ------------------------------------------------------------
    # The prompt itself is in functions/fish_prompt.fish.
    set -g fish_prompt_pwd_dir_length 0      # show full folder names
    set -g __fish_git_prompt_showdirtystate 1
    set -g __fish_git_prompt_showuntrackedfiles 1
    set -g __fish_git_prompt_char_stateseparator ''      # main* instead of main *

    # --- Shortcuts (expand when you press space or Enter) ------------------
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a gs 'git status'
    abbr -a ga 'git add'
    abbr -a gc 'git commit'
    abbr -a gp 'git push'
    abbr -a gl 'git log --oneline --graph -20'
    abbr -a niriconf 'code ~/.config/niri/config.kdl'
    abbr -a nirival 'niri validate'
    abbr -a fishconf 'code ~/.config/fish/config.fish'
    abbr -a alaconf 'code ~/.config/alacritty/alacritty.toml'

    # --- Coloured cat (bat) ------------------------------------------------
    # Use "command cat" for the original.
    if type -q bat
        function cat --wraps bat --description 'cat with syntax colours'
            bat --paging=never --style=plain $argv
        end
    end

    # --- Better ls (eza) ---------------------------------------------------
    # Starts working once eza is installed. Use "command ls" for the original.
    if type -q eza
        function ls --wraps eza --description 'ls with eza'
            eza --group-directories-first $argv
        end
        abbr -a ll 'eza -lah --git --group-directories-first'
        abbr -a lt 'eza --tree --level=2'
    else
        abbr -a ll 'ls -lah'
    end

    # --- Fuzzy search (fzf) and folder jumping (zoxide) --------------------
    # Start working once fzf and zoxide are installed.
    if type -q fzf
        fzf --fish | source
    end
    if type -q zoxide
        # zoxide 0.9.8 looks for fish's cd function in a file that fish 4 no
        # longer installs. Making the copy here first avoids that error.
        functions -q __zoxide_cd_internal
        or functions --copy cd __zoxide_cd_internal
        zoxide init fish | source
    end
end
