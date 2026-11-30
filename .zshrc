if [[ -r /etc/zshrc ]]; then
    saved_path=("${path[@]}")
    source /etc/zshrc
    path=("${saved_path[@]}" "${path[@]}")
    unset saved_path
fi

if [[ "$(basename "$(ps -o comm= -p $PPID)")" = "zed" ]]; then
    return
fi

if [[ -n "$ZSH_EXECUTION_STRING" ]]; then
    # -cしたときはfish起動しなくていい
    return
fi

command -v fish >/dev/null && SHELL=$(command -v fish) exec fish
