setopt no_global_rcs

typeset -gUx path

# 配列 $1 に無い要素だけを引数の順のまま先頭に足す
_zshenv_prepend_missing() {
    local name=$1
    shift
    local -a cur add adding
    cur=("${(@P)name}")
    add=("$@")
    adding=(${add:|cur})
    (( $#adding )) && set -A "$name" "${adding[@]}" "${cur[@]}"
    return 0
}

# path_helperを直接evalすると全部上書きしてくるので、サブシェルで吐かせておいしいところだけ貰う
_zshenv_path_helper() {
    local out
    out="$(/usr/bin/env PATH= MANPATH= "$@" /usr/libexec/path_helper -s)" || return 0
    _zshenv_prepend_missing path ${(s.:.)"$(eval "$out"; print -r -- "$PATH")"}
    if (( ${+MANPATH} )); then
        _zshenv_prepend_missing manpath ${(s.:.)"$(eval "$out"; print -r -- "$MANPATH")"}
    fi
}

if [[ -f "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/etc/profile.d/hm-session-vars.sh" ]]; then
    # use-xdg-base-directories = true
    . "${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/etc/profile.d/hm-session-vars.sh"
elif [[ -f "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" ]]; then
    # use-xdg-base-directories = false
    . "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
fi

if [[ -x /usr/libexec/path_helper ]]; then
    _zshenv_path_helper
fi

setopt all_export # unsetoptまでの全部自動でexportしてくれる
EDITOR=nvim
VISUAL=nvim
LESS="-FRXMS -j5 --shift 5"
LESSCHARSET="utf-8"

XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

GTK_USE_PORTAL="${GTK_USE_PORTAL:-1}" # Use xdg-desktop-portal instead of default handler
GHCUP_USE_XDG_DIRS="${GHCUP_USE_XDG_DIRS:-1}"
DFT_COLOR="${DFT_COLOR:-always}"
DFT_DISPLAY="${DFT_DISPLAY:-side-by-side-show-both}"

NEOVIDE_FORK="${NEOVIDE_FORK:-1}"
if [[ "$OSTYPE" == darwin* ]]; then
    NEOVIDE_TITLE_HIDDEN="${NEOVIDE_TITLE_HIDDEN:-1}"
    NEOVIDE_FRAME="${NEOVIDE_FRAME:-buttonless}"
fi

# Language related variables, using XDG Base Directories
BUNDLE_USER_CONFIG="${BUNDLE_USER_CONFIG:-$XDG_CONFIG_HOME/bundle}"
DOCKER_CONFIG="${DOCKER_CONFIG:-$XDG_CONFIG_HOME/docker}"
NPM_CONFIG_USERCONFIG="${NPM_CONFIG_USERCONFIG:-$XDG_CONFIG_HOME/npm/npmrc}"
WGETRC="${WGETRC:-$XDG_CONFIG_HOME/wgetrc}"
RIPGREP_CONFIG_PATH="${RIPGREP_CONFIG_PATH:-$XDG_CONFIG_HOME/ripgrep/ripgreprc}"
FZF_DEFAULT_OPTS_FILE="${FZF_DEFAULT_OPTS_FILE:-$XDG_CONFIG_HOME/fzfrc}"

BUNDLE_USER_CACHE="${BUNDLE_USER_CACHE:-$XDG_CACHE_HOME/bundle}"
GEM_SPEC_CACHE="${GEM_SPEC_CACHE:-$XDG_CACHE_HOME/gem}"

ANDROID_USER_HOME="${ANDROID_USER_HOME:-$XDG_DATA_HOME/android}"
ANDROID_HOME="${ANDROID_HOME:-$ANDROID_USER_HOME/sdk}" # Android Studio default
ANDROID_EMULATOR_HOME="${ANDROID_EMULATOR_HOME:-$ANDROID_USER_HOME}" # Should be default, but not considered in some tools
ANDROID_AVD_HOME="${ANDROID_AVD_HOME:-$ANDROID_EMULATOR_HOME/avd}" # Should be default, but not considered in some tools
BUNDLE_USER_PLUGIN="${BUNDLE_USER_PLUGIN:-$XDG_DATA_HOME/bundle}"
CARGO_HOME="${CARGO_HOME:-$XDG_DATA_HOME/cargo}"
COURSIER_INSTALL_DIR="${COURSIER_INSTALL_DIR:-$XDG_DATA_HOME/coursier/bin}"
GEM_HOME="${GEM_HOME:-$XDG_DATA_HOME/gem}"
GOPATH="${GOPATH:-$XDG_DATA_HOME/go}"
GRADLE_USER_HOME="${GRADLE_USER_HOME:-$XDG_DATA_HOME/gradle}"
OPAMROOT="${OPAMROOT:-$XDG_DATA_HOME/opam}"
NPM_CONFIG_PREFIX="${NPM_CONFIG_PREFIX:-$XDG_DATA_HOME/npm}"
PNPM_HOME="${PNPM_HOME:-$XDG_DATA_HOME/pnpm}"
RUSTUP_HOME="${RUSTUP_HOME:-$XDG_DATA_HOME/rustup}"
STACK_ROOT="${STACK_ROOT:-$XDG_DATA_HOME/stack}"
FVM_CACHE_PATH="${FVM_CACHE_PATH:-$XDG_DATA_HOME/fvm}" # Flutter (FVM)
VP_HOME="${VP_HOME:-$XDG_DATA_HOME/vite-plus}"

COPILOT_HOME="${COPILOT_HOME:-$XDG_CONFIG_HOME/copilot}"
COPILOT_CACHE_HOME="${COPILOT_CACHE_HOME:-$XDG_CACHE_HOME/copilot}"
CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-$XDG_CONFIG_HOME/claude}"
CODEX_HOME="${CODEX_HOME:-$XDG_CONFIG_HOME/codex}"

unsetopt all_export


if [[ "$XDG_SESSION_TYPE" = "wayland" ]]; then
    export MOZ_ENABLE_WAYLAND="${MOZ_ENABLE_WAYLAND:-1}"
fi

# brew shellenv 相当
if [[ -r /opt/homebrew ]]; then
    export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"
    export HOMEBREW_CELLAR="${HOMEBREW_CELLAR:-/opt/homebrew/Cellar}"
    export HOMEBREW_REPOSITORY="${HOMEBREW_REPOSITORY:-/opt/homebrew}"
    _zshenv_prepend_missing fpath /opt/homebrew/share/zsh/site-functions
    export FPATH
    _zshenv_path_helper PATH_HELPER_ROOT=/opt/homebrew
    [[ -z "${MANPATH-}" ]] || export MANPATH=":${MANPATH#:}"
    [[ ":${INFOPATH-}:" == *:/opt/homebrew/share/info:* ]] || export INFOPATH="/opt/homebrew/share/info:${INFOPATH-}"
fi

_zshenv_user_path=(
    "$HOME/.local/bin"(N-/)
    "$GOPATH/bin"(N-/)
    "$CARGO_HOME/bin"(N-/)
    "$COURSIER_INSTALL_DIR"(N-/)
    "$ANDROID_HOME/cmdline-tools/latest/bin"(N-/)
    "$ANDROID_HOME/platform-tools"(N-/)
    "$ANDROID_HOME/emulator"(N-/)
    "$NPM_CONFIG_PREFIX/bin"(N-/)
    "$PNPM_HOME"(N-/)
    "/Library/TeX/texbin"(N-/) # MacTeX
    "$HOME/.dotnet/tools"(N-/)
    "$FVM_CACHE_PATH/bin"(N-/) # fvm
    "$FVM_CACHE_PATH/default/bin"(N-/) # global flutter installed by fvm
    "$XDG_DATA_HOME/ghcup/bin"(N-/)
    "$HOME/.local/lib/kache/shims"(N-/)
    "$XDG_STATE_HOME/nix/profile/bin"(N-/)
    "$HOME/.nix-profile/bin"(N-/)
    "/nix/var/nix/profiles/default/bin"(N-/)
)
_zshenv_prepend_missing path "${_zshenv_user_path[@]}"
unset _zshenv_user_path


# 空文字で無効にできる
if (( ! ${+RUSTC_WRAPPER} )); then
    if (( $+commands[kache] )); then
        export RUSTC_WRAPPER="kache"
    elif (( $+commands[sccache] )); then
        export RUSTC_WRAPPER="sccache"
    fi
fi

if [[ -z "${PODMAN_HOST-}" ]] && (( $+commands[podman] )); then
    export PODMAN_HOST
    case "$OSTYPE" in
        darwin*)
            PODMAN_HOST="unix://$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')"
            ;;
        linux*)
            # rootless の既定のソケット (podman info で取ると遅い)
            PODMAN_HOST="unix://${XDG_RUNTIME_DIR:-/run/user/$UID}/podman/podman.sock"
            ;;
    esac
fi

if (( $+commands[batpipe] )); then
    export BATPIPE="${BATPIPE:-color}"
    export LESSOPEN="|batpipe %s"
fi

# env-sync.zsh (macOS) で launchctl setenv する変数
ZSHENV_VARS=(XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME PATH
    GTK_USE_PORTAL GHCUP_USE_XDG_DIRS DFT_COLOR DFT_DISPLAY MCAT_THEME EDITOR VISUAL
    NEOVIDE_FORK NEOVIDE_TITLE_HIDDEN NEOVIDE_FRAME
    BUNDLE_USER_CONFIG DOCKER_CONFIG NPM_CONFIG_USERCONFIG WGETRC RIPGREP_CONFIG_PATH NBRC_PATH
    BUNDLE_USER_CACHE GEM_SPEC_CACHE ANDROID_USER_HOME ANDROID_HOME ANDROID_EMULATOR_HOME ANDROID_AVD_HOME
    BUNDLE_USER_PLUGIN CARGO_HOME COURSIER_INSTALL_DIR DENO_INSTALL DENO_INSTALL_ROOT
    GEM_HOME GOPATH GRADLE_USER_HOME OPAMROOT NPM_CONFIG_PREFIX PNPM_HOME
    POETRY_HOME RUSTUP_HOME STACK_ROOT FVM_CACHE_PATH VP_HOME
    COPILOT_HOME COPILOT_CACHE_HOME CLAUDE_CONFIG_DIR CODEX_HOME
    FZF_DEFAULT_OPTS_FILE LESS LESSCHARSET LESSOPEN BATPIPE
    MOZ_ENABLE_WAYLAND RUSTC_WRAPPER PODMAN_HOST
    HOMEBREW_PREFIX HOMEBREW_CELLAR HOMEBREW_REPOSITORY MANPATH INFOPATH
)

# Describe machine specific configurations in ~/.zshenv.local
# 既定値は ${VAR:-...} で書き、PATH は _zshenv_prepend_missing path ... で足す
## example:
# export XMODIFIERS=@im=fcitx
# export LANG=ja_JP.UTF-8
# export BROWSER=/usr/bin/vivaldi
# export TERMINAL=/usr/bin/ghostty
# export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
# _zshenv_prepend_missing path "$HOME/some/bin"
# ZSHENV_VARS=($ZSHENV_VARS XMODIFIERS LANG BROWSER TERMINAL EDITOR SSH_AUTH_SOCK)
if [[ -e "$HOME/.zshenv.local" ]]; then
    source "$HOME/.zshenv.local"
fi

unfunction _zshenv_prepend_missing _zshenv_path_helper
