#!/bin/bash

# Lofi Wallpaper Integration Setup Script
# Integrates Lofi Alex and Dino wallpapers with time mode and ambient sensing

echo "🎵 Lofi Wallpaper Integration Setup 🎵"
echo "====================================="

# Set up directories and permissions
INSTALL_DIR="/home/kasinadhsarma/Custom"
USER_HOME="/home/$(whoami)"

echo "📁 Setting up directories..."
cd "${INSTALL_DIR}" || exit 1

# Make the Python script executable
chmod +x lofi_manager.py

# Install required Python packages
echo "📦 Installing Python dependencies..."
pip3 install --user psutil || echo "psutil installation failed - optional"

# Install system tools if not present
echo "🔧 Checking system tools..."
if ! command -v feh &> /dev/null && ! command -v nitrogen &> /dev/null; then
    echo "Installing wallpaper tools..."
    sudo apt update
    sudo apt install -y feh nitrogen
fi

# Check for sensors package
if ! command -v sensors &> /dev/null; then
    echo "Installing sensor tools..."
    sudo apt install -y lm-sensors
    sudo sensors-detect --auto
fi

# Copy dynamic wallpaper to system location
echo "🖼️  Installing dynamic wallpapers..."
sudo mkdir -p /usr/share/backgrounds/Dynamic_Wallpapers/
sudo cp LofiTimeBased.xml /usr/share/backgrounds/Dynamic_Wallpapers/
sudo cp -r LofiAlex /usr/share/backgrounds/Dynamic_Wallpapers/
sudo cp -r LofiDino /usr/share/backgrounds/Dynamic_Wallpapers/

# Update the XML files to use system paths
echo "🔧 Updating wallpaper paths..."
sed -i 's|/home/kasinadhsarma/Custom|/usr/share/backgrounds/Dynamic_Wallpapers|g' /usr/share/backgrounds/Dynamic_Wallpapers/LofiTimeBased.xml

# Create desktop entry for easy access
echo "🖥️  Creating desktop integration..."
cat > "$USER_HOME/.local/share/applications/lofi-wallpaper.desktop" << EOF
[Desktop Entry]
Name=Lofi Wallpaper Manager
Comment=Dynamic Lofi wallpaper with time and ambient sensing
Exec=python3 $INSTALL_DIR/lofi_manager.py
Icon=preferences-desktop-wallpaper
Terminal=false
Type=Application
Categories=Graphics;Settings;
Keywords=wallpaper;background;lofi;dynamic;
EOF

# Install systemd user service (optional)
echo "⚙️  Setting up automatic service..."
mkdir -p "$USER_HOME/.config/systemd/user"
cp lofi-wallpaper.service "$USER_HOME/.config/systemd/user/"
systemctl --user daemon-reload

echo ""
echo "✅ Installation complete!"
echo ""
echo "🎯 Usage Options:"
echo "1. Manual Control:"
echo "   python3 $INSTALL_DIR/lofi_manager.py set time     # Time-based mode"
echo "   python3 $INSTALL_DIR/lofi_manager.py set ambient  # Ambient sensing mode"
echo "   python3 $INSTALL_DIR/lofi_manager.py set random   # Random mode"
echo "   python3 $INSTALL_DIR/lofi_manager.py cycle        # Cycle wallpaper now"
echo "   python3 $INSTALL_DIR/lofi_manager.py status       # Show status"
echo ""
echo "2. Automatic Service:"
echo "   systemctl --user enable lofi-wallpaper.service   # Enable auto-start"
echo "   systemctl --user start lofi-wallpaper.service    # Start now"
echo "   systemctl --user stop lofi-wallpaper.service     # Stop service"
echo ""
echo "3. GNOME Dynamic Wallpaper:"
echo "   python3 $INSTALL_DIR/lofi_manager.py install      # Set dynamic wallpaper"
echo ""
echo "4. GUI Integration:"
echo "   Search for 'Lofi Wallpaper Manager' in applications"
echo ""
echo "📋 Time Schedule:"
echo "   Morning (6-12):   Lofi Alex - Energetic vibes"
echo "   Afternoon (12-16): Lofi Alex - Productive mood"
echo "   Evening (16-20):   Lofi Dino - Relaxed atmosphere"
echo "   Night (20-6):      Lofi Dino - Calm and peaceful"
echo ""
echo "🌡️  Ambient Sensing:"
echo "   Bright environment: Prefers Lofi Alex"
echo "   Dark environment:   Prefers Lofi Dino"
echo "   Auto-adjusts based on screen brightness and sensors"
echo ""
echo "⚡ Quick Start:"
echo "   python3 $INSTALL_DIR/lofi_manager.py set time && python3 $INSTALL_DIR/lofi_manager.py monitor"
echo ""
echo "🎵 Enjoy your dynamic Lofi wallpaper experience! 🎵"
