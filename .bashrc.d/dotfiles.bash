# New machine setup
#
# 1. Pull the dotfiles (checkout fails until conflicting files are moved away):
#      cd $HOME
#      git clone --bare https://github.com/sefenub/dotfiles.git .dotfiles
#      alias config='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
#      config config --local status.showUntrackedFiles no
#      config checkout
#
# 2. Load ~/.bashrc.d from ~/.bashrc. ~/.bashrc is not tracked: Fedora's default
#    already does this, Debian/Ubuntu/Mint's doesn't. Safe to run on either:
#      grep -q 'bashrc\.d' ~/.bashrc || cat >> ~/.bashrc <<'EOF'
#
#      for rc in ~/.bashrc.d/*.bash; do
#          [ -r "$rc" ] && . "$rc"
#      done
#      unset rc
#      EOF
#    (drop the leading "#      " when pasting; EOF must start its line)
#
# 3. Open a new shell, then:
#      install bat fzf fd-find timg tmux zoxide
#      git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

alias config='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'

### Miscellaneous configuration

# Debian/Ubuntu/Mint install bat as "batcat"
if command -v bat >/dev/null; then
    export PAGER='bat --paging=always'
    export MANPAGER="$PAGER"
elif command -v batcat >/dev/null; then
    alias bat=batcat
    export PAGER='batcat --paging=always'
    export MANPAGER="$PAGER"
fi
