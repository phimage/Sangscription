<p align="center"><img src="assets/banner.png" alt="Sangscription: writing in blood" width="720"></p>

# Sangscription

An OpenAI-compatible `/v1/audio/transcriptions` server, written in [Blood](https://blood-lang.org/)
on top of [tinyasr](https://github.com/dkaraush/tinyasr). Speech recognition runs on your machine.

## Install

Prebuilt for macOS 15+ (Apple Silicon) and Linux x86_64 / arm64 (built on Ubuntu 24.04; older
distributions are untested). `ffmpeg` must be on `PATH`.

**Install script** (into `~/.local/bin`):

    curl -fsSL https://raw.githubusercontent.com/phimage/Sangscription/main/install.sh | sh

**Homebrew** (installs `ffmpeg` too):

    brew install phimage/tap/sangscription
    brew services start sangscription    # optional: run in the background
    tail -f "$(brew --prefix)/var/log/sangscription.log"

The first start downloads the speech models (about 80 MB); the log shows the download, then the
server URL.

**By hand:** download the archive for your system from
[Releases](https://github.com/phimage/Sangscription/releases), check it against `SHA256SUMS.txt`,
and put the two programs on your `PATH`. macOS quarantines browser downloads:
`xattr -d com.apple.quarantine sangscription`.

## Run

    sangscription                    # http://127.0.0.1:8000

The first start downloads the en/ru/uk and fr/de models, checksum-verified, unless `--models` is
given. Other languages: `sangscription-models list`, then `sangscription-models en-fa ja zh`, and
restart the server.

## Build from source

Needs Blood 0.0.28 (pre-alpha: later releases may need code changes), Rust, git and Clang.

    scripts/setup.sh                 # tinyasr + models into ./models
    blood build sangscription.main -o sangscription
    ./sangscription

## Options

| Option | Default | |
|---|---|---|
| `--host` | `127.0.0.1` | or `0.0.0.0` |
| `--port` | `8000` | |
| `--models` | see below | folder of unpacked models |
| `--language` | detect | fallback when detection finds no speech or is unavailable |
| `--threads` | `4` | per model |
| `--max-upload-mb` | `25` | |

Without `--models`: `$SANGSCRIPTION_MODELS`, else `./models`, else
`~/.local/share/sangscription/models`.

Set `SANGSCRIPTION_API_KEY` to require `Authorization: Bearer <key>`.

## API

    curl http://127.0.0.1:8000/v1/audio/transcriptions -F file=@audio.mp3 -F model=whisper-1

- `file` (required): audio or video that ffmpeg reads (wav, mp3, m4a, ogg, flac, webm...)
- `language`: a code from `/v1/models`; detected when omitted
- `response_format`: `json` (default), `text`, `srt`, `vtt`, `verbose_json`
- `model`, `prompt`, `temperature`, `timestamp_granularities[]`, `stream`: ignored.
  `verbose_json` always includes both segments and words.

Also `GET /v1/models` and `GET /health`.

With the OpenAI Python client: `OpenAI(base_url="http://127.0.0.1:8000/v1", api_key="unused")`.

## Limits

- One request is processed at a time; others wait, `/health` included.
- No streaming responses.
- Playlist formats are refused, so an upload cannot make ffmpeg read other files.
- Meant for local or trusted networks: Blood and its `http` package are pre-alpha, and there is no TLS.

## Develop

    blood test && blood lint
    scripts/smoke.sh          # starts the built server and calls it

CI runs these on macOS arm64 and Linux x86_64 / arm64. Pushing a `v*` tag publishes a release with
one archive per platform, `install.sh`, checksums and the Homebrew formula (`sangscription.rb`,
to copy into `phimage/homebrew-tap`). Archives hold no models.
There is no Windows build (Blood's Windows support is experimental).

## License

[MIT](LICENSE). [tinyasr](https://github.com/dkaraush/tinyasr), linked into the binary, is Apache-2.0.
