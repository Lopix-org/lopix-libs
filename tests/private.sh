#!/bin/sh
set -eu
unset DISPLAY XAUTHORITY
server=$1
client=$2
test -x "$server" || { echo "Set SERVER to an existing lopix-server executable" >&2; exit 1; }
dir=$(mktemp -d "$PWD/build/display.XXXXXXXX")
pid=
cleanup() {
    if [ -n "$pid" ]; then
        kill "$pid" 2>/dev/null || :
        wait "$pid" 2>/dev/null || :
    fi
    rm -rf "$dir"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
n=$((1000 + $$ % 20000))
while test -e "/tmp/.X11-unix/X$n" || test -e "/tmp/.X$n-lock"; do n=$((n+1)); done
export HOME="$dir" XDG_CONFIG_HOME="$dir" XDG_CACHE_HOME="$dir"
"$server" ":$n" --headless --software --width 1024 --height 768 --no-reset \
    --auth-out "$dir/auth" >"$dir/log" 2>&1 &
pid=$!
i=0
until test -s "$dir/auth" && test -S "/tmp/.X11-unix/X$n"; do
    if ! kill -0 "$pid" 2>/dev/null || test "$i" -ge 200; then cat "$dir/log"; exit 1; fi
    sleep 0.025
    i=$((i+1))
done
LOPIX_PRIVATE_FIXTURE=1 DISPLAY=":$n" XAUTHORITY="$dir/auth" timeout 15 "$client" || { cat "$dir/log"; exit 1; }
