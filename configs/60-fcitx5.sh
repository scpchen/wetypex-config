export XMODIFIERS="@im=fcitx"
if [ "${XDG_SESSION_TYPE:-}" = "x11" ]; then
    export GTK_IM_MODULE=fcitx
    export QT_IM_MODULE=fcitx
    export SDL_IM_MODULE=fcitx
    export CLUTTER_IM_MODULE=xim
fi
