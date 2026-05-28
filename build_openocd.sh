#!/bin/bash
# ============================================================
#  Build & install Nuvoton OpenOCD with Nu-Link support
#  Run this script from anywhere, e.g.:
#    bash build_openocd.sh
#
#  On first run it clones the Nuvoton OpenOCD fork automatically.
#  On subsequent runs it updates the clone and rebuilds.
# ============================================================
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$SCRIPT_DIR/openocd-nuvoton-src"
INSTALL_PREFIX="/usr/local"
NUVOTON_OPENOCD_REPO="https://github.com/OpenNuvoton/OpenOCD-Nuvoton.git"

echo "=== Step 1: Install build dependencies ==="
sudo apt install -y \
    git \
    libhidapi-dev \
    libusb-1.0-0-dev \
    libtool \
    pkg-config \
    autoconf \
    automake \
    texinfo \
    build-essential

echo ""
echo "=== Step 2: Clone / update Nuvoton OpenOCD source ==="
if [ -d "$SRC_DIR/.git" ]; then
    echo "  Source already exists — pulling latest..."
    git -C "$SRC_DIR" pull --ff-only
else
    echo "  Cloning $NUVOTON_OPENOCD_REPO ..."
    git clone --depth=1 "$NUVOTON_OPENOCD_REPO" "$SRC_DIR"
fi

echo ""
echo "=== Step 3: Bootstrap OpenOCD build system ==="
cd "$SRC_DIR"
./bootstrap

echo ""
echo "=== Step 4: Configure (enable Nu-Link HID interface) ==="
./configure \
    --prefix="$INSTALL_PREFIX" \
    --enable-nulink \
    --disable-doxygen-html \
    --disable-doxygen-pdf

echo ""
echo "=== Step 5: Compile (this takes 2-5 minutes) ==="
make -j"$(nproc)"

echo ""
echo "=== Step 6: Install to $INSTALL_PREFIX ==="
sudo make install

echo ""
echo "=== Step 7: Install udev rules for Nu-Link USB access ==="
sudo cp "$SCRIPT_DIR/openocd/99-nulink.rules" /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger
sudo usermod -aG plugdev "$USER"

echo ""
echo "==========================================="
echo "  Done! OpenOCD installed:"
openocd --version 2>&1 | head -1
echo ""
echo "  Test connection (plug in your Nu-Link Pro first):"
echo "  lsusb | grep 0416"
echo ""
echo "  Then flash with:  make flash"
echo ""
echo "  ⚠️  Log out and back in for plugdev group to take effect"
echo "==========================================="
