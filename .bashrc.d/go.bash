# Fedora's layout; elsewhere go finds its own GOROOT
if [ -d /usr/lib/golang ]; then
    export GOROOT=/usr/lib/golang
    export PATH="$GOROOT/bin:$PATH"
fi
