(*
  ghosttyでnvimを起動する; ↓で.appになるのでデフォルトアプリとして登録できる
  osacompile -o ~/Applications/NvimGhostty.app nvim-ghostty.applescript

*)
on open theFiles
    set args to ""
    repeat with f in theFiles
        set args to args & " " & quoted form of POSIX path of f
    end repeat
    startNvim(args)
end open

on run
    startNvim("")
end run

on startNvim(args)
    set cmd to "exec nvim \"$@\""
    do shell script "open -na Ghostty.app --args -e /bin/zsh -lc " & quoted form of cmd & " zsh" & args
end startNvim
