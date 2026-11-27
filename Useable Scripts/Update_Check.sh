#!/bin/bash
# Check for stable updates (APT, Snap, Flatpak) with a Y/N prompt before installation

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root to check and install system packages." 
   exit 1
fi

echo "=== Scanning for Stable Updates ==="

updates_found=0

# 1. Check APT Packages
echo -e "\n[+] Checking APT packages..."
apt-get update -qq
upgradable_apt=$(apt list --upgradable 2>/dev/null | grep -v "Listing...")

apt_to_update=""
if [ -n "$upgradable_apt" ]; then
    while IFS= read -r line; do
        if echo "$line" | grep -qiE "(beta|rc|alpha|dev|experimental|snapshot)"; then
            echo "    [-] Skipping unstable APT package: $line"
        else
            echo "    [APT] $line"
            updates_found=1
        fi
    done <<< "$upgradable_apt"
else
    echo "    No APT updates available."
fi

# 2. Check Snap Packages (if installed)
if command -v snap &> /dev/null; then
    echo -e "\n[+] Checking Snap packages..."
    snap_updates=$(snap refresh --list 2>/dev/null | grep -v "All snaps up to date")
    
    if [ -n "$snap_updates" ]; then
        while IFS= read -r line; do
            if echo "$line" | grep -qiE "(beta|rc|alpha|edge|candidate)"; then
                echo "    [-] Skipping unstable Snap channel: $line"
            else
                echo "    [SNAP] $line"
                updates_found=1
            fi
        done <<< "$snap_updates"
    else
        echo "    No Snap updates available."
    fi
fi

# 3. Check Flatpak Packages (if installed)
if command -v flatpak &> /dev/null; then
    echo -e "\n[+] Checking Flatpak packages..."
    flatpak_updates=$(flatpak remote-updates --columns=application,version 2>/dev/null)
    
    if [ -n "$flatpak_updates" ]; then
        while IFS= read -r line; do
            if echo "$line" | grep -qiE "(beta|rc|alpha|dev)"; then
                echo "    [-] Skipping unstable Flatpak: $line"
            else
                echo "    [FLATPAK] $line"
                updates_found=1
            fi
        done <<< "$flatpak_updates"
    else
        echo "    No Flatpak updates available."
    fi
fi

# Exit if no stable updates were found
if [ $updates_found -eq 0 ]; then
    echo -e "\nYour system is completely up to date with stable releases."
    exit 0
fi

# Prompt user for confirmation before proceeding
echo -e "\n----------------------------------------"
read -p "Do you want to proceed with installing these stable updates? (y/n): " choice

case "$choice" in 
  y|Y )
    echo -e "\n[+] Starting update installation..."
    
    # Run APT upgrade
    if [ -n "$upgradable_apt" ]; then
        echo "Updating APT packages..."
        apt-get upgrade -y
    fi
    
    # Run Snap refresh
    if command -v snap &> /dev/null && snap refresh --list 2>/dev/null | grep -qv "All snaps up to date"; then
        echo "Refreshing Snap packages..."
        snap refresh
    fi
    
    # Run Flatpak update
    if command -v flatpak &> /dev/null && [ -n "$flatpak_updates" ]; then
        echo "Updating Flatpak packages..."
        flatpak update -y
    fi
    
    echo -e "\n[✔] All updates completed successfully."
    ;;
  n|N )
    echo "Update cancelled by user."
    exit 0
    ;;
  * )
    echo "Invalid response. Please run the script again and type 'y' or 'n'."
    exit 1
    ;;
esac
