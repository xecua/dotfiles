#!/usr/bin/env zsh

if [[ -z "${ENV_SYNC_CLEAN-}" ]]; then
    # 一旦空にして再起動することで.zshenv読む
    exec /usr/bin/env -i HOME="$HOME" USER="$USER" LOGNAME="$LOGNAME" ${TMPDIR:+TMPDIR="$TMPDIR"} \
        ENV_SYNC_CLEAN=1 /bin/zsh "$0" "$@"
fi

for v in ${=ZSHENV_VARS}; do
    launchctl setenv "$v" "${(P)v}"
done
