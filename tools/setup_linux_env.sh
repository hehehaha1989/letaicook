#!/usr/bin/env bash
set -euo pipefail

LOCAL_OPT="${HOME}/.local/opt"
LOCAL_BIN="${HOME}/.local/bin"
mkdir -p "${LOCAL_OPT}" "${LOCAL_BIN}"

# 1. Install Godot 4.8-stable (Linux x86_64)
GODOT_DIR="${LOCAL_OPT}/godot-4.8"
GODOT_BIN="${GODOT_DIR}/Godot_v4.8-stable_linux.x86_64"
if [ ! -x "${GODOT_BIN}" ]; then
  curl -fsSL "https://github.com/godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip" -o /tmp/godot.zip
  mkdir -p "${GODOT_DIR}"
  unzip -q -o /tmp/godot.zip -d "${GODOT_DIR}"
  chmod +x "${GODOT_BIN}"
  rm -f /tmp/godot.zip
fi
ln -sfn "${GODOT_BIN}" "${LOCAL_BIN}/godot"

# 2. Install Blender 4.4.3 (Linux x86_64)
BLENDER_DIR="${LOCAL_OPT}/blender-4.4.3"
BLENDER_BIN="${BLENDER_DIR}/blender"
if [ ! -x "${BLENDER_BIN}" ]; then
  curl -fsSL "https://download.blender.org/release/Blender4.4/blender-4.4.3-linux-x64.tar.xz" -o /tmp/blender.tar.xz
  mkdir -p "${BLENDER_DIR}"
  tar -xf /tmp/blender.tar.xz -C "${BLENDER_DIR}" --strip-components=1
  rm -f /tmp/blender.tar.xz
fi
ln -sfn "${BLENDER_BIN}" "${LOCAL_BIN}/blender"

# 3. Ensure non-interactive shells inherit PATH
sed -i '/case \$- in/,/esac/d' "${HOME}/.bashrc" 2>/dev/null || true
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "${HOME}/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "${HOME}/.bashrc"
export PATH="${LOCAL_BIN}:${PATH}"

# 4. Warm up Godot asset import cache
godot --headless --path game --import --quit
