#!/bin/bash
#
# Install dependencies for Telink TLSR8258 development
# Run with: ./install_deps.sh
#

set -e

echo "=============================================="
echo "  Telink TLSR8258 Development Setup"
echo "=============================================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    echo -e "${RED}Please do not run as root. Script will use sudo when needed.${NC}"
    exit 1
fi

# Detect package manager
if command -v apt-get &> /dev/null; then
    PKG_MANAGER="apt"
    INSTALL_CMD="sudo apt-get install -y"
elif command -v dnf &> /dev/null; then
    PKG_MANAGER="dnf"
    INSTALL_CMD="sudo dnf install -y"
elif command -v pacman &> /dev/null; then
    PKG_MANAGER="pacman"
    INSTALL_CMD="sudo pacman -S --noconfirm"
else
    echo -e "${RED}Unsupported package manager. Please install dependencies manually.${NC}"
    exit 1
fi

echo -e "${GREEN}Detected package manager: $PKG_MANAGER${NC}"
echo ""

# Update package lists
echo -e "${YELLOW}[1/5] Updating package lists...${NC}"
if [ "$PKG_MANAGER" == "apt" ]; then
    sudo apt-get update
elif [ "$PKG_MANAGER" == "dnf" ]; then
    sudo dnf check-update || true
fi

# Install basic dependencies
echo -e "${YELLOW}[2/5] Installing basic dependencies...${NC}"
if [ "$PKG_MANAGER" == "apt" ]; then
    $INSTALL_CMD build-essential make python3 python3-pip wget tar
elif [ "$PKG_MANAGER" == "dnf" ]; then
    $INSTALL_CMD make gcc python3 python3-pip wget tar
elif [ "$PKG_MANAGER" == "pacman" ]; then
    $INSTALL_CMD base-devel make python python-pip wget tar
fi

# Install Python dependencies
echo -e "${YELLOW}[3/5] Installing Python dependencies...${NC}"
pip3 install --user pyusb

# Install TC32 toolchain
echo -e "${YELLOW}[4/5] Installing TC32 toolchain...${NC}"
TC32_DIR="$HOME/.local/tc32"
TC32_BIN="$TC32_DIR/bin"

if [ -f "$TC32_BIN/tc32-elf-gcc" ]; then
    echo -e "${GREEN}TC32 toolchain already installed at $TC32_DIR${NC}"
else
    echo "Downloading TC32 toolchain..."
    
    # Create directory
    mkdir -p "$TC32_DIR"
    
    # Download toolchain (adjust URL if needed)
    TC32_URL="http://shyboy.oss-cn-shenzhen.aliyuncs.com/readonly/tc32_gcc_v2.0.tar.bz2"
    
    wget -q --show-progress -O /tmp/tc32_gcc.tar.bz2 "$TC32_URL" || {
        echo -e "${RED}Failed to download TC32 toolchain.${NC}"
        echo "Please download manually from Telink website and extract to $TC32_DIR"
        echo "Or check the SDK docs for the correct download link."
    }
    
    if [ -f /tmp/tc32_gcc.tar.bz2 ]; then
        echo "Extracting toolchain..."
        tar -xjf /tmp/tc32_gcc.tar.bz2 -C "$TC32_DIR" --strip-components=1
        rm /tmp/tc32_gcc.tar.bz2
        echo -e "${GREEN}TC32 toolchain installed to $TC32_DIR${NC}"
    fi
fi

# Add to PATH if not already
if ! echo "$PATH" | grep -q "$TC32_BIN"; then
    echo ""
    echo -e "${YELLOW}Adding TC32 to PATH in ~/.bashrc${NC}"
    echo "" >> ~/.bashrc
    echo "# Telink TC32 toolchain" >> ~/.bashrc
    echo "export PATH=\"\$PATH:$TC32_BIN\"" >> ~/.bashrc
    
    # Also add to current session
    export PATH="$PATH:$TC32_BIN"
fi

# Setup udev rules for USB access
echo -e "${YELLOW}[5/5] Setting up udev rules for USB access...${NC}"
UDEV_RULE="/etc/udev/rules.d/99-telink.rules"

if [ -f "$UDEV_RULE" ]; then
    echo -e "${GREEN}udev rules already exist${NC}"
else
    echo 'SUBSYSTEM=="usb", ATTR{idVendor}=="248a", MODE="0666", GROUP="plugdev"' | sudo tee "$UDEV_RULE" > /dev/null
    sudo udevadm control --reload-rules
    sudo udevadm trigger
    echo -e "${GREEN}udev rules installed${NC}"
    
    # Add user to plugdev group
    if ! groups | grep -q plugdev; then
        sudo usermod -a -G plugdev "$USER"
        echo -e "${YELLOW}Added $USER to plugdev group. Please log out and back in.${NC}"
    fi
fi

echo ""
echo "=============================================="
echo -e "${GREEN}  Installation complete!${NC}"
echo "=============================================="
echo ""
echo "Next steps:"
echo "  1. Open a new terminal (or run: source ~/.bashrc)"
echo "  2. Verify TC32: tc32-elf-gcc --version"
echo "  3. Compile: make clean && make"
echo "  4. Flash: make flash"
echo ""
echo -e "${YELLOW}Note: If USB access fails, log out and back in for group changes.${NC}"
echo ""

