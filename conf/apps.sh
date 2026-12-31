#!/bin/bash -e

# this script must NOT be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. It will configure defaults for the current user."
  exit
fi

# Start by updating
sudo apt update -y
sudo apt upgrade -y

# Packages we rely on
sudo apt install -y screen tmux xscreensaver vim curl wget git gh gnupg

# GUI packages we like
# First, Google Chrome
wget -P ~/Downloads/ https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
sudo apt install -y ~/Downloads/google-chrome-stable_current_amd64.deb
xdg-settings set default-web-browser google-chrome.desktop
# Then Claude
sudo curl -fsSLo /usr/share/keyrings/claude-desktop-archive-keyring.asc https://downloads.claude.ai/claude-desktop/key.asc
echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-desktop.list
sudo apt install -y claude-desktop
