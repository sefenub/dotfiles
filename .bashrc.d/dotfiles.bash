# # Pulling dotfiles with git
# cd $HOME
# git clone --bare https://github.com/sefenub/dotfiles.git .dotfiles
# alias config='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
# config config --local status.showUntrackedFiles no
# config checkout
# # Checkout will fail unless conflicting files are deleted.

alias config='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'

### Miscellaneous configuration

export PAGER='bat --paging=always'
export MANPAGER='bat --paging=always'
