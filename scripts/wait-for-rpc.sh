#!/bin/sh
# A running container is not necessarily ready to answer authenticated RPC.
set -eu

container=${1:?container name required}
url=${2:?RPC URL required}

diagnostics() {
    docker inspect --format 'status={{.State.Status}} exit={{.State.ExitCode}} error={{.State.Error}}' "$container" >&2 || true
    docker logs --tail 100 "$container" >&2 || true
}

attempt=1
while [ "$attempt" -le 15 ]; do
    if ! running=$(docker inspect --format '{{.State.Running}}' "$container") || [ "$running" != true ]; then
        echo "Smoke container is no longer running." >&2
        diagnostics
        exit 1
    fi

    if response=$(curl --connect-timeout 2 --max-time 5 -fsS \
        -H 'Content-Type: application/json' \
        -d '{"jsonrpc":"2.0","id":"test","method":"aria2.getVersion","params":["token:test-only"]}' "$url") &&
        version=$(printf '%s' "$response" | jq -er '.result.version | strings | select(length > 0)'); then
        printf 'aria2 RPC ready (version %s).\n' "$version"
        exit 0
    fi

    printf 'RPC not ready (attempt %s/15).\n' "$attempt" >&2
    if [ "$attempt" -lt 15 ]; then
        sleep 2
    fi
    attempt=$((attempt + 1))
done

echo 'Authenticated RPC did not become ready within 15 attempts.' >&2
diagnostics
exit 1
