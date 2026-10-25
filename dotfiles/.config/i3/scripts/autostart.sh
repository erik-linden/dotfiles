#!/usr/bin/env bash
# Started once by i3 at login. Starts background programs depending on the
# machine profile (see machine-profile.sh). The bar is started separately by
# i3 with exec_always, so that it restarts together with i3.
#
# Log: ~/.cache/i3-autostart.log

mkdir -p "$HOME/.cache"
exec >"$HOME/.cache/i3-autostart.log" 2>&1

scripts="$HOME/.config/i3/scripts"
profile=$("$scripts/machine-profile.sh")
echo "Machine profile: $profile"

# Start a program in the background if it is installed
run() {
    if command -v "$1" >/dev/null; then
        echo "Starting: $*"
        "$@" &
    else
        echo "Not installed, skipping: $1"
    fi
}

# --- All machines --------------------------------------------------------

# Colors, Xft.dpi (font scale) and font smoothing
"$scripts/load-xresources.sh"

# GNOME theme/font settings for GTK apps
[ -x /usr/libexec/gsd-xsettings ] && /usr/libexec/gsd-xsettings &

# Notifications (start explicitly so that xfce4-notifyd does not win the race)
run dunst

# Password keyring for Chrome and others. Login normally unlocks it already;
# this makes sure it runs under i3 (its autostart entry is GNOME-only).
run gnome-keyring-daemon --start --components=secrets

# XDG autostart .desktop files, https://wiki.archlinux.org/index.php/XDG_Autostart
# Programs this script starts itself (picom, nm-applet) are turned off there
# by files in ~/.config/autostart, so they don't start twice or with the
# wrong settings.
run dex --autostart --environment i3

# No idle locking (on purpose, see NOTES.md). xss-lock locks whenever X's
# screensaver turns on, so turn off both things that turn it on after 10
# idle minutes: the screensaver's own timer, and DPMS (monitor power
# saving), which turns the screensaver on when it switches the monitor off.
xset s off -dpms
# Lock the screen before suspend
run xss-lock --transfer-sleep-lock -- "$scripts/lock.sh"

# Clipboard history (open with Alt+y)
run copyq

# § types ~ (also in VMs; caps lock as Ctrl is a system setting, docs/SETUP.md)
"$scripts/keyboard-daemon.sh" &

run numlockx on

# Hide the mouse cursor after 1 s without moving it (not while scrolling).
# apt's unclutter-xfixes doesn't start by itself.
run unclutter --timeout 1 --ignore-scrolling

# Wallpaper, or the background color (bg0) without one. picom only shows a
# background image, not a color set with xsetroot (that shows as black),
# so the color is set as a one-pixel image.
wallpaper="$HOME/Pictures/wallpaper.jpg"
if [ -f "$wallpaper" ] && command -v feh >/dev/null; then
    feh --no-fehbg --bg-fill "$wallpaper"
elif command -v feh >/dev/null && command -v convert >/dev/null; then
    background=$(mktemp --suffix=.png)
    convert -size 1x1 xc:"#1d2021" "$background" && feh --no-fehbg --bg-tile "$background"
    rm -f "$background"
else
    xsetroot -solid "#1d2021"
fi

# Compositor, so windows with transparent parts (GTK menus, tooltips) are
# drawn correctly instead of with black corners.
# On a real screen, also draw with the GPU and without tearing. Remote
# desktops usually have no OpenGL, so they get picom's defaults (CPU, no vsync).
# These flags override backend/vsync in picom.conf.
# In some VMs (VirtualBox) Xlib inside picom prints "ignoring invalid
# extension event" twice a second; that line is left out of this log.
picom_filter() { grep --line-buffered -v 'Xlib: *ignoring invalid extension event' >&2; }
if [ "$profile" = remote ]; then
    run picom 2> >(picom_filter)
else
    run picom --backend glx --vsync 2> >(picom_filter)
fi

# --- Physical machines ---------------------------------------------------

if [ "$profile" = laptop ] || [ "$profile" = desktop ]; then
    # Always keep a display enabled when monitors are (un)plugged
    "$scripts/display-daemon.sh" &
    run nm-applet
fi

# --- Laptops -------------------------------------------------------------

if [ "$profile" = laptop ]; then
    run blueman-applet
    # Brightness keys, lid close, suspend. Configure with xfce4-power-manager-settings
    run xfce4-power-manager
fi
