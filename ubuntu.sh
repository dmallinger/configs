#!/bin/bash -e

# this script must be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. Some scripts called will configure user-specific options."
  exit
fi

# Start by updating
sudo apt update -y
sudo apt upgrade -y

# Fix audio out over HDMI
sudo apt install -y pavucontrol

# Set up auto updates
sudo apt install -y unattended-upgrades
sudo dpkg-reconfigure -f noninteractive --priority=low unattended-upgrades
sudo sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot "false".*$/Unattended-Upgrade::Automatic-Reboot "true";/g' /etc/apt/apt.conf.d/50unattended-upgrades
sudo sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot-WithUsers.*$/Unattended-Upgrade::Automatic-Reboot-WithUsers "true";/g' /etc/apt/apt.conf.d/50unattended-upgrades
sudo sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot-Time.*$/Unattended-Upgrade::Automatic-Reboot-Time "04:00";/g' /etc/apt/apt.conf.d/50unattended-upgrades

# Run the other configuration scripts
conf/apps.sh
conf/samba.sh
sudo conf/ssh.sh
# the python script installs uv and this requires a refresh of the shell before executing
sudo conf/python.sh; exec $SHELL
sudo conf/ai.sh
# security will update sudo with a 2FA requirement so run this last as to not disrupt the other installation scripts
sudo conf/security.sh

echo "Full config.sh setup is complete! As a reminder, you will need to:

1. Run `google-authenticator -t -d -f -w 3 -u -l "$USER@$HOSTNAME"` to enable your 2FA.
"
