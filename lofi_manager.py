#!/usr/bin/env python3
"""
Lofi Dynamic Wallpaper Manager
Integrates Lofi Alex and Dino wallpapers with time-based and ambient sensing modes
"""

import os
import sys
import time
import json
import random
import datetime
import subprocess
import threading
from pathlib import Path
from typing import Dict, List, Optional, Tuple

class LofiWallpaperManager:
    def __init__(self, config_dir: str = "/home/kasinadhsarma/Custom"):
        self.config_dir = Path(config_dir)
        self.alex_dir = self.config_dir / "LofiAlex"
        self.dino_dir = self.config_dir / "LofiDino"
        self.current_mode = "time"  # time, ambient, random, manual
        self.ambient_sensor_active = False
        self.brightness_threshold = 50  # 0-100 scale
        
        # Load wallpaper collections
        self.alex_wallpapers = self._load_wallpapers(self.alex_dir)
        self.dino_wallpapers = self._load_wallpapers(self.dino_dir)
        
        # Time-based schedule
        self.time_schedule = {
            "morning": {"start": 6, "end": 12, "collection": "alex", "mood": "energetic"},
            "afternoon": {"start": 12, "end": 16, "collection": "alex", "mood": "productive"},
            "evening": {"start": 16, "end": 20, "collection": "dino", "mood": "relaxed"},
            "night": {"start": 20, "end": 6, "collection": "dino", "mood": "calm"}
        }
        
        # Ambient sensing parameters
        self.ambient_config = {
            "bright_environment": {"collection": "alex", "bias": 0.7},
            "dark_environment": {"collection": "dino", "bias": 0.8},
            "auto_switch": True,
            "sensitivity": 5  # seconds between checks
        }
        
    def _load_wallpapers(self, directory: Path) -> List[str]:
        """Load wallpaper files from directory"""
        wallpapers = []
        if directory.exists():
            for ext in ['*.jpg', '*.jpeg', '*.png']:
                wallpapers.extend(directory.glob(ext))
        return [str(wp) for wp in sorted(wallpapers)]
    
    def get_current_time_period(self) -> str:
        """Determine current time period"""
        current_hour = datetime.datetime.now().hour
        
        if 6 <= current_hour < 12:
            return "morning"
        elif 12 <= current_hour < 16:
            return "afternoon"
        elif 16 <= current_hour < 20:
            return "evening"
        else:
            return "night"
    
    def get_system_brightness(self) -> Optional[int]:
        """Get system brightness level (0-100)"""
        try:
            # Try multiple methods to get brightness
            brightness_paths = [
                "/sys/class/backlight/*/brightness",
                "/sys/class/backlight/*/actual_brightness"
            ]
            
            for path_pattern in brightness_paths:
                import glob
                paths = glob.glob(path_pattern)
                if paths:
                    with open(paths[0], 'r') as f:
                        current = int(f.read().strip())
                    
                    # Get max brightness
                    max_path = paths[0].replace('brightness', 'max_brightness')
                    max_path = max_path.replace('actual_brightness', 'max_brightness')
                    with open(max_path, 'r') as f:
                        max_bright = int(f.read().strip())
                    
                    return int((current / max_bright) * 100)
            
            # Fallback: use ambient light sensor if available
            result = subprocess.run(['sensors'], capture_output=True, text=True)
            if result.returncode == 0 and 'light' in result.stdout.lower():
                # Parse sensor output for light values
                lines = result.stdout.split('\n')
                for line in lines:
                    if 'light' in line.lower() and ':' in line:
                        try:
                            value = float(line.split(':')[1].strip().split()[0])
                            return min(100, max(0, int(value)))
                        except:
                            pass
            
            return None
            
        except Exception as e:
            print(f"Error getting brightness: {e}")
            return None
    
    def detect_ambient_environment(self) -> str:
        """Detect if environment is bright or dark"""
        brightness = self.get_system_brightness()
        
        if brightness is None:
            # Fallback to time-based detection
            hour = datetime.datetime.now().hour
            if 7 <= hour <= 19:
                return "bright_environment"
            else:
                return "dark_environment"
        
        if brightness > self.brightness_threshold:
            return "bright_environment"
        else:
            return "dark_environment"
    
    def select_wallpaper(self, mode: str = None) -> str:
        """Select appropriate wallpaper based on mode"""
        mode = mode or self.current_mode
        
        if mode == "time":
            return self._select_time_based_wallpaper()
        elif mode == "ambient":
            return self._select_ambient_based_wallpaper()
        elif mode == "random":
            return self._select_random_wallpaper()
        else:
            return self._select_time_based_wallpaper()  # default
    
    def _select_time_based_wallpaper(self) -> str:
        """Select wallpaper based on time of day"""
        period = self.get_current_time_period()
        schedule = self.time_schedule[period]
        
        if schedule["collection"] == "alex":
            wallpapers = self.alex_wallpapers
        else:
            wallpapers = self.dino_wallpapers
        
        if not wallpapers:
            return ""
        
        # Select based on time within period
        hour = datetime.datetime.now().hour
        period_hours = {
            "morning": [6, 7, 8, 9, 10, 11],
            "afternoon": [12, 13, 14, 15],
            "evening": [16, 17, 18, 19],
            "night": list(range(20, 24)) + list(range(0, 6))
        }
        
        hours = period_hours[period]
        if hour in hours:
            index = hours.index(hour) % len(wallpapers)
            return wallpapers[index]
        
        return wallpapers[0]
    
    def _select_ambient_based_wallpaper(self) -> str:
        """Select wallpaper based on ambient environment"""
        environment = self.detect_ambient_environment()
        config = self.ambient_config[environment]
        
        # Choose collection based on environment
        if random.random() < config["bias"]:
            if config["collection"] == "alex":
                wallpapers = self.alex_wallpapers
            else:
                wallpapers = self.dino_wallpapers
        else:
            # Use other collection
            if config["collection"] == "alex":
                wallpapers = self.dino_wallpapers
            else:
                wallpapers = self.alex_wallpapers
        
        if not wallpapers:
            return ""
        
        return random.choice(wallpapers)
    
    def _select_random_wallpaper(self) -> str:
        """Select random wallpaper from both collections"""
        all_wallpapers = self.alex_wallpapers + self.dino_wallpapers
        if not all_wallpapers:
            return ""
        return random.choice(all_wallpapers)
    
    def set_wallpaper(self, wallpaper_path: str) -> bool:
        """Set the desktop wallpaper"""
        try:
            # GNOME/Ubuntu
            subprocess.run([
                'gsettings', 'set', 'org.gnome.desktop.background', 
                'picture-uri', f'file://{wallpaper_path}'
            ], check=True)
            
            # Also set for dark mode
            subprocess.run([
                'gsettings', 'set', 'org.gnome.desktop.background', 
                'picture-uri-dark', f'file://{wallpaper_path}'
            ], check=True)
            
            print(f"Wallpaper set to: {os.path.basename(wallpaper_path)}")
            return True
            
        except subprocess.CalledProcessError:
            try:
                # Try feh for other desktop environments
                subprocess.run(['feh', '--bg-scale', wallpaper_path], check=True)
                print(f"Wallpaper set via feh: {os.path.basename(wallpaper_path)}")
                return True
            except:
                try:
                    # Try nitrogen
                    subprocess.run(['nitrogen', '--set-zoom-fill', wallpaper_path], check=True)
                    print(f"Wallpaper set via nitrogen: {os.path.basename(wallpaper_path)}")
                    return True
                except:
                    print("Failed to set wallpaper - no compatible tool found")
                    return False
    
    def start_ambient_monitoring(self):
        """Start ambient environment monitoring thread"""
        def monitor():
            self.ambient_sensor_active = True
            while self.ambient_sensor_active:
                if self.current_mode == "ambient":
                    wallpaper = self.select_wallpaper("ambient")
                    if wallpaper:
                        self.set_wallpaper(wallpaper)
                
                time.sleep(self.ambient_config["sensitivity"])
        
        thread = threading.Thread(target=monitor, daemon=True)
        thread.start()
        print("Ambient monitoring started")
    
    def stop_ambient_monitoring(self):
        """Stop ambient environment monitoring"""
        self.ambient_sensor_active = False
        print("Ambient monitoring stopped")
    
    def set_mode(self, mode: str):
        """Set wallpaper mode"""
        valid_modes = ["time", "ambient", "random", "manual"]
        if mode in valid_modes:
            self.current_mode = mode
            print(f"Mode set to: {mode}")
            
            if mode == "ambient":
                self.start_ambient_monitoring()
            else:
                self.stop_ambient_monitoring()
        else:
            print(f"Invalid mode. Valid modes: {valid_modes}")
    
    def cycle_wallpaper(self):
        """Manually cycle to next wallpaper"""
        wallpaper = self.select_wallpaper()
        if wallpaper:
            self.set_wallpaper(wallpaper)
    
    def get_status(self) -> Dict:
        """Get current status"""
        return {
            "mode": self.current_mode,
            "time_period": self.get_current_time_period(),
            "ambient_environment": self.detect_ambient_environment(),
            "brightness": self.get_system_brightness(),
            "alex_wallpapers": len(self.alex_wallpapers),
            "dino_wallpapers": len(self.dino_wallpapers),
            "ambient_monitoring": self.ambient_sensor_active
        }

def main():
    """Main CLI interface"""
    manager = LofiWallpaperManager()
    
    if len(sys.argv) < 2:
        print("Lofi Wallpaper Manager")
        print("Usage:")
        print("  python3 lofi_manager.py set <mode>    # Set mode: time, ambient, random, manual")
        print("  python3 lofi_manager.py cycle         # Cycle wallpaper manually")
        print("  python3 lofi_manager.py status        # Show current status")
        print("  python3 lofi_manager.py monitor       # Start continuous monitoring")
        print("  python3 lofi_manager.py install       # Install dynamic wallpaper")
        return
    
    command = sys.argv[1]
    
    if command == "set" and len(sys.argv) > 2:
        mode = sys.argv[2]
        manager.set_mode(mode)
        manager.cycle_wallpaper()
        
    elif command == "cycle":
        manager.cycle_wallpaper()
        
    elif command == "status":
        status = manager.get_status()
        print("Lofi Wallpaper Manager Status:")
        for key, value in status.items():
            print(f"  {key}: {value}")
            
    elif command == "monitor":
        print("Starting continuous monitoring (Ctrl+C to stop)")
        manager.set_mode("time")  # Default to time mode
        try:
            while True:
                manager.cycle_wallpaper()
                time.sleep(300)  # Update every 5 minutes
        except KeyboardInterrupt:
            print("\nMonitoring stopped")
            
    elif command == "install":
        # Install dynamic wallpaper to system
        dynamic_xml = "/home/kasinadhsarma/Custom/LofiTimeBased.xml"
        if os.path.exists(dynamic_xml):
            subprocess.run([
                'gsettings', 'set', 'org.gnome.desktop.background', 
                'picture-uri', f'file://{dynamic_xml}'
            ])
            print("Dynamic wallpaper installed!")
        else:
            print("Dynamic wallpaper XML not found")
    
    else:
        print("Unknown command. Use 'python3 lofi_manager.py' for help")

if __name__ == "__main__":
    main()
