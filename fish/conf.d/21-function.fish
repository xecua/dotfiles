function frg
    rm -f /tmp/rg-fzf-{r,f}
    set -f rg_command "rg --column --line-number --no-heading --color=always --smart-case "
    set -f initial_query $argv
    fzf --ansi --disabled --query "$initial_query"
    --bind "start:reload:$rg_command {q}"
    --bind "change:reload:sleep 0.1; $rg_command {q} || true"
    --bind 'ctrl-t:transform:
  [ "$FZF_PROMPT" = "2. fzf> " ] &&
  echo "rebind(change)+change-prompt(1. ripgrep> )+disable-search+transform-query:echo {q} > /tmp/rg-fzf-f; cat /tmp/rg-fzf-r" ||
  echo "unbind(change)+change-prompt(2. fzf> )+enable-search+transform-query:echo {q} > /tmp/rg-fzf-r; cat /tmp/rg-fzf-f"'
    --color "hl:-1:underline,hl+:-1:underline:reverse"
    --prompt '1. ripgrep> '
    --delimiter :
    --header 'CTRL-T: Switch between ripgrep/fzf'
    --preview 'fzf-preview.sh {1}:{2}'
    --bind 'enter:become($EDITOR {1} +{2})'
end

function fzf-git-switch -w 'git switch'
    set -f branch $argv[1]
    if test -z "$branch"; or not git show-ref --quiet $branch
        set -f branch (git branch -a | cut -c 3- | sed -E 's#^remotes/[0-9a-zA-Z_-]+/##;/^HEAD/d' | sort | uniq | fzf -1 -q "$branch")
    end
    git switch $branch
end

function ghqcd
    set -l ghqdir (ghq list | fzf -1 -q "$argv[1]")
    if test -n "$ghqdir"
        cd (ghq root)/$ghqdir
    end
end

function venv
    set -f d $PWD
    while test "$d" != /
        if test -f "$d/.venv/bin/activate.fish"
            source "$d/.venv/bin/activate.fish"
            return
        end
        set -f d (dirname $d)
    end
    echo "venv not found" >&2
    return 1
end

function randomstring
    if test -z "$argv[1]"
        echo "usage: randomstring width" >&2
        return 1
    end
    cat /dev/urandom | base64 | fold -w $argv[1] | head -1
end

# get user confirmation with given message or fallback message, and return 0 if y or Y given
function get-confirmation
    set -l message "$argv[1]"
    if test -z "$argv[1]"
        set message "Are you sure?"
    end

    set message (string join '' $message "[y/N] ")
    read -l answer -P "$message"
    test "$answer" = y -o "$answer" = Y
end

function new_zmx_session
    exec zmx attach (string join '-' (shuf -n 2 /usr/share/dict/words)) fish
end

function switch_zmx_session
    set -f selected (zmx ls --short | fzf \
        --preview='zmx history --vt {}'\
        --preview-window=right,60%,follow \
    )

    if test -n "$selected"
        zmx attach $s (echo $selected)
    end
end

function kill_zmx_sessions
    set -f selected (zmx ls --short | fzf \
        --multi \
        --preview='zmx history --vt {}'\
        --preview-window=right,60%,follow \
    )

    if test -n "$selected"
        zmx kill $selected
    end
end

# mkdir and cd
function mkcd
    if test -z "$argv[1]"
        echo "usage: mkcd dirname" >&2
        return 1
    end
    mkdir -p $argv[1]
    eval cd $argv[1]
end

function lscolors
    set_color -c
    for i in (seq 0 255)
        set -l color_code (printf "%03d" $i)
        printf "\e[48;5;"$i"m\e[38;5;15m "$color_code" "
        printf "\e[33;5;0m\e[38;5;"$i"m "$color_code" "
        set_color normal
        test (math $i % 8) = 7; and echo
    end
end

function test-echo
    if test (eval "$argv[1]")
        echo ok
    else
        echo ng
    end
end

# switch `delta` option when teminal size changed (https://github.com/dandavison/delta/issues/359#issuecomment-799628302)
function __delta-switch-flag --on-signal WINCH
    if test "$COLUMNS" -ge 120; and not contains side-by-side "$DELTA_FEATURES"
        set -gxp DELTA_FEATURES side-by-side
    else if test "$COLUMNS" -lt 120
        set -l i (contains --index "side-by-side" "$DELTA_FEATURES")
        if test -n "$i"
            set -e DELTA_FEATURES[$i]
        end
    end
end
__delta-switch-flag # on created

# override
function fish_title
    # emacs' "term" is basically the only term that can't handle it.
    if not set -q INSIDE_EMACS; or string match -vq '*,term:*' -- $INSIDE_EMACS
        if test (status current-command) = fish
            if test (string match -qe '.git' (pwd))
                string join '' 'fish: ' (prompt_pwd)
            else if test (git rev-parse --git-dir 2>/dev/null)
                # inside git repository
                string join '' 'fish: ' (string split '/' (git rev-parse --show-toplevel))[-1] / \
                    (string replace -ar '(\.?[^/])[^/]*/' '$1/' (string trim -rc / (git rev-parse --show-prefix)))
            else
                string join '' 'fish: ' (prompt_pwd)
            end
        else
            status current-command
        end
    end
end

# rexのセッション名を、入ったgitリポジトリの名前に追従させる
if status is-interactive; and test "$TERM_PROGRAM" = rex; and type -q rex
    function __rex_rename_session --on-variable PWD
        set -l root (git rev-parse --show-toplevel 2>/dev/null)
        # リポジトリ外ではセッション名も記録も維持する (リポジトリ内での移動では何もしない)
        if test -z "$root"; or test "$root" = "$__rex_last_repo"
            return
        end
        set -g __rex_last_repo $root
        # プロンプトを待たせないようバックグラウンドで実行
        command rex session rename --autostart=false -- (path basename -- $root) &>/dev/null &
        disown $last_pid 2>/dev/null
    end
    __rex_rename_session # 最初からリポジトリ内で起動した場合
end
