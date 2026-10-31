#!/usr/bin/env bash
# Install a folder made by fetch-offline-bundle.sh into ~/.local (no sudo).
# Each part is optional: whatever files are in the folder get installed.
#
# Usage: ./install-bundle.sh [bundle-dir]   (default: the folder of this script)
#
# Same rule as everything else installed by hand (see docs/SETUP.md): the
# place the program's own installer uses, otherwise single-file programs in
# ~/.local/bin and folders in ~/.local/opt/<name> with a link in ~/.local/bin.
#
# Installs to:
#   ~/.pixi/bin                             pixi (where pixi's installer puts it)
#   ~/.local/opt/nvim                       Neovim
#   ~/.local/opt/Fiji                       Fiji
#   ~/.local/bin                            links to nvim and fiji, and the
#                                           single-file fzf, glow,
#                                           yazi, ya, starship, tree-sitter, uv, uvx
#   ~/.config/yazi/plugins/git.yazi         yazi's git plugin
#   ~/.local/share/fonts/JetBrainsMono      font
#   ~/.local/share/nvim                     Neovim plugins, parser sources, and
#                                           the parsers, built here (needs a
#                                           C compiler and ~/.config/nvim)

set -euo pipefail

bundle=$(cd "${1:-$(dirname "$0")}" && pwd)
bin="$HOME/.local/bin"
mkdir -p "$bin" "$HOME/.local/opt"
cd "$bundle"

have() { [ -f "$1" ] && echo "==> $1"; }

if have nvim-linux-x86_64.tar.gz; then
    rm -rf "$HOME/.local/opt/nvim"
    mkdir -p "$HOME/.local/opt/nvim"
    tar xzf nvim-linux-x86_64.tar.gz --strip-components=1 -C "$HOME/.local/opt/nvim"
    ln -sf "$HOME/.local/opt/nvim/bin/nvim" "$bin/nvim"
fi

if have fzf-linux_amd64.tar.gz; then
    tar xzf fzf-linux_amd64.tar.gz -C "$bin" fzf
fi

if have glow-linux_x86_64.tar.gz; then
    # (inside a folder named after the version)
    tar xzf glow-linux_x86_64.tar.gz -C "$bin" --strip-components=1 --wildcards '*/glow'
fi

if have yazi-linux-musl.zip; then
    if command -v unzip >/dev/null; then
        # (-j: no folder; the zip has a folder named after the version)
        unzip -joq yazi-linux-musl.zip '*/yazi' '*/ya' -d "$bin"
    else
        echo "    unzip missing (sudo apt install unzip), yazi not installed."
    fi
fi

if have yazi-git-plugin.tar.gz; then
    # (the folder git.yazi; yazi loads plugins from here)
    mkdir -p "$HOME/.config/yazi/plugins"
    rm -rf "$HOME/.config/yazi/plugins/git.yazi"
    tar xzf yazi-git-plugin.tar.gz -C "$HOME/.config/yazi/plugins"
fi

if have starship.tar.gz; then
    tar xzf starship.tar.gz -C "$bin" starship
fi

if have tree-sitter-linux-x64.gz; then
    # Used by nvim to build the treesitter parsers (below, and :TSUpdate)
    gunzip -c tree-sitter-linux-x64.gz >"$bin/tree-sitter"
    chmod +x "$bin/tree-sitter"
fi

if have uv.tar.gz; then
    tar xzf uv.tar.gz --strip-components=1 -C "$bin"
fi

if have pixi.tar.gz; then
    # Where pixi's own installer puts it (on PATH via config.fish / .bashrc)
    mkdir -p "$HOME/.pixi/bin"
    tar xzf pixi.tar.gz -C "$HOME/.pixi/bin" pixi
fi

if have fiji-linux64.zip; then
    # Fiji updates itself inside its folder (plugins too), so keep the old
    # one, as Fiji.bak (replacing the backup from the time before)
    fiji="$HOME/.local/opt/Fiji"
    if [ -d "$fiji" ]; then
        echo "    Moving the old $fiji to $fiji.bak"
        rm -rf "$fiji.bak"
        mv "$fiji" "$fiji.bak"
    fi
    if command -v unzip >/dev/null; then
        # (creates the folder Fiji/)
        unzip -q fiji-linux64.zip -d "$HOME/.local/opt"
        ln -sf "$fiji/fiji-linux-x64" "$bin/fiji"
    else
        echo "    unzip missing (sudo apt install unzip), Fiji not installed."
    fi
fi

if have JetBrainsMono.tar.xz; then
    fonts="$HOME/.local/share/fonts/JetBrainsMono"
    mkdir -p "$fonts"
    tar xJf JetBrainsMono.tar.xz -C "$fonts"
    fc-cache -f "$fonts"
fi

if have nvim-data.tar.gz; then
    # Keep the old one as nvim.bak (replacing the backup from the time before)
    data="$HOME/.local/share/nvim"
    if [ -d "$data" ]; then
        echo "    Moving the old $data to $data.bak"
        rm -rf "$data.bak"
        mv "$data" "$data.bak"
    fi
    tar xzf nvim-data.tar.gz -C "$HOME/.local/share"
fi

export PATH="$bin:$HOME/.pixi/bin:$PATH"

# Treesitter parsers: build them here from the bundled source code, so they
# match this machine. The nvim config (plugins/treesitter.lua) finds the
# sources in ~/.local/share/nvim/parser-sources. If building fails, nvim
# still works, with simpler highlighting; retry later with :TSUpdate.
if have parser-sources.tar.gz; then
    rm -rf "$HOME/.local/share/nvim/parser-sources"
    mkdir -p "$HOME/.local/share/nvim"
    tar xzf parser-sources.tar.gz -C "$HOME/.local/share/nvim"

    if ! command -v cc >/dev/null; then
        echo "    No C compiler (cc), parsers not built. Install build-essential, then run this again."
    elif ! command -v tree-sitter >/dev/null || ! command -v nvim >/dev/null; then
        echo "    tree-sitter or nvim missing, parsers not built."
    elif [ ! -f "$HOME/.config/nvim/init.lua" ]; then
        echo "    No nvim config yet, parsers not built. Run copy_to_home.py, then this again."
    else
        # (The nvim config limits the compiler's memory use, see
        # plugins/treesitter.lua)
        echo "    Building parsers (takes a minute)..."
        nvim --headless \
            "+lua require('nvim-treesitter').install(require('config.parsers')):wait(600000)" +qa \
            || echo "    Some parsers failed to build; see :checkhealth nvim-treesitter"
        echo
        echo "    $(ls "$HOME/.local/share/nvim/site/parser/"*.so 2>/dev/null | wc -l) parsers installed"
    fi
fi

echo
echo "Done. Make sure $bin is on PATH (log out and in again if it was just created)."
# (first line with a number: yazi starts with its name on a line of its own)
for cmd in nvim fzf glow yazi starship tree-sitter uv pixi; do
    if command -v "$cmd" >/dev/null; then
        printf '  %-12s %s\n' "$cmd" "$("$cmd" --version 2>/dev/null | grep -m1 '[0-9]' | sed 's/^ *//')"
    fi
done
# (Fiji is a GUI program: only check that it is there)
if command -v fiji >/dev/null; then
    printf '  %-12s %s\n' fiji "$(command -v fiji)"
fi
