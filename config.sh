#!/bin/bash -e

# this script must be run as root
if [ "$EUID" -ne 0 ]
  then echo "Please re-run as root (i.e. sudo [this script].sh)."
  exit
fi

# Start by updating
apt update -y
apt upgrade -y

# Set up auto updates
apt install -y unattended-upgrades
dpkg-reconfigure -f noninteractive --priority=low unattended-upgrades
sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot "false".*$/Unattended-Upgrade::Automatic-Reboot "true";/g' /etc/apt/apt.conf.d/50unattended-upgrades
sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot-WithUsers.*$/Unattended-Upgrade::Automatic-Reboot-WithUsers "true";/g' /etc/apt/apt.conf.d/50unattended-upgrades
sed -i 's/^.*Unattended-Upgrade::Automatic-Reboot-Time.*$/Unattended-Upgrade::Automatic-Reboot-Time "04:00";/g' /etc/apt/apt.conf.d/50unattended-upgrades

# Other packages we rely on
apt install -y screen tmux xscreensaver
apt install -y vim curl git npm
apt install -y pavucontrol # helps audio out over HDMI on Ubuntu

# Run the other configuration scripts
sudo conf/ssh.sh
sudo conf/security.sh
sudo conf/samba.sh
sudo conf/ddns.sh
# the python script installs uv and this requires a refresh of the shell before executing
sudo conf/python.sh; exec $SHELL
sudo conf/ai.sh

echo "Full config.sh setup is complete! As a reminder, you will need to:

1. Run `google-authenticator -t -d -f -w 3 -u -l "$USER@$HOSTNAME"` to enable your 2FA.
2. Edit /etc/dynu/cron.sh and update the USERNAME and PASSWORD. Note, the password is the IP update password, not login!
"
