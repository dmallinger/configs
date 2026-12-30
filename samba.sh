#!/bin/bash -e

# this script should not be run as root
if [ "$EUID" -eq 0 ]
  then echo "Please re-run NOT as root. It will configure your personal setup."
  exit
fi

sudo apt -y update
sudo apt -y install samba smbclient

if grep -qxF "# CUSTOM_SAMBA_IS_DEFINED" /etc/samba/smb.conf; then
  if grep -qxF "[$USER]" /etc/samba/smb.conf; then
    echo "User SMB already configured. Please update manually."
    exit
  else
    echo "
[$USER]
  path = $HOME
  valid users = $USER
  read only = no
  create mask = 0644
  directory mask = 0755
    " | sudo tee /etc/samba/smb.conf >/dev/null
  fi
else
  echo "# CUSTOM_SAMBA_IS_DEFINED
  
[global]
  server role = standalone server
  map to guest = never
  interfaces = lo
  bind interfaces only = yes
  hosts allow = 127.0.0.1 ::1
  smb ports = 445
  disable netbios = yes
  vfs objects = catia fruit streams_xattr
  fruit:metadata = stream

[$USER]
  path = $HOME
  valid users = $USER
  read only = no
  create mask = 0644
  directory mask = 0755
  " | sudo tee /etc/samba/smb.conf >/dev/null
fi

echo "You will need to set a Samba password.  Easiest option is to make it your login password..."
sudo smbpasswd -a $USER

sudo systemctl enable smbd
sudo systemctl restart smbd
sudo systemctl disable --now nmbd

