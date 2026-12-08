# idiomatic, non-modification-prone commands
if status is-interactive
    alias gitop='cd (git rev-parse --show-toplevel)'

    alias :q=exit
    alias nvimdiff='nvim -d'

    if type -q trash
        alias rm=trash
    else if type -q gio
        alias rm="gio trash"
    end

    if not type -q sudoedit
        alias sudoedit='sudo -e'
    end

    if type -q eza # actively maintained fork
        set -l eza_command 'eza --header --git --time-style=long-iso --modified --created --group --smart-group --icons auto'
        alias l="$eza_command"
        alias ls="$eza_command"
        alias ll="$eza_command --long"
        alias la="$eza_command --long --all"
        alias lt="$eza_command --tree --git-ignore"
        alias llt="$eza_command --long --tree"
        alias lat="$eza_command --long --tree --all"
    else
        alias l='ls -C'
        alias ll='ls -alF'
        alias la='ls -A'

        if type -q tree
            # treeコマンドを入れてみて似たような感じにする
            alias lt="tree"
            alias llt="tree"
            alias lat="tree -a"
        end
    end

    if type -q btm
        alias top="btm -b"
    else if type -q htop
        alias top=htop
    end

    if type -q batman
        alias man=batman
    end

    if type -q gsed
        alias sed=gsed
    end

    if type -q gtar
        alias tar=gtar
    end

    if type -q gawk
        alias awk=gawk
    end

    if type -q lazygit
        alias lg=lazygit
    end

    if type -q lazydocker
        alias ldo=lazydocker
    end

    if type -q podman
        set -l lazydocker_alias lpo
        set -l act_alias podact
        if not type -q docker
            alias docker=podman
            alias devcontainer=poddevcontainer # 22-function.fish
            set lazydocker_alias lazydocker
            set act_alias act
        end

        if type -q lazydocker
            alias $lazydocker_alias="DOCKER_HOST=$PODMAN_HOST command lazydocker"
        end
        if type -q act
            alias $act_alias="command act --container-daemon-socket=$PODMAN_HOST"
        end
    end

    if type -q claude
        # azik
        alias ちょんあうで=claude
    end

    if type -q codex
        # azik
        alias ちょで=codex
    end

    # Workaround for https://github.com/flutter/flutter/issues/59430
    if type -q flutter
        alias flutter='XDG_CONFIG_HOME=$XDG_CONFIG_HOME/flutter command flutter'
    end
    if type -q fvm
        alias fvm='XDG_CONFIG_HOME=$XDG_CONFIG_HOME/flutter command fvm'
    end

    # ghcup uses undefined variable XDG_BIN_HOME for installed binary
    if type -q ghcup
        alias ghcup='XDG_BIN_HOME=$XDG_DATA_HOME/ghcup/bin command ghcup'
    end

    alias cbcopy=fish_clipboard_copy
    alias cbpaste=fish_clipboard_paste
end
