#!/bin/sh
# Fetch tinyasr, build its static library and unpack models.
#   scripts/setup.sh                 English/Russian/Ukrainian + French/German
#   scripts/setup.sh en-fa ja zh     the packs you name (see vendor/tinyasr/models)
set -eu
cd "$(dirname "$0")/.."
# The tinyasr commit this code was written against.
TINYASR_REV=c2e03f26442ab2e4b9e14c3919a85eede2f86d84
if [ ! -d vendor/tinyasr ]; then
    git init -q vendor/tinyasr
    git -C vendor/tinyasr fetch -q --depth 1 https://github.com/dkaraush/tinyasr "$TINYASR_REV"
    git -C vendor/tinyasr checkout -q FETCH_HEAD
fi
(cd vendor/tinyasr && cargo build --release --features c-api)
mkdir -p models
[ $# -gt 0 ] || set -- en-ru-uk fr-de
for name in "$@"; do
    gunzip -c "vendor/tinyasr/models/$name.tzf.gz" > "models/$name.tzf"
done
for name in silero_vad.onnx tinylid.bin tinypar.tpar; do
    gunzip -c "vendor/tinyasr/models/$name.gz" > "models/$name"
done
