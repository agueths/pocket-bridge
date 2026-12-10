#!/bin/bash

LAUNCHER_PATH="$(readlink -f -- "${BASH_SOURCE[0]}")"
SCRIPT_DIR="$(cd -- "$(dirname -- "$LAUNCHER_PATH")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

RUN_USER="$(id -un)"
RUN_HOME="$HOME"

sudo -n systemd-run \
    --unit=pocket-bridge-session \
    --collect \
    --uid="$RUN_USER" \
    --setenv=HOME="$RUN_HOME" \
    --property=WorkingDirectory="$PROJECT_DIR" \
    "$PROJECT_DIR/scripts/mirror-session.sh"
