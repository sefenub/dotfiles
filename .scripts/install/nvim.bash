#!/usr/bin/env bash
# Latest stable nvim in /opt (distro packages can be too old for the config),
# plus the tree-sitter CLI that nvim-treesitter needs to build parsers.
# Skips what exists; pass --update to replace both with the latest release.
. "$(dirname "$(readlink -f "$0")")/lib.bash"

update=
if [ "${1:-}" = --update ]; then update=1; fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

info "Build tools and clipboard"
pkg curl git gcc make unzip ripgrep xclip wl-clipboard
# Mason installs black and clang-format into a venv; Debian/Ubuntu split that out
if [ "$PM" = apt ]; then pkg python3-venv; fi

# nvim: release tarball unpacked to /opt and symlinked into /usr/local/bin.
# https://github.com/neovim/neovim/blob/master/INSTALL.md
info "nvim"
if [ -n "$update" ] || ! have nvim; then
    name=nvim-linux-x86_64
    run curl -fL "https://github.com/neovim/neovim/releases/latest/download/$name.tar.gz" -o "$tmp/nvim.tar.gz"
    run tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"
    # Only remove the old copy once the new one has unpacked and runs
    run "$tmp/$name/bin/nvim" --version
    run sudo rm -rf "/opt/$name"
    run sudo cp -r "$tmp/$name" /opt/
    run sudo ln -sfn "/opt/$name/bin/nvim" /usr/local/bin/nvim
fi

# tree-sitter: compiles the syntax parsers nvim-treesitter downloads. Single binary
# from GitHub releases.
# https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md
# https://github.com/nvim-treesitter/nvim-treesitter
info "tree-sitter CLI"
if [ -n "$update" ] || ! have tree-sitter; then
    run curl -fL https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz -o "$tmp/tree-sitter.gz"
    run gunzip "$tmp/tree-sitter.gz"
    run sudo install -m 755 "$tmp/tree-sitter" /usr/local/bin/tree-sitter
fi

info "Done. Open nvim: plugins, language servers and parsers install themselves"
