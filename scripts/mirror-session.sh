#!/bin/bash

set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

CONFIG_FILE="$PROJECT_DIR/config/config.local"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "Configuração não encontrada: $CONFIG_FILE"
    echo "Copie config/config.example para config/config.local."
    exit 1
fi

# shellcheck source=/dev/null
source "$CONFIG_FILE"

SCRCPY_DIR="${SCRCPY_DIR:-$HOME/src/scrcpy}"
SCRCPY="$SCRCPY_DIR/build-client/app/scrcpy"
SERVER="$SCRCPY_DIR/scrcpy-server"

ADB="${ADB:-$(command -v adb || true)}"
PYTHON="${PYTHON:-/usr/bin/python3}"

INPUT_DEVICE="${INPUT_DEVICE:-}"
EXIT_BUTTON_1="${EXIT_BUTTON_1:-316}"
EXIT_BUTTON_2="${EXIT_BUTTON_2:-315}"

VIDEO_BIT_RATE="${VIDEO_BIT_RATE:-8M}"
MAX_SIZE="${MAX_SIZE:-1280}"
MAX_FPS="${MAX_FPS:-30}"

EMULATIONSTATION_SERVICE="${EMULATIONSTATION_SERVICE:-emulationstation.service}"

LOCK="/tmp/pocket-bridge.lock"
HOTKEY_PID=""

exec 9>"$LOCK"

if ! flock -n 9; then
    echo "Pocket Bridge já está em execução."
    exit 1
fi

if [[ -z "$ADB" || ! -x "$ADB" ]]; then
    echo "ADB não encontrado."
    exit 1
fi

if [[ ! -x "$SCRCPY" || ! -f "$SERVER" ]]; then
    echo "Cliente ou servidor scrcpy não encontrado."
    exit 1
fi

if [[ ! -x "$PYTHON" ]]; then
    echo "Python não encontrado: $PYTHON"
    exit 1
fi

if [[ -z "$INPUT_DEVICE" ]]; then
    echo "Dispositivo de entrada não configurado."
    echo "Configure INPUT_DEVICE em config/config.local."
    exit 1
fi

if [[ ! -f "$PROJECT_DIR/scripts/mirror-hotkey.py" ]]; then
    echo "Monitor de controles não encontrado."
    exit 1
fi

# Retorna os dispositivos autorizados e conectados.
authorized_devices() {
    "$ADB" devices | awk 'NR > 1 && $2 == "device" {print $1}'
}

# Verifica se um dispositivo específico está acessível.
device_ready() {
    "$ADB" -s "$SERIAL" get-state 2>/dev/null | grep -qx device
}

# Seleciona o Android.
SERIAL="${ANDROID_SERIAL:-}"

if [[ -z "$SERIAL" ]]; then
    DEVICES="$(authorized_devices)"
    DEVICE_COUNT="$(printf '%s\n' "$DEVICES" | grep -c . || true)"

    if [[ "$DEVICE_COUNT" -ne 1 ]]; then
        echo "É necessário exatamente um dispositivo Android autorizado."
        echo "Dispositivos encontrados: $DEVICE_COUNT"
        echo "Configure ANDROID_SERIAL em config/config.local."
        exit 1
    fi

    SERIAL="$DEVICES"
fi

# Tenta recuperar o servidor ADB se necessário.
if ! device_ready; then
    echo "ADB sem acesso ao dispositivo. Tentando reiniciar servidor como root..."

    sudo -n "$ADB" kill-server >/dev/null 2>&1 || true

    if ! sudo -n "$ADB" start-server; then
        echo "Falha ao iniciar o servidor ADB."
        exit 1
    fi

    for i in {1..5}; do
        if device_ready; then
            break
        fi

        sleep 1
    done
fi

if ! device_ready; then
    echo "Dispositivo Android não encontrado ou não autorizado."
    exit 1
fi

echo "Dispositivo Android conectado via ADB."

# Verifica se o dispositivo de entrada existe.
if [[ ! -e "$INPUT_DEVICE" ]]; then
    echo "Dispositivo de entrada não encontrado: $INPUT_DEVICE"
    exit 1
fi

# Para o frontend.
if ! sudo -n systemctl stop "$EMULATIONSTATION_SERVICE"; then
    echo "Não foi possível parar o EmulationStation."
    exit 1
fi

restore_es() {
    if [[ -n "$HOTKEY_PID" ]]; then
        kill "$HOTKEY_PID" 2>/dev/null || true
        wait "$HOTKEY_PID" 2>/dev/null || true
    fi

    sudo -n systemctl start "$EMULATIONSTATION_SERVICE"
}

trap restore_es EXIT

sleep 2

cd "$SCRCPY_DIR"

SCRCPY_SERVER_PATH="$SERVER" \
"$SCRCPY" \
    --serial "$SERIAL" \
    --video-bit-rate "$VIDEO_BIT_RATE" \
    --max-size "$MAX_SIZE" \
    --max-fps "$MAX_FPS" \
    --gamepad=uhid \
    --fullscreen &

SCRCPY_PID=$!

"$PYTHON" "$PROJECT_DIR/scripts/mirror-hotkey.py" \
    "$SCRCPY_PID" \
    "$INPUT_DEVICE" \
    "$EXIT_BUTTON_1" \
    "$EXIT_BUTTON_2" &

HOTKEY_PID=$!

wait "$SCRCPY_PID"
RESULT=$?

# O encerramento pela combinação de botões é esperado.
if [[ "$RESULT" -eq 143 ]]; then
    RESULT=0
fi

exit "$RESULT"
