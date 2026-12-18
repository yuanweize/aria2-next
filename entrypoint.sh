#!/bin/sh
set -eu
umask 077
mkdir -p /config /downloads
if [ ! -f /config/aria2.conf ]; then
 : "${RPC_SECRET:?Set RPC_SECRET for initial configuration}"
 cat > /config/aria2.conf <<CONF
enable-rpc=true
rpc-listen-all=true
rpc-secret=$RPC_SECRET
dir=/downloads
continue=true
max-concurrent-downloads=5
max-connection-per-server=8
split=8
min-split-size=10M
disk-cache=32M
check-certificate=true
save-session=/config/aria2.session
input-file=/config/aria2.session
save-session-interval=30
CONF
fi
touch /config/aria2.session
exec aria2c --conf-path=/config/aria2.conf "$@"
