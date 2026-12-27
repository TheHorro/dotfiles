#!/usr/bin/env sh
# Arguments passed by xdg-desktop-portal-termfilechooser
multiple="$1"  # 1 = multiple files may be selected
directory="$2" # 1 = select a directory
save="$3"      # 1 = save dialog
path="$4"      # save: suggested full path (dir/filename), else start dir
out="$5"       # file to write the chosen path(s) into

TERMCMD="${TERMCMD:-ghostty --class=com.user.filechooser --title=filechooser -e}"

[ -z "$path" ] && path="$HOME"

if [ "$save" = "1" ]; then
    rm -f "$out.path" "$out.cwd" "$out.created"
    $TERMCMD "$(dirname "$0")/save-prompt.sh" "$path" "$out"

    # Prompt cancelled -> nothing chosen
    if [ -s "$out.path" ]; then
        final="$(cat "$out.path")"
        # q in a folder -> save there with the (edited) name
        if [ ! -s "$out" ] && [ -s "$out.cwd" ]; then
            printf '%s/%s\n' "$(cat "$out.cwd")" "$(basename "$final")" >"$out"
        fi
        # Remove our placeholder unless it was the chosen file
        if [ -e "$out.created" ] && [ -f "$final" ] && [ ! -s "$final" ] &&
            [ "$(head -n1 "$out" 2>/dev/null)" != "$final" ]; then
            rm -f "$final"
        fi
    fi
    rm -f "$out.path" "$out.cwd" "$out.created"
elif [ "$directory" = "1" ]; then
    $TERMCMD yazi --chooser-file="$out" --cwd-file="$out.1" "$path"
    if [ ! -s "$out" ] && [ -s "$out.1" ]; then
        cat "$out.1" >"$out"
    fi
    rm -f "$out.1"
else
    $TERMCMD yazi --chooser-file="$out" "$path"
fi
