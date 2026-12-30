# Shared helpers, sourced by the other scripts here (aliases don't work in scripts).
# DRY_RUN=1 prints what would change instead of doing it.
set -euo pipefail

have() { command -v "$1" >/dev/null 2>&1; }
info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
run()  { if [ -n "${DRY_RUN:-}" ]; then echo "+ $*"; else "$@"; fi; }

if have dnf; then PM=dnf
elif have apt-get; then PM=apt
else echo "Unsupported distro: need dnf or apt" >&2; exit 1
fi

[ "$(uname -m)" = x86_64 ] || { echo "These scripts only handle x86_64" >&2; exit 1; }

# Ubuntu release name; Mint reports its own as VERSION_CODENAME
ubuntu_codename() { ( . /etc/os-release; echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}" ); }

# True if apt can already install the package
# (no pipe: grep -q closing it early would count as failure under pipefail)
apt_has() { grep -q 'Candidate: [^(]' <<<"$(LC_ALL=C apt-cache policy "$1")"; }

# pkg NAME...  install packages, warning about (not failing on) unknown ones
pkg() {
    if [ "$PM" = dnf ]; then
        run sudo dnf install --skip-unavailable "$@"
        return
    fi
    local p todo=()
    for p in "$@"; do
        if [ "$(dpkg-query -W -f='${db:Status-Status}' "$p" 2>/dev/null)" = installed ]; then continue
        elif apt_has "$p"; then todo+=("$p")
        else warn "no apt package: $p"
        fi
    done
    if [ ${#todo[@]} -gt 0 ]; then run sudo apt-get install "${todo[@]}"; fi
}

# apt_repo NAME KEY_URL URL SUITE COMPONENT
apt_repo() {
    local key ext=gpg tmp
    tmp=$(mktemp)
    curl -fsSL "$2" -o "$tmp"
    if grep -q 'BEGIN PGP' "$tmp"; then ext=asc; fi
    key=/etc/apt/keyrings/$1.$ext
    run sudo install -D -m 644 "$tmp" "$key"
    rm -f "$tmp"
    echo "deb [arch=amd64 signed-by=$key] $3 $4 $5" > "${tmp}.list"
    run sudo install -m 644 "${tmp}.list" "/etc/apt/sources.list.d/$1.list"
    rm -f "${tmp}.list"
    run sudo apt-get update
}
