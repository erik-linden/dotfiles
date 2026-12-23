# Notes

Constraints, decisions that still apply, open questions and ideas. History is
in the git log.

## Constraints

* All machines run Ubuntu 24.04, and all of these are supported:
  * A machine **without internet**, used **over ThinLinc**: one screen, no
    wifi/bluetooth/battery. It has internal apt and pip mirrors, which lag a
    bit and sometimes lack dependencies; other files are copied in by hand.
  * Desktops and laptops **with internet**.
* Nothing "offline only" in the configs; docs/SETUP.md marks the offline steps.
* Configs **degrade gracefully** when a program is missing.
* The repo is public: no internal URLs, host names or credentials. Use
  `<placeholders>` in the docs.
* PyCharm uses the **Eclipse keymap** (lots of `Alt+Shift+<letter>`), so i3
  must not grab more of those.
* **ThinLinc runs in a window**, where it does not send `Super` or `Alt+Tab`
  to Linux (only full screen does). So `Super` is a bonus, and daily things
  need `Alt` bindings. The Windows side is locked down and can't remap keys,
  and Linux-side remaps (caps lock, §) have no effect there.
* Not wanted: key repeat tweaks, fixed workspaces per app, idle locking,
  desktop effects (shadows, fading, transparency, gaps), Gruvbox in PyCharm,
  global tool configs (ruff, black...; settings belong in each project).

## Decisions

### Key bindings

* Habits, strongest first: i3, vim, tmux. Don't move the daily keys: i3
  terminal, splits, focus/move, workspaces, close, tabbed/split, parent,
  system menu, rofi; fish `Tab`/`Up`/`Ctrl+r`/`Ctrl+t`; vim `jk`, `,w`, `,f`,
  `,Enter`, `Ctrl+n`, `Ctrl+p`.
* Window keys share letters in i3, tmux and nvim; only the prefix differs.
  Plain = focus, Shift = move, `r` = resize mode, `Esc` leaves every mode.

### Desktop

* picom has no effects; it only runs so that GTK windows with transparent
  parts aren't drawn with black corners.
* Idle locking stays off with `xset s off -dpms`: DPMS also triggers
  xss-lock. The screen still locks before suspend.
* `workspace-names.py` instead of i3wsr, which can only show raw window
  classes or whole titles.
* Qt apps get their dark colors from qt5ct, since Qt only follows the GTK
  theme on GNOME-like desktops. GTK4 apps need `i3-portals.conf`.
* Chrome and the Claude app need `--password-store=gnome-libsecret`: they
  don't recognize the keyring under i3.
* `for_window [all] border` is there because Electron apps ask for no border.

### Terminal and editor

* fish is not the login shell (fish recommends against it); kitty and tmux
  start it.
* Terminal programs use the terminal's named colors, so changing the theme
  mostly means changing kitty.conf. Exceptions: delta's diff tints, tmux's
  status bar, glow's code colors.
* delta can't read diffs under `--graph`, so `git lg`/`ll` use diff-highlight.
* nvim doesn't use the system clipboard by default, or every delete would end
  up in CopyQ. Swap files are on, because kitty closes windows without asking.
* `LESS=-FRXS`: with `-X` the mouse wheel scrolls kitty's scrollback, not the
  text in less.

### Installing

* apt first, then the program's own installer. Everything not from apt is
  installed per user, without sudo, except i3lock-color, which needs PAM.
* Installers must not edit the shell config, since the dotfiles already set
  `PATH`.
* Treesitter parsers are built on the target machine, from bundled sources
  when offline. gcc needs ~4.7 GB of RAM for the gitcommit parser without
  `-Wno-uninitialized` (set in plugins/treesitter.lua).
* Rust without internet comes from apt, since rustup can't download
  toolchains there.
* Files that programs rewrite themselves aren't tracked: btop.conf,
  kdiff3rc, glow.yml, fish_variables, mimeapps.list. docs/SETUP.md has
  one-time commands for the settings that matter.
* `copy_to_home.py` never deletes; remove retired configs by hand.

## Open questions

* **Not tested:** the laptop profile, and the offline bundle since glow and
  yazi were added to it.
* **Move i3 to `Super`?** It would free `Alt` for PyCharm, fish and nvim, but
  costs muscle memory and only works over ThinLinc in full screen. ThinLinc's
  setting for sending system keys caused problems with the mouse back button.
  Staying on `Alt` is reasonable.

## Ideas

* **vim-tmux-navigator**: `Ctrl+h/j/k/l` across nvim splits and tmux panes.
  Costs `Ctrl+l` (clear screen) in the shell.
* **eza**: `ls` with icons and git status (apt).
* **lazygit** in a tmux popup or nvim float.
* **autorandr** instead of the custom display daemon on laptops.
* polybar: show the machine profile, or CPU temperature on the laptop.
* nvim plugins:
  * **mini.nvim**: `mini.surround`, `mini.ai`, `mini.pairs`
  * **diffview.nvim**: branch review, file history, 3-way merge
  * **flash.nvim**: jump anywhere on screen
  * **trouble.nvim**: nicer lists of diagnostics and references
  * **oil.nvim**: edit directories like text
  * **nvim-dap** + **nvim-dap-python**: debugger
  * **neotest** + **neotest-python**: run pytest from nvim
  * **todo-comments.nvim**: highlight and list TODO/FIXME
  * **snacks.nvim**: folke's collection of small tools
