#!/bin/sh
set -eu

mkdir -p /proc/fs/nfsd /var/lib/nfs/rpc_pipefs /var/lib/nfs/nfsdcld
mountpoint -q /proc/fs/nfsd || mount -t nfsd nfsd /proc/fs/nfsd
mountpoint -q /var/lib/nfs/rpc_pipefs || mount -t rpc_pipefs rpc_pipefs /var/lib/nfs/rpc_pipefs

rpc.mountd --foreground &
mountd=$!
nfsdcld -F &
nfsdcld=$!

stop() {
    rpc.nfsd 0
    exportfs -a -u
    kill "$mountd" "$nfsdcld" 2>/dev/null || true
    wait
    exit "$1"
}
trap 'stop 0' TERM INT

nfsdcld_watching() {
    for fd in "/proc/$nfsdcld"/fd/*; do
        [ "$(readlink "$fd")" = anon_inode:inotify ] && return 0
    done
    return 1
}
until nfsdcld_watching; do
    kill -0 "$nfsdcld" 2>/dev/null || stop 1
    sleep 0.1
done

exportfs -r -v
rpc.nfsd

# exit if either daemon dies
while kill -0 "$mountd" 2>/dev/null && kill -0 "$nfsdcld" 2>/dev/null; do
    sleep 5 &
    wait $!
done
echo "rpc.mountd or nfsdcld exited" >&2
stop 1
