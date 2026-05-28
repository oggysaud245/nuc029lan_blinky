#!/bin/bash
# ============================================================
#  Build & install Nuvoton OpenOCD with Nu-Link support
#  Run this script from anywhere, e.g.:
#    bash build_openocd.sh
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/openocd-nuvoton-src"
INSTALL_PREFIX="/usr/local"

echo "=== Step 1: Install build dependencies ==="
sudo apt install -y \
    libhidapi-dev \
    libusb-1.0-0-dev \
    libtool \
    pkg-config \
    autoconf \
    automake \
    texinfo \
    build-essential

echo ""
echo "=== Step 2: Bootstrap OpenOCD build system ==="
cd "$SRC_DIR"
./bootstrap

echo ""
echo "=== Step 3: Configure (enable Nu-Link HID interface) ==="
./configure \
    --prefix="$INSTALL_PREFIX" \
    --enable-nulink \
    --disable-doxygen-html \
    --disable-doxygen-pdf

echo ""
echo "=== Step 4: Compile (this takes 2-5 minutes) ==="
make -j"$(nproc)"

echo ""
echo "=== Step 5: Install to $INSTALL_PREFIX ==="
sudo make install

echo ""
echo "=== Step 6: Install udev rules for Nu-Link USB access ==="
sudo cp "$SCRIPT_DIR/openocd/99-nulink.rules" /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
sudo usermod -aG plugdev "$USER"

echo ""
echo "==========================================="
echo "  Done! OpenOCD installed:"
openocd --version 2>&1 | head -1
echo ""
echo "  Test connection (plug in your NuTiny board first):"
echo "  lsusb | grep 0416"
echo ""
echo "  Then flash with:  make flash"
echo ""
echo "  ⚠️  Log out and back in for plugdev group to take effect"
echo "==========================================="
