#!/bin/bash

# Lofi Wallpaper Manager GUI
# Simple GUI interface using zenity

SCRIPT_DIR="/home/kasinadhsarma/Custom"
MANAGER_SCRIPT="$SCRIPT_DIR/lofi_manager.py"

# Check if zenity is installed
if ! command -v zenity &> /dev/null; then
    echo "Installing zenity for GUI interface..."
    sudo apt update && sudo apt install -y zenity
fi

# Main menu function
show_main_menu() {
    choice=$(zenity --list \
        --title="🎵 Lofi Wallpaper Manager" \
        --text="Select an option:" \
        --column="Action" \
        "Set Time Mode" \
        "Set Ambient Mode" \
        "Set Random Mode" \
        "Cycle Wallpaper Now" \
        "Show Status" \
        "Start Monitoring" \
        "Stop Monitoring" \
        "Install Dynamic Wallpaper" \
        "Configuration" \
        "Exit" \
        --width=400 --height=350)

    case $choice in
        "Set Time Mode")
            python3 "$MANAGER_SCRIPT" set time
            zenity --info --text="Time-based mode activated!\n\nSchedule:\n• Morning (6-12): Lofi Alex\n• Afternoon (12-16): Lofi Alex\n• Evening (16-20): Lofi Dino\n• Night (20-6): Lofi Dino"
            show_main_menu
            ;;
        "Set Ambient Mode")
            python3 "$MANAGER_SCRIPT" set ambient
            zenity --info --text="Ambient sensing mode activated!\n\nWallpaper adapts to:\n• Bright environment: Lofi Alex\n• Dark environment: Lofi Dino"
            show_main_menu
            ;;
        "Set Random Mode")
            python3 "$MANAGER_SCRIPT" set random
            zenity --info --text="Random mode activated!\n\nWallpapers cycle randomly from both collections."
            show_main_menu
            ;;
        "Cycle Wallpaper Now")
            python3 "$MANAGER_SCRIPT" cycle
            zenity --info --text="Wallpaper changed!"
            show_main_menu
            ;;
        "Show Status")
            status=$(python3 "$MANAGER_SCRIPT" status)
            zenity --info --text="Current Status:\n\n$status" --width=500
            show_main_menu
            ;;
        "Start Monitoring")
            systemctl --user start lofi-wallpaper.service 2>/dev/null
            if [ $? -eq 0 ]; then
                zenity --info --text="Background monitoring started!\n\nWallpapers will update automatically."
            else
                # Fallback to direct monitoring
                (python3 "$MANAGER_SCRIPT" monitor &)
                zenity --info --text="Manual monitoring started in background."
            fi
            show_main_menu
            ;;
        "Stop Monitoring")
            systemctl --user stop lofi-wallpaper.service 2>/dev/null
            pkill -f "lofi_manager.py monitor" 2>/dev/null
            zenity --info --text="Monitoring stopped."
            show_main_menu
            ;;
        "Install Dynamic Wallpaper")
            python3 "$MANAGER_SCRIPT" install
            zenity --info --text="Dynamic wallpaper installed!\n\nYou can now select it from your system wallpaper settings."
            show_main_menu
            ;;
        "Configuration")
            show_config_menu
            ;;
        "Exit"|"")
            exit 0
            ;;
    esac
}

# Configuration menu
show_config_menu() {
    config_choice=$(zenity --list \
        --title="⚙️ Configuration" \
        --text="Select configuration option:" \
        --column="Option" \
        "Edit Time Schedule" \
        "Ambient Settings" \
        "Collection Info" \
        "System Integration" \
        "Back to Main Menu" \
        --width=400 --height=300)

    case $config_choice in
        "Edit Time Schedule")
            zenity --info --text="Time Schedule (edit lofi_config.json):\n\n• Morning (6-12): Energetic Alex\n• Afternoon (12-16): Productive Alex\n• Evening (16-20): Relaxed Dino\n• Night (20-6): Calm Dino\n\nTransition durations and collections can be customized in the config file."
            show_config_menu
            ;;
        "Ambient Settings")
            current_threshold=$(grep -o '"brightness_threshold": [0-9]*' "$SCRIPT_DIR/lofi_config.json" | grep -o '[0-9]*')
            new_threshold=$(zenity --scale \
                --text="Set brightness threshold (0-100):" \
                --min-value=0 --max-value=100 --value="${current_threshold:-50}")
            
            if [ ! -z "$new_threshold" ]; then
                sed -i "s/\"brightness_threshold\": [0-9]*/\"brightness_threshold\": $new_threshold/" "$SCRIPT_DIR/lofi_config.json"
                zenity --info --text="Brightness threshold set to $new_threshold%"
            fi
            show_config_menu
            ;;
        "Collection Info")
            alex_count=$(ls "$SCRIPT_DIR/LofiAlex"/*.{jpg,png} 2>/dev/null | wc -l)
            dino_count=$(ls "$SCRIPT_DIR/LofiDino"/*.{jpg,png} 2>/dev/null | wc -l)
            zenity --info --text="Wallpaper Collections:\n\n🎨 Lofi Alex: $alex_count wallpapers\n   Energetic, productive vibes\n   Best for: Morning & Afternoon\n\n🦕 Lofi Dino: $dino_count wallpapers\n   Relaxed, calm atmosphere\n   Best for: Evening & Night"
            show_config_menu
            ;;
        "System Integration")
            integration_choice=$(zenity --list \
                --title="System Integration" \
                --text="Choose integration option:" \
                --column="Option" \
                "Enable Auto-Start" \
                "Disable Auto-Start" \
                "Install Desktop Entry" \
                "Back" \
                --width=350 --height=250)
            
            case $integration_choice in
                "Enable Auto-Start")
                    systemctl --user enable lofi-wallpaper.service
                    zenity --info --text="Auto-start enabled! Wallpaper manager will start with your session."
                    ;;
                "Disable Auto-Start")
                    systemctl --user disable lofi-wallpaper.service
                    zenity --info --text="Auto-start disabled."
                    ;;
                "Install Desktop Entry")
                    bash "$SCRIPT_DIR/setup_lofi.sh"
                    zenity --info --text="Desktop integration installed! Look for 'Lofi Wallpaper Manager' in your applications."
                    ;;
            esac
            show_config_menu
            ;;
        "Back to Main Menu"|"")
            show_main_menu
            ;;
    esac
}

# Welcome screen
zenity --info --text="🎵 Welcome to Lofi Wallpaper Manager! 🎵\n\nThis tool provides dynamic wallpaper switching with:\n\n• Time-based modes (Alex for day, Dino for night)\n• Ambient sensing (adapts to lighting)\n• Random cycling\n• Smooth transitions\n\nClick OK to continue..." --width=450

# Start main menu
show_main_menu
