#!/usr/bin/env bash
# Usage: test-service-config.sh <locally built Java, Node.js or .NET service image>
set -euo pipefail

image=${1:?Pass a local service image}
test_dir=$(mktemp -d)
container=""
# shellcheck disable=SC2329 # Invoked by the EXIT trap.
cleanup() {
  if [[ -n "$container" ]]; then docker rm -f "$container" >/dev/null; fi
  rm -rf "$test_dir"
}
trap cleanup EXIT

# Linux cannot pass this much JSON in one environment variable to a process.
python3 - "$test_dir/config.json" <<'PY'
import json
import sys

with open(sys.argv[1], "w") as config:
    json.dump({"name": "file-test", "endpoints": {"http": {"/from-file": ["sleep,1"]}},
               "padding": "x" * (256 * 1024)}, config)
PY

container=$(docker run --pull=never -d -p 127.0.0.1::8080 \
  -e SERVICE_DEFAULT_PORT=8080 -e ASPNETCORE_URLS=http://+:8080 \
  -v "$test_dir/config.json:/config.json:ro" "$image")
if ! address=$(docker port "$container" 8080/tcp); then
  docker logs --tail 15 "$container" >&2
  exit 1
fi
for _ in {1..60}; do
  if curl -fsS --max-time 2 "http://$address/from-file" >/dev/null 2>&1; then exit 0; fi
  if [[ $(docker inspect -f '{{.State.Running}}' "$container") != true ]]; then break; fi
  sleep 1
done
docker logs --tail 15 "$container" >&2
exit 1
