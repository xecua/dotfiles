if status is-interactive
    and not test "$TERM_PROGRAM" = rex
    and test -z "$ZMX_SESSION"
    and type -q zmx
    # 基本的に常にやりたいような気がする? でもrexあったらいらんか
    new_zmx_session
end
