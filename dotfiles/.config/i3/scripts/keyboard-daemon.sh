#!/usr/bin/env bash
# The § key types ~ (Shift+§ still types ½). X resets the mapping when a
# keyboard is plugged in, so this checks every 3 seconds and applies it
# again. (Caps lock as Ctrl is a system setting, see docs/SETUP.md.)
# Over ThinLinc it has no effect: the client sends its own keys.

# Only one copy
LOCKFILE="${XDG_RUNTIME_DIR:-/tmp}/keyboard-daemon.lock"
if [ -f "$LOCKFILE" ] && kill -0 "$(cat "$LOCKFILE")" 2>/dev/null; then
    echo "keyboard-daemon.sh is already running"
    exit 1
fi
echo $$ >"$LOCKFILE"
trap 'rm -f "$LOCKFILE"; exit 0' INT TERM

while true; do
    # keycode 49 is the § key on Nordic keyboards (` on US ones)
    if ! xmodmap -pke | grep -q '^keycode  49 = asciitilde onehalf'; then
        echo "keyboard-daemon.sh: § types ~"
        xmodmap -e "keycode 49 = asciitilde onehalf"
    fi
    sleep 3
done
