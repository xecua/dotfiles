(*
  Rexでnvimを起動する; ↓で.appになるのでデフォルトアプリとして登録できる
  osacompile -o ~/Applications/NvimRex.app nvim-rex.applescript

  毎回新しいセッションを作ってRex.appに表示する (タブが1つだけなのでそのままnvimが見える)。
  既存のセッションにタブを足す方法だと、rex run --focus でサーバー側のフォーカスが移ってもRex.appのタブ選択は追従しない。
  アプリ側でタブを切り替えるには Remote Control が要る。
  セッションはタブが全部閉じても空のまま残るので、nvimのタブが閉じたときに空になっていれば消す。
  ファイルを開くときは1つ目のファイル名をセッション名、そのディレクトリをcwdにする。
*)
property rexBin : "/opt/homebrew/bin/rex"

on open theFiles
    set paths to {}
    repeat with f in theFiles
        set end of paths to POSIX path of f
    end repeat
    startNvim(paths)
end open

on run
    startNvim({})
end run

on startNvim(paths)
    set rex to quoted form of rexBin
    set opts to ""
    set cmd to " -- nvim"
    repeat with p in paths
        set cmd to cmd & " " & quoted form of p
    end repeat
    if paths is not {} then
        set p1 to item 1 of paths
        set opts to " " & quoted form of baseName(p1) & " -c " & quoted form of parentDir(p1)
    end if

    set ids to do shell script rex & " new" & opts & " --json" & cmd & " | /usr/bin/jq -er '[.session_id, .initial_windows[0].window_id] | @tsv'"
    set {sid, wid} to splitText(ids, tab)

    -- nvimのタブ (ウィンドウ) が閉じるのを裏で待ち、セッションが空なら消す
    -- (rex wait はターゲットをセッション内で探すので、REX_BLOCK がないここでは -s が要る)
    do shell script "(" & rex & " wait -s " & quoted form of sid & " " & quoted form of wid & "; " & ¬
        rex & " session inspect " & quoted form of sid & " --json | /usr/bin/jq -e '.windows | length == 0' && " & ¬
        rex & " kill " & quoted form of sid & ") > /dev/null 2>&1 &"

    set s to findSession(sid)
    tell application "Rex" to show s
end startNvim

-- CLIで作ったセッションはRex.appに見えるまで少しかかる (未起動ならここで起動する)
on findSession(sid)
    tell application "Rex"
        repeat 100 times
            set found to every session whose id ends with ("/" & sid)
            if found is not {} then return item 1 of found
            delay 0.1
        end repeat
    end tell
    error "Rex.app に " & sid & " が現れませんでした"
end findSession

on splitText(t, d)
    set tid to AppleScript's text item delimiters
    set AppleScript's text item delimiters to d
    set r to text items of t
    set AppleScript's text item delimiters to tid
    return r
end splitText

-- フォルダのPOSIX pathは "/" で終わる
on parentDir(p)
    if p ends with "/" then return p
    set tid to AppleScript's text item delimiters
    set AppleScript's text item delimiters to "/"
    set d to (text items 1 thru -2 of p) as text
    set AppleScript's text item delimiters to tid
    return d & "/"
end parentDir

on baseName(p)
    set items_ to splitText(p, "/")
    if p ends with "/" then return item -2 of items_
    return item -1 of items_
end baseName
