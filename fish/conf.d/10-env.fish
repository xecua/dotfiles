if status is-interactive
    if test -n "$GHOSTTY_RESOURCES_DIR"
        or test "$TERM_PROGRAM" = rex
        # Ghostty supports Kitty graphics protocol
        set -x TIMG_PIXELATION kitty
    end

    if test -d /opt/homebrew/opt/llvm/bin
        fish_add_path /opt/homebrew/opt/llvm/bin
    end

    if test -d /opt/homebrew/opt/binutils/bin
        fish_add_path /opt/homebrew/opt/binutils/bin
    end

    set -x FORCE_COLOR 1
end
