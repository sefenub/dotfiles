# zoxide replaces cd. Must load after starship and mise, so keep this file sorted last
command -v zoxide >/dev/null && eval "$(zoxide init bash --cmd cd)"
