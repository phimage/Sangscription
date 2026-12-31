#!/bin/sh
# Start the built server and check that it answers. Needs ./sangscription, models/, ffmpeg and curl.
set -eu
cd "$(dirname "$0")/.."
port=${PORT:-8799}
url=http://127.0.0.1:$port
tmp=$(mktemp -d)
./sangscription --port "$port" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -rf "$tmp"' EXIT
tries=0
until curl -fs "$url/health" >/dev/null 2>&1; do
    tries=$((tries + 1))
    if [ "$tries" -ge 60 ]; then echo "server did not start" >&2; exit 1; fi
    sleep 1
done
ffmpeg -nostdin -v error -f lavfi -i "sine=frequency=440:duration=2" "$tmp/tone.wav"
reply=$(curl -fsS "$url/v1/audio/transcriptions" -F "file=@$tmp/tone.wav" -F language=en -F response_format=verbose_json)
echo "$reply"
case $reply in *'"task":"transcribe"'*'"language":"en"'*) ;; *) echo "unexpected reply" >&2; exit 1 ;; esac
code=$(curl -s -o /dev/null -w '%{http_code}' "$url/v1/audio/transcriptions" -F model=x)
[ "$code" = 400 ] || { echo "expected 400, got $code" >&2; exit 1; }
echo "smoke test passed"
