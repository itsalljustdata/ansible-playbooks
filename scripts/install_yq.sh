#!/bin/bash
# Install yq if not already installed
set -e
if [ "$(command -v yq 2>/dev/null)" == "" ]; then
    echo "[INFO] : Installing 'yq'"
    this_arch=$(uname -m)
    case "$this_arch" in
        x86_64|amd64) this_arch=amd64 ;;
        aarch64|arm64) this_arch=arm64 ;;
        *) echo "[ERROR] : Unsupported yq architecture: $this_arch" 1>&2; exit 1 ;;
    esac
    yqPath=/usr/local/bin/yq
    yqURL=https://github.com/mikefarah/yq/releases/latest/download/yq_linux_${this_arch}
    echo "[INFO] : Downloading from '$yqURL'..."
    wget --quiet -O "$yqPath" "$yqURL"
    chmod +x "$yqPath"
fi
echo "[INFO] : $(yq --version)"