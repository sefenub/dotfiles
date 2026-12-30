#!/usr/bin/env bash
# Any machine: shell tools, prompt, tmux plugins.
. "$(dirname "$(readlink -f "$0")")/lib.bash"

info "Packages"
pkg curl unzip git git-lfs tmux ripgrep fd-find fzf bat zoxide jq tree htop btop \
    rclone timg xclip wl-clipboard

# gh: GitHub from the terminal (PRs, issues, auth). Fedora packages it; apt uses
# GitHub's own repo.
# https://github.com/cli/cli/blob/trunk/docs/install_linux.md
info "GitHub CLI"
if ! have gh; then
    if [ "$PM" = apt ] && ! apt_has gh; then
        apt_repo github-cli https://cli.github.com/packages/githubcli-archive-keyring.gpg \
            https://cli.github.com/packages stable main
    fi
    pkg gh
fi

# starship: the shell prompt, configured in ~/.config/starship.toml. Vendor script,
# installs to /usr/local/bin.
# https://starship.rs/guide/
info "starship"
have starship || run sh -c 'curl -fsSL https://starship.rs/install.sh | sh'

# uv: Python package/tool manager, provides uvx. Vendor script, installs to
# ~/.local/bin.
# https://docs.astral.sh/uv/getting-started/installation/
info "uv (needed by the recent alias)"
have uv || run sh -c 'curl -LsSf https://astral.sh/uv/install.sh | UV_NO_MODIFY_PATH=1 sh'

# tpm: installs the plugins listed in ~/.tmux.conf. Just a git clone.
# https://github.com/tmux-plugins/tpm
info "tmux plugin manager"
[ -d ~/.tmux/plugins/tpm ] ||
    run git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

info "Done. By hand: gh auth login; in tmux, prefix + I to install plugins"
