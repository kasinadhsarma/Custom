# 🎵 Lofi Dynamic Wallpaper Integration

A sophisticated wallpaper management system that integrates Lofi Alex and Dino wallpapers with intelligent time-based modes and ambient sensing for Linux environments.

## ✨ Features

### 🕐 Time-Based Modes
- **Morning (6:00-12:00)**: Energetic Lofi Alex wallpapers
- **Afternoon (12:00-16:00)**: Productive Lofi Alex wallpapers  
- **Evening (16:00-20:00)**: Relaxed Lofi Dino wallpapers
- **Night (20:00-6:00)**: Calm Lofi Dino wallpapers

### 🌡️ Ambient Sensing
- Automatically detects screen brightness and ambient light
- Bright environments favor energetic Alex wallpapers
- Dark environments favor calming Dino wallpapers
- Real-time adaptation to lighting changes

### 🎲 Multiple Modes
- **Time Mode**: Follow daily schedule
- **Ambient Mode**: Respond to environment
- **Random Mode**: Surprise selections
- **Manual Mode**: User control

### 🔄 Smooth Transitions
- Gradual wallpaper changes
- Configurable transition durations
- Seamless GNOME integration

## 📁 File Structure

```
/home/kasinadhsarma/Custom/
├── LofiAlex/                 # Alex wallpaper collection
│   ├── LofiAlex-1.jpg
│   ├── LofiAlex-2.jpg
│   └── ...
├── LofiDino/                 # Dino wallpaper collection
│   ├── LofiDino-1.jpg
│   ├── LofiDino-2.jpg
│   └── ...
├── LofiTimeBased.xml         # GNOME dynamic wallpaper
├── lofi_manager.py           # Main management script
├── lofi_config.json          # Configuration file
├── lofi_gui.sh              # GUI interface
├── setup_lofi.sh            # Installation script
└── README.md                # This file
```

## 🚀 Quick Start

### 1. Automatic Installation
```bash
./setup_lofi.sh
```

### 2. Manual Setup
```bash
# Make scripts executable
chmod +x lofi_manager.py lofi_gui.sh setup_lofi.sh

# Install dependencies
pip3 install --user psutil
sudo apt install feh nitrogen zenity lm-sensors

# Start with time mode
python3 lofi_manager.py set time
```

## 🎯 Usage

### Command Line Interface
```bash
# Set wallpaper modes
python3 lofi_manager.py set time      # Time-based scheduling
python3 lofi_manager.py set ambient   # Ambient light sensing
python3 lofi_manager.py set random    # Random selection

# Manual controls
python3 lofi_manager.py cycle         # Change wallpaper now
python3 lofi_manager.py status        # Show current status

# Continuous monitoring
python3 lofi_manager.py monitor       # Run in foreground
```

### Graphical Interface
```bash
./lofi_gui.sh
```

### System Integration
```bash
# Enable auto-start service
systemctl --user enable lofi-wallpaper.service
systemctl --user start lofi-wallpaper.service

# Install GNOME dynamic wallpaper
python3 lofi_manager.py install
```

## ⚙️ Configuration

Edit `lofi_config.json` to customize:

### Time Schedule
```json
{
  "time_schedule": {
    "morning": {
      "start": 6,
      "end": 12,
      "collection": "alex",
      "mood": "energetic"
    }
  }
}
```

### Ambient Settings
```json
{
  "ambient_config": {
    "brightness_threshold": 50,
    "sensitivity": 5,
    "auto_switch": true
  }
}
```

## 🔧 Technical Details

### Wallpaper Detection Methods
1. **GNOME/GTK**: `gsettings` integration
2. **Generic X11**: `feh` fallback
3. **Alternative**: `nitrogen` support

### Ambient Sensing Sources
1. Screen brightness (`/sys/class/backlight/`)
2. Hardware sensors (`lm-sensors`)
3. Time-based fallback

### Supported Environments
- GNOME Shell
- Unity
- XFCE (with feh/nitrogen)
- KDE (with feh/nitrogen)
- Other X11 desktops

## 📊 Status Information

The `status` command provides:
- Current mode and time period
- Ambient environment detection
- Collection statistics
- Monitoring status

Example output:
```
Lofi Wallpaper Manager Status:
  mode: time
  time_period: evening
  ambient_environment: dark_environment
  brightness: 25
  alex_wallpapers: 6
  dino_wallpapers: 8
  ambient_monitoring: False
```

## 🎨 Collection Information

### Lofi Alex Collection
- **Mood**: Energetic, productive, bright, active
- **Best Times**: Morning, afternoon
- **Color Palette**: Bright, vibrant tones
- **Use Cases**: Work hours, active periods

### Lofi Dino Collection
- **Mood**: Relaxed, calm, cozy, peaceful
- **Best Times**: Evening, night
- **Color Palette**: Warm, muted tones
- **Use Cases**: Relaxation, sleep preparation

## 🔄 Automatic Scheduling

The system automatically transitions between collections:

```
06:00 ─┐
       ├─ Alex 1 (1 hour)
07:00 ─┤
       ├─ Alex 2 (1 hour)
08:00 ─┤
       ├─ Alex 3 (2 hours)
10:00 ─┤
       ├─ Alex 4 (2 hours)
12:00 ─┤
       ├─ Alex 5 (2 hours)
14:00 ─┤
       ├─ Alex 6 (2 hours)
16:00 ─┤
       ├─ Dino 1 (2 hours) ← Evening transition
18:00 ─┤
       ├─ Dino 2 (2 hours)
20:00 ─┤
       ├─ Dino 3 (2 hours)
22:00 ─┤
       ├─ Dino 4 (8 hours) ← Night mode
06:00 ─┘
```

## 🛠️ Troubleshooting

### Wallpaper Not Changing
1. Check if desktop environment is supported
2. Install alternative tools: `sudo apt install feh nitrogen`
3. Verify file permissions: `chmod +x lofi_manager.py`

### Ambient Sensing Not Working
1. Install sensors: `sudo apt install lm-sensors`
2. Detect hardware: `sudo sensors-detect --auto`
3. Check brightness files: `ls /sys/class/backlight/*/brightness`

### Service Issues
1. Check service status: `systemctl --user status lofi-wallpaper.service`
2. View logs: `journalctl --user -u lofi-wallpaper.service`
3. Restart service: `systemctl --user restart lofi-wallpaper.service`

## 📝 Advanced Usage

### Custom Schedules
Modify `lofi_config.json` to create custom time schedules:
```json
{
  "time_schedule": {
    "focus_time": {
      "start": 9,
      "end": 17,
      "collection": "alex",
      "mood": "productive"
    },
    "relax_time": {
      "start": 17,
      "end": 9,
      "collection": "dino", 
      "mood": "calm"
    }
  }
}
```

### Integration with Other Tools
- **Conky**: Display current wallpaper info
- **Polybar**: Add wallpaper status module
- **i3/sway**: Bind wallpaper cycling to keys

## 🤝 Contributing

Feel free to:
- Add new wallpapers to collections
- Improve ambient sensing algorithms
- Add support for new desktop environments
- Create custom transition effects

## 📄 License

This project is open source. Wallpaper images should respect their original licenses.

## 🎵 Enjoy Your Lofi Experience!

Transform your desktop into a dynamic, mood-responsive environment that adapts to your daily rhythm and ambient surroundings.
