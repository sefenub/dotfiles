# Package manager: this file loads first, so use `install`/`remove` everywhere else
if command -v dnf >/dev/null; then
    alias install='sudo dnf install'
    alias remove='sudo dnf remove'
elif command -v apt >/dev/null; then
    alias install='sudo apt install'
    alias remove='sudo apt remove'
fi

alias xclip='xclip -selection clipboard'

alias recent='uvx recent'
alias timg='timg -pk'

extract () {
     if [ -f $1 ] ; then
         case $1 in
             *.tar.bz2)   tar xjf $1     ;;
             *.tar.gz)    tar xzf $1     ;;
             *.bz2)       bunzip2 $1     ;;
             *.rar)       rar x $1       ;;
             *.gz)        gunzip $1      ;;
             *.tar)       tar xf $1      ;;
             *.tbz2)      tar xjf $1     ;;
             *.tgz)       tar xzf $1     ;;
             *.zip)       unzip $1       ;;
             *.Z)         uncompress $1  ;;
             *.7z)        7z x $1    ;;
             *)           echo "'$1' cannot be extracted via extract()" ;;
         esac
     else
         echo "'$1' is not a valid file"
     fi
}

alias open=xdg-open

alias keepawake='systemd-inhibit --what=sleep:idle:handle-lid-switch --why="keep awake" sleep infinity'

alias tf=terraform
alias kb=kubectl
command -v starship >/dev/null && eval "$(starship init bash)"
[ -x "$HOME/.local/bin/mise" ] && eval "$("$HOME/.local/bin/mise" activate bash)"

alias klingle='systemctl --user mask --now gvfs-mtp-volume-monitor.service'
