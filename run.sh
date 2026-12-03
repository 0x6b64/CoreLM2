#!/usr/bin/env bash
# Build and run CoreLM inside the Docker dev container.
#
# Usage: ./run.sh [debug|release] [-- args for hello...]

set -euo pipefail

cd "$(dirname "$0")"

preset="debug"
if [[ $# -gt 0 && "$1" != "--" ]]; then
  preset="$1"
  shift
fi
if [[ "$preset" != "debug" && "$preset" != "release" ]]; then
  echo "error: unknown preset '$preset' (expected 'debug' or 'release')" >&2
  echo "usage: $0 [debug|release] [-- args for hello...]" >&2
  exit 1
fi
if [[ $# -gt 0 && "$1" == "--" ]]; then
  shift
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "error: docker is not installed. See README.md, section 1." >&2
  exit 1
fi
docker_path="$(command -v docker)"
if [[ "$docker_path" == /snap/* && "$PWD/" != "$HOME/"* ]]; then
  echo "error: Docker is installed as a Snap, which can only access files under $HOME," >&2
  echo "       but this project is in $PWD." >&2
  echo "       Fix: install Docker from Docker's apt repository (README.md, section 1)," >&2
  echo "       or move the project somewhere under $HOME." >&2
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "error: the 'docker compose' plugin is not available. See README.md, section 7." >&2
  exit 1
fi

# Step 1: record the host user's IDs, only if .env is missing or out of date.
expected_env="HOST_UID=$(id -u)
HOST_GID=$(id -g)"
env_changed=false
if [[ ! -f .env ]] || [[ "$(grep -E '^HOST_(UID|GID)=' .env)" != "$expected_env" ]]; then
  echo "==> Writing .env with your user and group IDs"
  printf '%s\n' "$expected_env" > .env
  env_changed=true
fi

# Step 2: reuse the existing dev container when there is one. Only build and
# create it when it doesn't exist yet, or when .env changed (the image bakes in
# the user IDs). After editing the Dockerfile, run `docker compose up -d --build`.
container_id="$(docker compose ps -a -q dev 2>/dev/null || true)"
if [[ "$env_changed" == true || -z "$container_id" ]]; then
  echo "==> Building and starting the dev container"
  docker compose up -d --build
elif [[ "$(docker inspect -f '{{.State.Running}}' "$container_id")" != "true" ]]; then
  echo "==> Starting the existing dev container"
  docker compose start dev
else
  echo "==> Using the running dev container"
fi

# Configure only when the build directory hasn't been set up yet; later builds
# re-run CMake automatically when CMakeLists.txt changes.
if [[ ! -f "build/$preset/CMakeCache.txt" ]]; then
  echo "==> Configuring ($preset)"
  docker compose exec dev cmake --preset "$preset"
fi

echo "==> Building ($preset)"
docker compose exec dev cmake --build --preset "$preset"

echo "==> Running hello"
docker compose exec dev "./build/$preset/hello" "$@"
