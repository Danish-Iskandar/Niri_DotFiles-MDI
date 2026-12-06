function fastfetch --wraps fastfetch --description 'fastfetch, with the real photo as the logo in kitty'
    set -l photo ~/.config/fastfetch/logos/shark.png

    # Only kitty can show the photo. Everything else, and any output that is
    # not going to the screen, uses the logo from config.jsonc.
    if test "$TERM" = xterm-kitty; and isatty stdout; and test -f $photo; and not string match -q -- '*logo*' "$argv"
        command fastfetch --logo-type kitty-direct --logo $photo \
            --logo-width 24 --logo-height 13 --logo-preserve-aspect-ratio true \
            --logo-padding-top 1 --logo-padding-left 3 --logo-padding-right 3 $argv
    else
        command fastfetch $argv
    end
end
